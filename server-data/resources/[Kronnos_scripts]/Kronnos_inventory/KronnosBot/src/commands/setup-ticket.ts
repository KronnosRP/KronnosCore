/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: setup-ticket.ts.

==========================================================
*/
import { SlashCommandBuilder } from "discord.js";
import type { BotCommand } from "../types/command";
import { getGuildSettings } from "../modules/config/guild-config.service";
import { createLog } from "../modules/logs/log.service";
import { ticketCategorySelect, ticketPanelEmbed, ticketSetupMissingEmbed } from "../modules/tickets/ticket.embeds";
import { requireStaff } from "../utils/permissions";
import { errorEmbed, successEmbed } from "../utils/embedBuilder";
import { safeReply } from "../utils/errors";

export const setupTicketCommand: BotCommand = {
  data: new SlashCommandBuilder()
    .setName("setup-ticket")
    .setDescription("Envia o painel profissional para abertura de tickets."),

  async execute(interaction) {
    if (!interaction.guild || !interaction.channel?.isTextBased()) {
      await safeReply(interaction, { content: "Use este comando em um canal de texto do servidor.", ephemeral: true });
      return;
    }

    const settings = await getGuildSettings(interaction.guild.id);
    if (!(await requireStaff(interaction, settings))) {
      return;
    }

    if (!settings.ticketCategoryId || !settings.staffRoleId || !settings.ticketLogChannelId) {
      await safeReply(interaction, { embeds: [ticketSetupMissingEmbed(settings)], ephemeral: true });
      return;
    }

    const channel = interaction.channel;
    if (!("send" in channel)) {
      await safeReply(interaction, { embeds: [errorEmbed(settings, "Canal inválido", "Não consigo enviar mensagens neste canal.")], ephemeral: true });
      return;
    }

    await channel.send({
      embeds: [ticketPanelEmbed(settings)],
      components: [ticketCategorySelect()]
    });

    await createLog(interaction.guild, {
      type: "STAFF_COMMAND",
      staffId: interaction.user.id,
      channelId: interaction.channelId,
      description: "Painel de tickets configurado."
    });

    await interaction.reply({
      embeds: [successEmbed(settings, "Painel enviado", "A central de atendimento foi enviada neste canal.")],
      ephemeral: true
    });
  }
};
