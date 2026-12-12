/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: embedBuilder.ts.

==========================================================
*/
import { EmbedBuilder } from "discord.js";
import type { GuildSettings } from "../modules/config/guild-config.service";

export function parseEmbedColor(color: string): number {
  const normalized = color.replace("#", "").trim();
  const parsed = Number.parseInt(normalized, 16);
  return Number.isFinite(parsed) ? parsed : 0xc9a227;
}

export function divider(): string {
  return "━━━━━━━━━━━━━━━━━━━━";
}

export function baseEmbed(settings: GuildSettings, title: string, description?: string): EmbedBuilder {
  const embed = new EmbedBuilder()
    .setColor(parseEmbedColor(settings.embedColor))
    .setTitle(title)
    .setTimestamp()
    .setFooter({ text: settings.footerText || settings.serverName });

  if (description) {
    embed.setDescription(description);
  }

  if (settings.serverLogo) {
    embed.setThumbnail(settings.serverLogo);
  }

  return embed;
}

export function errorEmbed(settings: GuildSettings, title: string, description: string): EmbedBuilder {
  return baseEmbed(settings, title, description).setColor(0xd9534f);
}

export function successEmbed(settings: GuildSettings, title: string, description: string): EmbedBuilder {
  return baseEmbed(settings, title, description).setColor(0x2ecc71);
}
