/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: verification-select.ts.

==========================================================
*/
import type { StringSelectMenuInteraction } from "discord.js";
import { submitVerificationSelect } from "../../modules/verification/verification.service";

export async function handleVerificationSelect(interaction: StringSelectMenuInteraction): Promise<void> {
  await submitVerificationSelect(interaction);
}
