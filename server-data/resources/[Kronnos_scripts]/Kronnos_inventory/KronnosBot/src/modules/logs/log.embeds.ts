/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: log.embeds.ts.

==========================================================
*/
import { EmbedBuilder } from "discord.js";
import type { GuildSettings } from "../config/guild-config.service";
import { emoji } from "../../config/emojis";
import { baseEmbed, divider } from "../../utils/embedBuilder";
import { formatDiscordTimestamp } from "../../utils/time";

export interface LogEmbedInput {
  type: string;
  userId?: string | null;
  staffId?: string | null;
  channelId?: string | null;
  description: string;
  createdAt?: Date;
}

export function humanLogType(type: string): string {
  return type
    .split("_")
    .map((part) => part.charAt(0).toUpperCase() + part.slice(1).toLowerCase())
    .join(" ");
}

export function logEmbed(settings: GuildSettings, input: LogEmbedInput): EmbedBuilder {
  const embed = baseEmbed(
    settings,
    `${emoji("logs")} Log | ${humanLogType(input.type)}`,
    `${divider()}\n${input.description}`
  );

  embed.addFields(
    { name: "Tipo", value: `\`${input.type}\``, inline: true },
    { name: "Data", value: formatDiscordTimestamp(input.createdAt ?? new Date()), inline: true }
  );

  if (input.userId) {
    embed.addFields({ name: "Usuário", value: `<@${input.userId}>\n\`${input.userId}\``, inline: true });
  }

  if (input.staffId) {
    embed.addFields({ name: "Staff", value: `<@${input.staffId}>\n\`${input.staffId}\``, inline: true });
  }

  if (input.channelId) {
    embed.addFields({ name: "Canal", value: `<#${input.channelId}>`, inline: true });
  }

  return embed;
}

export function recentLogsEmbed(settings: GuildSettings, logs: LogEmbedInput[]): EmbedBuilder {
  const description =
    logs.length === 0
      ? "Nenhum log encontrado para este servidor."
      : logs
          .map((log) => {
            const date = formatDiscordTimestamp(log.createdAt ?? new Date(), "R");
            return `**${humanLogType(log.type)}** ${date}\n${log.description}`;
          })
          .join("\n\n");

  return baseEmbed(settings, `${emoji("logs")} Logs Recentes`, `${divider()}\n${description}`);
}
