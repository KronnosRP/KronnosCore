/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: ticket-buttons.ts.

==========================================================
*/
import {
  ActionRowBuilder,
  ButtonInteraction,
  ModalBuilder,
  TextInputBuilder,
  TextInputStyle
} from "discord.js";
import { closeTicket, claimTicket, generateTicketTranscript } from "../../modules/tickets/ticket.service";
import { ticketCloseConfirmRow } from "../../modules/tickets/ticket.embeds";
import { getGuildSettings } from "../../modules/config/guild-config.service";
import { requireStaff } from "../../utils/permissions";
import { baseEmbed, successEmbed } from "../../utils/embedBuilder";

function memberModal(action: "add" | "remove"): ModalBuilder {
  return new ModalBuilder()
    .setCustomId(`ticket:member:${action}`)
    .setTitle(action === "add" ? "Adicionar membro" : "Remover membro")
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

export async function handleTicketButton(interaction: ButtonInteraction): Promise<void> {
  if (!interaction.guild) {
    return;
  }

  const settings = await getGuildSettings(interaction.guild.id);

  if (interaction.customId === "ticket:close") {
    await interaction.reply({
      embeds: [baseEmbed(settings, "Confirmar fechamento", "Deseja realmente fechar este ticket? O transcript será gerado antes.")],
      components: [ticketCloseConfirmRow()],
      ephemeral: true
    });
    return;
  }

  if (interaction.customId === "ticket:close:confirm") {
    await closeTicket(interaction, "Fechado pelo painel de tickets.");
    return;
  }

  if (interaction.customId === "ticket:close:cancel") {
    await interaction.update({ embeds: [successEmbed(settings, "Cancelado", "O ticket continuará aberto.")], components: [] });
    return;
  }

  if (interaction.customId === "ticket:claim") {
    await claimTicket(interaction);
    return;
  }

  if (interaction.customId === "ticket:transcript") {
    await generateTicketTranscript(interaction);
    return;
  }

  if (interaction.customId === "ticket:add" || interaction.customId === "ticket:remove") {
    if (!(await requireStaff(interaction, settings))) {
      return;
    }

    await interaction.showModal(memberModal(interaction.customId === "ticket:add" ? "add" : "remove"));
  }
}
