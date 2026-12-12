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
import type { EmbedBuilder, Interaction } from "discord.js";
import { commandMap } from "../commands";
import { getGuildSettings } from "../modules/config/guild-config.service";
import { createLog } from "../modules/logs/log.service";
import { errorEmbed } from "../utils/embedBuilder";
import { safeReply, toUserError } from "../utils/errors";
import { handleStaffPanelButton } from "./buttons/staff-buttons";
import { handleTicketButton } from "./buttons/ticket-buttons";
import { handleVerificationButton } from "./buttons/verification-buttons";
import { handleStaffModal } from "./modals/staff-modals";
import { handleTicketModal } from "./modals/ticket-modals";
import { handleVerificationModal } from "./modals/verification-modals";
import { handleTicketSelect } from "./selectMenus/ticket-select";
import { handleVerificationSelect } from "./selectMenus/verification-select";

export async function handleInteraction(interaction: Interaction): Promise<void> {
  try {
    if (interaction.isChatInputCommand()) {
      const command = commandMap.get(interaction.commandName);
      if (!command) {
        return;
      }

      await command.execute(interaction);
      return;
    }

    if (interaction.isButton()) {
      if (interaction.customId.startsWith("ticket:")) {
        await handleTicketButton(interaction);
        return;
      }

      if (interaction.customId.startsWith("verification:")) {
        await handleVerificationButton(interaction);
        return;
      }

      if (interaction.customId.startsWith("staff:")) {
        await handleStaffPanelButton(interaction);
        return;
      }
    }

    if (interaction.isStringSelectMenu()) {
      if (interaction.customId === "ticket:open") {
        await handleTicketSelect(interaction);
        return;
      }

      if (interaction.customId === "verification:select") {
        await handleVerificationSelect(interaction);
      }
    }

    if (interaction.isModalSubmit()) {
      if (interaction.customId.startsWith("ticket:")) {
        await handleTicketModal(interaction);
        return;
      }

      if (interaction.customId === "verification:modal") {
        await handleVerificationModal(interaction);
        return;
      }

      if (interaction.customId === "staff:query:user") {
        await handleStaffModal(interaction);
      }
    }
  } catch (error) {
    console.error("Erro ao processar interação:", error);

    if (interaction.guild) {
      await createLog(interaction.guild, {
        type: "SYSTEM",
        userId: interaction.user?.id,
        channelId: interaction.channelId,
        description: `Erro em interação: ${toUserError(error)}`
      }).catch(() => undefined);
    }

    if (interaction.isRepliable()) {
      const settings = interaction.guild ? await getGuildSettings(interaction.guild.id) : null;
      await safeReply(interaction, {
        embeds: [
          settings
            ? errorEmbed(settings, "Erro inesperado", toUserError(error))
            : undefined
        ].filter((embed): embed is EmbedBuilder => embed !== undefined),
        content: settings ? undefined : toUserError(error),
        ephemeral: true
      });
    }
  }
}
