/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: ticket-add.ts.

==========================================================
*/
import { SlashCommandBuilder } from "discord.js";
import type { BotCommand } from "../types/command";
import { addTicketMemberFromCommand } from "../modules/tickets/ticket.service";

export const ticketAddCommand: BotCommand = {
  data: new SlashCommandBuilder()
    .setName("ticket-add")
    .setDescription("Adiciona um usuário ao ticket atual.")
    .addUserOption((option) => option.setName("usuario").setDescription("Usuário que será adicionado").setRequired(true)),
  execute: addTicketMemberFromCommand
};
