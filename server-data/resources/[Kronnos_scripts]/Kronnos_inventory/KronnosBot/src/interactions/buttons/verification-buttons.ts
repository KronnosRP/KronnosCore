/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: verification-buttons.ts.

==========================================================
*/
import type { ButtonInteraction } from "discord.js";
import { openVerificationModal, startVerification } from "../../modules/verification/verification.service";

export async function handleVerificationButton(interaction: ButtonInteraction): Promise<void> {
  if (interaction.customId === "verification:start") {
    await startVerification(interaction);
    return;
  }

  if (interaction.customId === "verification:modal:open") {
    await openVerificationModal(interaction);
  }
}
