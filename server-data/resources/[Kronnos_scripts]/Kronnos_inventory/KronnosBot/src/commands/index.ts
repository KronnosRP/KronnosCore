/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: index.ts.

==========================================================
*/
import type { BotCommand } from "../types/command";
import { setupTicketCommand } from "./setup-ticket";
import { setupVerificationCommand } from "./setup-verificacao";
import { staffPanelCommand } from "./painel-staff";
import { ticketAddCommand } from "./ticket-add";
import { ticketCloseCommand } from "./ticket-close";
import { ticketRemoveCommand } from "./ticket-remove";
import { ticketTranscriptCommand } from "./ticket-transcript";

export const commands: BotCommand[] = [
  setupTicketCommand,
  setupVerificationCommand,
  staffPanelCommand,
  ticketCloseCommand,
  ticketAddCommand,
  ticketRemoveCommand,
  ticketTranscriptCommand
];

export const commandMap = new Map(commands.map((command) => [command.data.name, command]));
