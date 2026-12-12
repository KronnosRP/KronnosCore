/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: ticket-select.ts.

==========================================================
*/
import type { StringSelectMenuInteraction } from "discord.js";
import { openTicket } from "../../modules/tickets/ticket.service";

export async function handleTicketSelect(interaction: StringSelectMenuInteraction): Promise<void> {
  const categoryId = interaction.values[0];
  if (!categoryId) {
    return;
  }

  await openTicket(interaction, categoryId);
}
