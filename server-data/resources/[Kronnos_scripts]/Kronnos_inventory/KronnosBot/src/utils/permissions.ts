/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: permissions.ts.

==========================================================
*/
import { GuildMember, PermissionFlagsBits, type RepliableInteraction } from "discord.js";
import type { GuildSettings } from "../modules/config/guild-config.service";
import { errorEmbed } from "./embedBuilder";
import { safeReply } from "./errors";

export async function fetchInteractionMember(interaction: RepliableInteraction): Promise<GuildMember | null> {
  if (!interaction.guild) {
    return null;
  }

  if (interaction.member instanceof GuildMember) {
    return interaction.member;
  }

  return interaction.guild.members.fetch(interaction.user.id).catch(() => null);
}

export function isStaffMember(member: GuildMember | null, settings: GuildSettings): boolean {
  if (!member) {
    return false;
  }

  if (member.permissions.has(PermissionFlagsBits.Administrator)) {
    return true;
  }

  return Boolean(settings.staffRoleId && member.roles.cache.has(settings.staffRoleId));
}

export async function requireStaff(interaction: RepliableInteraction, settings: GuildSettings): Promise<boolean> {
  const member = await fetchInteractionMember(interaction);

  if (isStaffMember(member, settings)) {
    return true;
  }

  await safeReply(interaction, {
    embeds: [
      errorEmbed(
        settings,
        "Acesso negado",
        "Você não possui permissão para usar esta função. Apenas cargos staff configurados podem executar esta ação."
      )
    ],
    ephemeral: true
  });

  return false;
}

export function canManageTicket(member: GuildMember | null, ownerId: string, settings: GuildSettings): boolean {
  return isStaffMember(member, settings) || member?.id === ownerId;
}
