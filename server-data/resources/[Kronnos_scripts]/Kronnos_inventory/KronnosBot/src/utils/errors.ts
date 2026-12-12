/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: errors.ts.

==========================================================
*/
import type { InteractionReplyOptions, RepliableInteraction } from "discord.js";

export function toUserError(error: unknown): string {
  if (error instanceof Error && error.message) {
    return error.message;
  }

  return "Ocorreu um erro inesperado. A staff foi notificada se o canal de logs estiver configurado.";
}

export async function safeReply(interaction: RepliableInteraction, options: InteractionReplyOptions): Promise<void> {
  const payload: InteractionReplyOptions = { ...options, ephemeral: options.ephemeral ?? true };

  if (interaction.deferred || interaction.replied) {
    await interaction.followUp(payload).catch(() => undefined);
    return;
  }

  await interaction.reply(payload).catch(() => undefined);
}
