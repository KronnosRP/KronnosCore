/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: staff-buttons.ts.

==========================================================
*/
import type { ButtonInteraction } from "discord.js";
import { handleStaffButton } from "../../modules/staff/staff-panel.service";

export async function handleStaffPanelButton(interaction: ButtonInteraction): Promise<void> {
  await handleStaffButton(interaction);
}
