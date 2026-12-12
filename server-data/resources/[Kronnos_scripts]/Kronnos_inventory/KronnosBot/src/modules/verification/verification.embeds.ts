/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: verification.embeds.ts.

==========================================================
*/
import {
  ActionRowBuilder,
  ButtonBuilder,
  ButtonStyle,
  EmbedBuilder,
  ModalBuilder,
  StringSelectMenuBuilder,
  StringSelectMenuOptionBuilder,
  TextInputBuilder,
  TextInputStyle
} from "discord.js";
import { emoji } from "../../config/emojis";
import type { GuildSettings } from "../config/guild-config.service";
import { baseEmbed, divider, errorEmbed, successEmbed } from "../../utils/embedBuilder";
import { formatDiscordTimestamp } from "../../utils/time";

export function verificationPanelEmbed(settings: GuildSettings): EmbedBuilder {
  return baseEmbed(
    settings,
    `${emoji("verify")} Verificação`,
    [
      `${divider()}`,
      "Para liberar seu acesso ao servidor, clique no botão abaixo e complete a verificação.",
      "",
      "**Como funciona**",
      "1. Clique em **Iniciar Verificação**",
      "2. O bot gera um código temporário",
      "3. Selecione ou digite o código correto",
      "4. Receba o cargo verificado automaticamente",
      "",
      "**Regras**",
      `${emoji("lock")} Cada usuário só pode verificar uma vez`,
      `${emoji("warning")} Tentativas erradas podem gerar bloqueio temporário`,
      `⏰ O código expira em **${settings.codeExpirationMinutes} minutos**`
    ].join("\n")
  );
}

export function verificationPanelButton(): ActionRowBuilder<ButtonBuilder> {
  return new ActionRowBuilder<ButtonBuilder>().addComponents(
    new ButtonBuilder()
      .setCustomId("verification:start")
      .setLabel("Iniciar Verificação")
      .setEmoji("✅")
      .setStyle(ButtonStyle.Success)
  );
}

export function verificationChallengeEmbed(settings: GuildSettings, code: string): EmbedBuilder {
  return baseEmbed(
    settings,
    `${emoji("verify")} Código de Verificação`,
    [
      `${divider()}`,
      "Confira o código abaixo e selecione exatamente a opção correspondente.",
      "",
      `**Código correto:** \`${code}\``,
      "",
      `${emoji("warning")} Expira ${formatDiscordTimestamp(new Date(Date.now() + settings.codeExpirationMinutes * 60_000), "R")}`,
      `Tentativas máximas: **${settings.maxAttempts}**`
    ].join("\n")
  );
}

export function verificationCodeSelect(options: string[]): ActionRowBuilder<StringSelectMenuBuilder> {
  return new ActionRowBuilder<StringSelectMenuBuilder>().addComponents(
    new StringSelectMenuBuilder()
      .setCustomId("verification:select")
      .setPlaceholder("Selecione o código exibido")
      .addOptions(
        options.map((code) =>
          new StringSelectMenuOptionBuilder().setLabel(code).setValue(code).setDescription("Opção de verificação").setEmoji("🔐")
        )
      )
  );
}

export function verificationModalOpenButton(): ActionRowBuilder<ButtonBuilder> {
  return new ActionRowBuilder<ButtonBuilder>().addComponents(
    new ButtonBuilder()
      .setCustomId("verification:modal:open")
      .setLabel("Digitar Código")
      .setEmoji("📝")
      .setStyle(ButtonStyle.Primary)
  );
}

export function verificationModal(code: string): ModalBuilder {
  return new ModalBuilder()
    .setCustomId("verification:modal")
    .setTitle(`Verificação ${code}`)
    .addComponents(
      new ActionRowBuilder<TextInputBuilder>().addComponents(
        new TextInputBuilder()
          .setCustomId("code")
          .setLabel(`Digite o código ${code}`)
          .setPlaceholder("KRN-0000")
          .setStyle(TextInputStyle.Short)
          .setMinLength(8)
          .setMaxLength(8)
          .setRequired(true)
      )
    );
}

export function verificationSuccessEmbed(settings: GuildSettings): EmbedBuilder {
  return successEmbed(
    settings,
    `${emoji("verify")} Verificação concluída`,
    "Acesso liberado com sucesso. Seu cargo verificado foi aplicado automaticamente."
  );
}

export function verificationFailedEmbed(settings: GuildSettings, attemptsLeft: number): EmbedBuilder {
  return errorEmbed(
    settings,
    `${emoji("warning")} Código incorreto`,
    attemptsLeft > 0
      ? `O código selecionado não confere. Tentativas restantes: **${attemptsLeft}**.`
      : "O código selecionado não confere."
  );
}

export function verificationBlockedEmbed(settings: GuildSettings, blockedUntil: Date): EmbedBuilder {
  return errorEmbed(
    settings,
    `${emoji("lock")} Verificação bloqueada`,
    `Você excedeu o limite de tentativas. Tente novamente ${formatDiscordTimestamp(blockedUntil, "R")}.`
  );
}

export function verificationExpiredEmbed(settings: GuildSettings): EmbedBuilder {
  return errorEmbed(
    settings,
    `${emoji("warning")} Código expirado`,
    "Seu código expirou. Clique em **Iniciar Verificação** para gerar um novo código."
  );
}
