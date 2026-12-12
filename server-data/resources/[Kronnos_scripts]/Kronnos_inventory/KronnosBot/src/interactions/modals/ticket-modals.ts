/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: ticket-modals.ts.

==========================================================
*/
import type { ModalSubmitInteraction } from "discord.js";
import { addMemberToTicket, extractUserId, removeMemberFromTicket } from "../../modules/tickets/ticket.service";
import { getGuildSettings } from "../../modules/config/guild-config.service";
import { errorEmbed } from "../../utils/embedBuilder";
import { safeReply } from "../../utils/errors";

export async function handleTicketModal(interaction: ModalSubmitInteraction): Promise<void> {
  if (!interaction.guild) {
    return;
  }

  const settings = await getGuildSettings(interaction.guild.id);
  const input = interaction.fields.getTextInputValue("user").trim();
  const userId = extractUserId(input);

  if (!userId) {
    await safeReply(interaction, { embeds: [errorEmbed(settings, "Usuário inválido", "Informe uma menção ou ID válido.")], ephemeral: true });
    return;
  }

  if (interaction.customId === "ticket:member:add") {
    await addMemberToTicket(interaction, userId);
    return;
  }

  if (interaction.customId === "ticket:member:remove") {
    await removeMemberFromTicket(interaction, userId);
  }
}
