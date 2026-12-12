/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: verification-modals.ts.

==========================================================
*/
import type { ModalSubmitInteraction } from "discord.js";
import { submitVerificationModal } from "../../modules/verification/verification.service";

export async function handleVerificationModal(interaction: ModalSubmitInteraction): Promise<void> {
  await submitVerificationModal(interaction);
}
