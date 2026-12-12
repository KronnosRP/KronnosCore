/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: staff-panel.embeds.ts.

==========================================================
*/
import {
  ActionRowBuilder,
  ButtonBuilder,
  ButtonStyle,
  EmbedBuilder,
  ModalBuilder,
  TextInputBuilder,
  TextInputStyle
} from "discord.js";
import type { Log, Ticket, Verification } from "@prisma/client";
import { emoji } from "../../config/emojis";
import type { GuildSettings } from "../config/guild-config.service";
import { baseEmbed, divider } from "../../utils/embedBuilder";
import { formatDiscordTimestamp } from "../../utils/time";
import { humanLogType } from "../logs/log.embeds";

export interface StaffPanelStats {
  openTickets: number;
  verifiedToday: number;
  recentLogs: number;
  guildMembers: number;
}

export function staffPanelEmbed(settings: GuildSettings, stats: StaffPanelStats): EmbedBuilder {
  return baseEmbed(
    settings,
    `${emoji("staff")} Painel Staff`,
    [
      `${divider()}`,
      "**Visão geral operacional**",
      "",
      `${emoji("ticket")} Tickets abertos: **${stats.openTickets}**`,
      `${emoji("verify")} Verificados hoje: **${stats.verifiedToday}**`,
      `${emoji("logs")} Logs recentes: **${stats.recentLogs}**`,
      `${emoji("user")} Membros no servidor: **${stats.guildMembers}**`,
      "",
      "Use os botões abaixo para navegar pelas áreas do painel."
    ].join("\n")
  );
}

export function staffPanelButtons(): ActionRowBuilder<ButtonBuilder> {
  return new ActionRowBuilder<ButtonBuilder>().addComponents(
    new ButtonBuilder().setCustomId("staff:tickets").setLabel("Tickets").setEmoji("🎫").setStyle(ButtonStyle.Primary),
    new ButtonBuilder().setCustomId("staff:verifications").setLabel("Verificações").setEmoji("✅").setStyle(ButtonStyle.Success),
    new ButtonBuilder().setCustomId("staff:logs").setLabel("Logs").setEmoji("📋").setStyle(ButtonStyle.Secondary),
    new ButtonBuilder().setCustomId("staff:query").setLabel("Consultar").setEmoji("👤").setStyle(ButtonStyle.Secondary),
    new ButtonBuilder().setCustomId("staff:stats").setLabel("Estatísticas").setEmoji("📊").setStyle(ButtonStyle.Secondary)
  );
}

export function ticketsOverviewEmbed(settings: GuildSettings, tickets: Ticket[]): EmbedBuilder {
  const description =
    tickets.length === 0
      ? "Nenhum ticket aberto no momento."
      : tickets
          .map(
            (ticket) =>
              `**${ticket.category}** em <#${ticket.channelId}>\nUsuário: <@${ticket.userId}> | Criado ${formatDiscordTimestamp(
                ticket.createdAt,
                "R"
              )}`
          )
          .join("\n\n");

  return baseEmbed(settings, `${emoji("ticket")} Tickets Abertos`, `${divider()}\n${description}`);
}

export function verificationsOverviewEmbed(settings: GuildSettings, verifications: Verification[], totalToday: number): EmbedBuilder {
  const rows =
    verifications.length === 0
      ? "Nenhuma verificação registrada hoje."
      : verifications
          .map((verification) => `<@${verification.userId}> verificado ${formatDiscordTimestamp(verification.verifiedAt ?? new Date(), "R")}`)
          .join("\n");

  return baseEmbed(
    settings,
    `${emoji("verify")} Verificações`,
    [`${divider()}`, `**Total hoje:** ${totalToday}`, "", rows].join("\n")
  );
}

export function staffStatsEmbed(settings: GuildSettings, stats: StaffPanelStats): EmbedBuilder {
  return baseEmbed(
    settings,
    `${emoji("chart")} Estatísticas do Servidor`,
    [
      `${divider()}`,
      `**Tickets abertos:** ${stats.openTickets}`,
      `**Verificados hoje:** ${stats.verifiedToday}`,
      `**Logs recentes:** ${stats.recentLogs}`,
      `**Membros:** ${stats.guildMembers}`
    ].join("\n")
  );
}

export function userQueryModal(): ModalBuilder {
  return new ModalBuilder()
    .setCustomId("staff:query:user")
    .setTitle("Consultar usuário")
    .addComponents(
      new ActionRowBuilder<TextInputBuilder>().addComponents(
        new TextInputBuilder()
          .setCustomId("user")
          .setLabel("ID ou menção do usuário")
          .setPlaceholder("123456789012345678 ou @usuario")
          .setStyle(TextInputStyle.Short)
          .setRequired(true)
      )
    );
}

export function userHistoryEmbed(
  settings: GuildSettings,
  input: {
    userId: string;
    openTickets: number;
    closedTickets: number;
    verification: Verification | null;
    latestTickets: Ticket[];
    latestLogs: Log[];
  }
): EmbedBuilder {
  const verificationStatus = input.verification?.verified
    ? `Verificado ${formatDiscordTimestamp(input.verification.verifiedAt ?? new Date(), "R")}`
    : input.verification?.blockedUntil
      ? `Bloqueado até ${formatDiscordTimestamp(input.verification.blockedUntil)}`
      : "Não verificado";

  const latestTickets =
    input.latestTickets.length === 0
      ? "Nenhum ticket encontrado."
      : input.latestTickets
          .map((ticket) => `\`${ticket.status}\` ${ticket.category} ${formatDiscordTimestamp(ticket.createdAt, "R")}`)
          .join("\n");

  const latestLogs =
    input.latestLogs.length === 0
      ? "Nenhum log encontrado."
      : input.latestLogs.map((log) => `\`${humanLogType(log.type)}\` ${formatDiscordTimestamp(log.createdAt, "R")}`).join("\n");

  return baseEmbed(settings, `${emoji("user")} Histórico do Usuário`, `${divider()}\nUsuário: <@${input.userId}>\nID: \`${input.userId}\``)
    .addFields(
      { name: "Tickets", value: `Abertos: **${input.openTickets}**\nFechados: **${input.closedTickets}**`, inline: true },
      {
        name: "Verificação",
        value: `${verificationStatus}\nErros: **${input.verification?.attempts ?? 0}**`,
        inline: true
      },
      { name: "Tickets recentes", value: latestTickets.slice(0, 1000), inline: false },
      { name: "Logs recentes", value: latestLogs.slice(0, 1000), inline: false }
    );
}
