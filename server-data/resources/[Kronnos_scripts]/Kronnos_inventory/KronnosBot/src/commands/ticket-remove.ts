/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: ticket-remove.ts.

==========================================================
*/
import { SlashCommandBuilder } from "discord.js";
import type { BotCommand } from "../types/command";
import { removeTicketMemberFromCommand } from "../modules/tickets/ticket.service";

export const ticketRemoveCommand: BotCommand = {
  data: new SlashCommandBuilder()
    .setName("ticket-remove")
    .setDescription("Remove um usuário do ticket atual.")
    .addUserOption((option) => option.setName("usuario").setDescription("Usuário que será removido").setRequired(true)),
  execute: removeTicketMemberFromCommand
};
