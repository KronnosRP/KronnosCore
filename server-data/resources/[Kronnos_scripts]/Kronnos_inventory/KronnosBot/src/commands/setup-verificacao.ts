/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: setup-verificacao.ts.

==========================================================
*/
import { SlashCommandBuilder } from "discord.js";
import type { BotCommand } from "../types/command";
import { getGuildSettings } from "../modules/config/guild-config.service";
import { createLog } from "../modules/logs/log.service";
import { verificationPanelButton, verificationPanelEmbed } from "../modules/verification/verification.embeds";
import { requireStaff } from "../utils/permissions";
import { errorEmbed, successEmbed } from "../utils/embedBuilder";
import { safeReply } from "../utils/errors";

export const setupVerificationCommand: BotCommand = {
  data: new SlashCommandBuilder()
    .setName("setup-verificacao")
    .setDescription("Envia o painel de verificação por código."),

  async execute(interaction) {
    if (!interaction.guild || !interaction.channel?.isTextBased()) {
      await safeReply(interaction, { content: "Use este comando em um canal de texto do servidor.", ephemeral: true });
      return;
    }

    const settings = await getGuildSettings(interaction.guild.id);
    if (!(await requireStaff(interaction, settings))) {
      return;
    }

    if (!settings.verifiedRoleId || !settings.verificationLogChannelId) {
      await safeReply(interaction, {
        embeds: [
          errorEmbed(
            settings,
            "Configuração incompleta",
            "Configure `VERIFIED_ROLE_ID` e `VERIFICATION_LOG_CHANNEL_ID` antes de ativar a verificação."
          )
        ],
        ephemeral: true
      });
      return;
    }

    const channel = interaction.channel;
    if (!("send" in channel)) {
      await safeReply(interaction, { embeds: [errorEmbed(settings, "Canal inválido", "Não consigo enviar mensagens neste canal.")], ephemeral: true });
      return;
    }

    await channel.send({
      embeds: [verificationPanelEmbed(settings)],
      components: [verificationPanelButton()]
    });

    await createLog(interaction.guild, {
      type: "STAFF_COMMAND",
      staffId: interaction.user.id,
      channelId: interaction.channelId,
      description: "Painel de verificação configurado."
    });

    await interaction.reply({
      embeds: [successEmbed(settings, "Painel enviado", "A verificação por código foi enviada neste canal.")],
      ephemeral: true
    });
  }
};
