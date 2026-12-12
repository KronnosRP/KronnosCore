/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: painel-staff.ts.

==========================================================
*/
import { SlashCommandBuilder } from "discord.js";
import type { BotCommand } from "../types/command";
import { showStaffPanel } from "../modules/staff/staff-panel.service";

export const staffPanelCommand: BotCommand = {
  data: new SlashCommandBuilder().setName("painel-staff").setDescription("Abre o painel operacional da staff."),
  execute: showStaffPanel
};
