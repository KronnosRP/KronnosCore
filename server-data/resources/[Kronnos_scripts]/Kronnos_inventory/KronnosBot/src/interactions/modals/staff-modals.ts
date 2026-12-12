/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: staff-modals.ts.

==========================================================
*/
import type { ModalSubmitInteraction } from "discord.js";
import { submitUserQuery } from "../../modules/staff/staff-panel.service";

export async function handleStaffModal(interaction: ModalSubmitInteraction): Promise<void> {
  await submitUserQuery(interaction);
}
