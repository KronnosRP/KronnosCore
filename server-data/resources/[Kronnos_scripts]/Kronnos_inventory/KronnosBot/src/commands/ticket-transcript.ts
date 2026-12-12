/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: ticket-transcript.ts.

==========================================================
*/
import { SlashCommandBuilder } from "discord.js";
import type { BotCommand } from "../types/command";
import { generateTicketTranscript } from "../modules/tickets/ticket.service";

export const ticketTranscriptCommand: BotCommand = {
  data: new SlashCommandBuilder()
    .setName("ticket-transcript")
    .setDescription("Gera transcript HTML do ticket atual."),
  execute: generateTicketTranscript
};
