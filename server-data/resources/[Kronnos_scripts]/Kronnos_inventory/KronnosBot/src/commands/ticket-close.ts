/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: ticket-close.ts.

==========================================================
*/
import { SlashCommandBuilder } from "discord.js";
import type { BotCommand } from "../types/command";
import { closeTicketFromCommand } from "../modules/tickets/ticket.service";

export const ticketCloseCommand: BotCommand = {
  data: new SlashCommandBuilder()
    .setName("ticket-close")
    .setDescription("Fecha o ticket atual com transcript e logs.")
    .addStringOption((option) =>
      option.setName("motivo").setDescription("Motivo do fechamento").setMaxLength(300).setRequired(false)
    ),
  execute: closeTicketFromCommand
};
