/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: ticket.embeds.ts.

==========================================================
*/
import {
  ActionRowBuilder,
  ButtonBuilder,
  ButtonStyle,
  EmbedBuilder,
  StringSelectMenuBuilder,
  StringSelectMenuOptionBuilder
} from "discord.js";
import { emoji } from "../../config/emojis";
import type { GuildSettings } from "../config/guild-config.service";
import { baseEmbed, divider, errorEmbed, successEmbed } from "../../utils/embedBuilder";
import { formatDiscordTimestamp } from "../../utils/time";

export interface TicketCategory {
  id: string;
  label: string;
  description: string;
  emoji: string;
}

export const ticketCategories: TicketCategory[] = [
  { id: "suporte-geral", label: "Suporte Geral", description: "Dúvidas e ajuda com o servidor", emoji: "💬" },
  { id: "financeiro", label: "Financeiro", description: "Pagamentos, reembolsos e cobranças", emoji: "💳" },
  { id: "denuncias", label: "Denúncias", description: "Denuncie jogadores ou situações", emoji: "🚨" },
  { id: "bugs", label: "Bugs", description: "Reporte erros e problemas técnicos", emoji: "🐞" },
  { id: "compras", label: "Compras", description: "Loja, pacotes e benefícios", emoji: "🛒" },
  { id: "parcerias", label: "Parcerias", description: "Propostas comerciais e parcerias", emoji: "🤝" },
  { id: "whitelist", label: "Whitelist", description: "Ajuda com processo de whitelist", emoji: "📝" }
];

export function findTicketCategory(categoryId: string): TicketCategory {
  return ticketCategories.find((category) => category.id === categoryId) ?? ticketCategories[0]!;
}

export function ticketPanelEmbed(settings: GuildSettings): EmbedBuilder {
  return baseEmbed(
    settings,
    `${emoji("ticket")} Central de Atendimento`,
    [
      `${divider()}`,
      "**Precisa de ajuda?** Selecione uma categoria no menu abaixo para abrir um ticket privado com a equipe.",
      "",
      "**Categorias disponíveis**",
      ticketCategories.map((category) => `${category.emoji} **${category.label}** - ${category.description}`).join("\n"),
      "",
      `${emoji("warning")} Abra apenas um ticket por assunto. Tickets duplicados serão bloqueados automaticamente.`
    ].join("\n")
  );
}

export function ticketCategorySelect(): ActionRowBuilder<StringSelectMenuBuilder> {
  return new ActionRowBuilder<StringSelectMenuBuilder>().addComponents(
    new StringSelectMenuBuilder()
      .setCustomId("ticket:open")
      .setPlaceholder("Selecione a categoria do atendimento")
      .addOptions(
        ticketCategories.map((category) =>
          new StringSelectMenuOptionBuilder()
            .setLabel(category.label)
            .setDescription(category.description)
            .setValue(category.id)
            .setEmoji(category.emoji)
        )
      )
  );
}

export function ticketOpenedEmbed(
  settings: GuildSettings,
  input: { ticketId: string; userId: string; categoryId: string; claimedBy?: string | null }
): EmbedBuilder {
  const category = findTicketCategory(input.categoryId);

  return baseEmbed(
    settings,
    `${category.emoji} Ticket Aberto`,
    [
      `${divider()}`,
      `**Categoria:** ${category.label}`,
      `**Usuário:** <@${input.userId}>`,
      `**Status:** Aguardando atendimento`,
      `**Assumido por:** ${input.claimedBy ? `<@${input.claimedBy}>` : "Ninguém ainda"}`,
      "",
      "Descreva o problema com o máximo de contexto possível. A equipe responderá assim que estiver disponível."
    ].join("\n")
  ).addFields({ name: "Ticket ID", value: `\`${input.ticketId}\``, inline: true });
}

export function ticketControls(): ActionRowBuilder<ButtonBuilder> {
  return new ActionRowBuilder<ButtonBuilder>().addComponents(
    new ButtonBuilder().setCustomId("ticket:close").setLabel("Fechar Ticket").setEmoji("🔒").setStyle(ButtonStyle.Danger),
    new ButtonBuilder().setCustomId("ticket:claim").setLabel("Assumir").setEmoji("👤").setStyle(ButtonStyle.Primary),
    new ButtonBuilder().setCustomId("ticket:add").setLabel("Adicionar").setEmoji("➕").setStyle(ButtonStyle.Secondary),
    new ButtonBuilder().setCustomId("ticket:remove").setLabel("Remover").setEmoji("➖").setStyle(ButtonStyle.Secondary),
    new ButtonBuilder()
      .setCustomId("ticket:transcript")
      .setLabel("Transcript")
      .setEmoji("📝")
      .setStyle(ButtonStyle.Success)
  );
}

export function ticketCloseConfirmRow(): ActionRowBuilder<ButtonBuilder> {
  return new ActionRowBuilder<ButtonBuilder>().addComponents(
    new ButtonBuilder()
      .setCustomId("ticket:close:confirm")
      .setLabel("Confirmar Fechamento")
      .setEmoji("🔒")
      .setStyle(ButtonStyle.Danger),
    new ButtonBuilder().setCustomId("ticket:close:cancel").setLabel("Cancelar").setStyle(ButtonStyle.Secondary)
  );
}

export function ticketClaimedEmbed(settings: GuildSettings, staffId: string): EmbedBuilder {
  return successEmbed(settings, `${emoji("staff")} Ticket Assumido`, `Este atendimento foi assumido por <@${staffId}>.`);
}

export function ticketClosedEmbed(settings: GuildSettings, staffId: string, reason: string): EmbedBuilder {
  return errorEmbed(
    settings,
    `${emoji("lock")} Ticket Encerrado`,
    [`${divider()}`, `**Fechado por:** <@${staffId}>`, `**Motivo:** ${reason}`, `**Data:** ${formatDiscordTimestamp()}`].join("\n")
  );
}

export function transcriptEmbed(settings: GuildSettings, ticketId: string, count: number): EmbedBuilder {
  return successEmbed(
    settings,
    "Transcript Gerado",
    `O transcript do ticket \`${ticketId}\` foi gerado com **${count} mensagens**.`
  );
}

export function ticketSetupMissingEmbed(settings: GuildSettings): EmbedBuilder {
  return errorEmbed(
    settings,
    "Configuração incompleta",
    "Configure `TICKET_CATEGORY_ID`, `TICKET_LOG_CHANNEL_ID` e `STAFF_ROLE_ID` no `.env` ou na tabela `GuildConfig` antes de usar tickets."
  );
}
