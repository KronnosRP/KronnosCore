/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: verification.service.ts.

==========================================================
*/
import { randomInt } from "node:crypto";
import {
  type ButtonInteraction,
  type ModalSubmitInteraction,
  type RepliableInteraction,
  type StringSelectMenuInteraction
} from "discord.js";
import { prisma } from "../../database/prisma";
import { getGuildSettings } from "../config/guild-config.service";
import { createLog } from "../logs/log.service";
import { addMinutes, isPast } from "../../utils/time";
import { errorEmbed } from "../../utils/embedBuilder";
import { safeReply } from "../../utils/errors";
import {
  verificationBlockedEmbed,
  verificationChallengeEmbed,
  verificationCodeSelect,
  verificationExpiredEmbed,
  verificationFailedEmbed,
  verificationModal,
  verificationModalOpenButton,
  verificationSuccessEmbed
} from "./verification.embeds";

interface VerificationChallenge {
  code: string;
  options: string[];
  expiresAt: Date;
}

const challenges = new Map<string, VerificationChallenge>();

function challengeKey(guildId: string, userId: string): string {
  return `${guildId}:${userId}`;
}

function generateCode(): string {
  return `KRN-${randomInt(1000, 10_000)}`;
}

function shuffle<T>(values: T[]): T[] {
  return values
    .map((value) => ({ value, sort: Math.random() }))
    .sort((a, b) => a.sort - b.sort)
    .map(({ value }) => value);
}

function createChallenge(guildId: string, userId: string, expirationMinutes: number): VerificationChallenge {
  const code = generateCode();
  const decoys = new Set<string>();

  while (decoys.size < 3) {
    const decoy = generateCode();
    if (decoy !== code) {
      decoys.add(decoy);
    }
  }

  const challenge = {
    code,
    options: shuffle([code, ...decoys]),
    expiresAt: addMinutes(new Date(), expirationMinutes)
  };

  challenges.set(challengeKey(guildId, userId), challenge);
  return challenge;
}

function getActiveChallenge(guildId: string, userId: string): VerificationChallenge | null {
  const key = challengeKey(guildId, userId);
  const challenge = challenges.get(key);

  if (!challenge) {
    return null;
  }

  if (isPast(challenge.expiresAt)) {
    challenges.delete(key);
    return null;
  }

  return challenge;
}

async function getVerificationRecord(guildId: string, userId: string) {
  const record = await prisma.verification.upsert({
    where: { guildId_userId: { guildId, userId } },
    create: { guildId, userId },
    update: {}
  });

  if (record.blockedUntil && isPast(record.blockedUntil)) {
    return prisma.verification.update({
      where: { id: record.id },
      data: { blockedUntil: null, attempts: 0 }
    });
  }

  return record;
}

export async function startVerification(interaction: ButtonInteraction): Promise<void> {
  if (!interaction.guild) {
    await safeReply(interaction, { content: "Esta verificação só pode ser feita dentro do servidor.", ephemeral: true });
    return;
  }

  const settings = await getGuildSettings(interaction.guild.id);
  if (!settings.verifiedRoleId) {
    await safeReply(interaction, {
      embeds: [errorEmbed(settings, "Configuração incompleta", "Configure `VERIFIED_ROLE_ID` antes de ativar a verificação.")],
      ephemeral: true
    });
    return;
  }

  const record = await getVerificationRecord(interaction.guild.id, interaction.user.id);
  if (record.verified) {
    await safeReply(interaction, { embeds: [verificationSuccessEmbed(settings)], ephemeral: true });
    return;
  }

  if (record.blockedUntil && !isPast(record.blockedUntil)) {
    await safeReply(interaction, { embeds: [verificationBlockedEmbed(settings, record.blockedUntil)], ephemeral: true });
    return;
  }

  const challenge =
    getActiveChallenge(interaction.guild.id, interaction.user.id) ??
    createChallenge(interaction.guild.id, interaction.user.id, settings.codeExpirationMinutes);

  if (settings.verificationMode === "modal") {
    await interaction.reply({
      embeds: [verificationChallengeEmbed(settings, challenge.code)],
      components: [verificationModalOpenButton()],
      ephemeral: true
    });
    return;
  }

  await interaction.reply({
    embeds: [verificationChallengeEmbed(settings, challenge.code)],
    components: [verificationCodeSelect(challenge.options)],
    ephemeral: true
  });
}

export async function openVerificationModal(interaction: ButtonInteraction): Promise<void> {
  if (!interaction.guild) {
    return;
  }

  const settings = await getGuildSettings(interaction.guild.id);
  const challenge = getActiveChallenge(interaction.guild.id, interaction.user.id);

  if (!challenge) {
    await safeReply(interaction, { embeds: [verificationExpiredEmbed(settings)], ephemeral: true });
    return;
  }

  await interaction.showModal(verificationModal(challenge.code));
}

export async function submitVerificationSelect(interaction: StringSelectMenuInteraction): Promise<void> {
  const selectedCode = interaction.values[0];
  await validateVerificationCode(interaction, selectedCode ?? "");
}

export async function submitVerificationModal(interaction: ModalSubmitInteraction): Promise<void> {
  const submittedCode = interaction.fields.getTextInputValue("code").trim().toUpperCase();
  await validateVerificationCode(interaction, submittedCode);
}

async function validateVerificationCode(interaction: RepliableInteraction, submittedCode: string): Promise<void> {
  if (!interaction.guild) {
    await safeReply(interaction, { content: "Esta verificação só pode ser feita dentro do servidor.", ephemeral: true });
    return;
  }

  const settings = await getGuildSettings(interaction.guild.id);
  const record = await getVerificationRecord(interaction.guild.id, interaction.user.id);
  const key = challengeKey(interaction.guild.id, interaction.user.id);
  const challenge = challenges.get(key);

  if (record.verified) {
    await respondVerification(interaction, { embeds: [verificationSuccessEmbed(settings)], components: [] });
    return;
  }

  if (record.blockedUntil && !isPast(record.blockedUntil)) {
    await respondVerification(interaction, { embeds: [verificationBlockedEmbed(settings, record.blockedUntil)], components: [] });
    return;
  }

  if (!challenge || isPast(challenge.expiresAt)) {
    challenges.delete(key);
    await createLog(interaction.guild, {
      type: "VERIFICATION_EXPIRED",
      userId: interaction.user.id,
      description: "Código de verificação expirado."
    });
    await respondVerification(interaction, { embeds: [verificationExpiredEmbed(settings)], components: [] });
    return;
  }

  if (submittedCode !== challenge.code) {
    const attempts = record.attempts + 1;
    const attemptsLeft = Math.max(settings.maxAttempts - attempts, 0);

    if (attempts >= settings.maxAttempts) {
      const blockedUntil = addMinutes(new Date(), settings.cooldownAfterFailMinutes);
      await prisma.verification.update({
        where: { id: record.id },
        data: { attempts, blockedUntil }
      });
      challenges.delete(key);

      await createLog(interaction.guild, {
        type: "VERIFICATION_BLOCKED",
        userId: interaction.user.id,
        description: `Usuário bloqueado por excesso de tentativas (${attempts}).`
      });

      await respondVerification(interaction, { embeds: [verificationBlockedEmbed(settings, blockedUntil)], components: [] });
      return;
    }

    await prisma.verification.update({ where: { id: record.id }, data: { attempts } });
    await createLog(interaction.guild, {
      type: "VERIFICATION_FAILED",
      userId: interaction.user.id,
      description: `Código incorreto. Tentativa ${attempts}/${settings.maxAttempts}.`
    });

    await respondVerification(interaction, { embeds: [verificationFailedEmbed(settings, attemptsLeft)], components: [] });
    return;
  }

  const member = await interaction.guild.members.fetch(interaction.user.id).catch(() => null);
  if (!member) {
    await safeReply(interaction, { embeds: [errorEmbed(settings, "Erro", "Não consegui carregar seu membro no servidor.")], ephemeral: true });
    return;
  }

  try {
    await member.roles.add(settings.verifiedRoleId!);
    if (settings.unverifiedRoleId) {
      await member.roles.remove(settings.unverifiedRoleId).catch(() => undefined);
    }
  } catch {
    await createLog(interaction.guild, {
      type: "VERIFICATION_ROLE_ERROR",
      userId: interaction.user.id,
      description: "Erro ao aplicar cargo verificado. Confira hierarquia e permissões do bot."
    });
    await respondVerification(interaction, {
      embeds: [
        errorEmbed(
          settings,
          "Erro ao aplicar cargo",
          "Seu código está correto, mas o bot não conseguiu aplicar o cargo. A staff foi notificada."
        )
      ],
      components: []
    });
    return;
  }

  await prisma.verification.update({
    where: { id: record.id },
    data: {
      verified: true,
      attempts: 0,
      blockedUntil: null,
      verifiedAt: new Date()
    }
  });
  challenges.delete(key);

  await createLog(interaction.guild, {
    type: "VERIFICATION_SUCCESS",
    userId: interaction.user.id,
    description: "Usuário verificado com sucesso."
  });

  await respondVerification(interaction, { embeds: [verificationSuccessEmbed(settings)], components: [] });
}

async function respondVerification(
  interaction: RepliableInteraction,
  payload: { embeds: ReturnType<typeof verificationSuccessEmbed>[]; components: [] }
): Promise<void> {
  if (interaction.isStringSelectMenu() && !interaction.replied && !interaction.deferred) {
    await interaction.update(payload).catch(() => undefined);
    return;
  }

  await safeReply(interaction, { ...payload, ephemeral: true });
}
