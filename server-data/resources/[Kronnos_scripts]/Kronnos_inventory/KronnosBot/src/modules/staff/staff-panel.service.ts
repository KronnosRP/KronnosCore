/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: staff-panel.service.ts.

==========================================================
*/
import type { ButtonInteraction, ChatInputCommandInteraction, ModalSubmitInteraction } from "discord.js";
import { prisma } from "../../database/prisma";
import { getGuildSettings } from "../config/guild-config.service";
import { createLog, getRecentLogs } from "../logs/log.service";
import { recentLogsEmbed } from "../logs/log.embeds";
import { requireStaff } from "../../utils/permissions";
import { errorEmbed } from "../../utils/embedBuilder";
import { safeReply } from "../../utils/errors";
import { extractUserId } from "../tickets/ticket.service";
import {
  staffPanelButtons,
  staffPanelEmbed,
  staffStatsEmbed,
  ticketsOverviewEmbed,
  userHistoryEmbed,
  userQueryModal,
  verificationsOverviewEmbed,
  type StaffPanelStats
} from "./staff-panel.embeds";

function startOfToday(): Date {
  const date = new Date();
  date.setHours(0, 0, 0, 0);
  return date;
}

async function getStats(guildId: string, guildMembers: number): Promise<StaffPanelStats> {
  const [openTickets, verifiedToday, recentLogs] = await Promise.all([
    prisma.ticket.count({ where: { guildId, status: "OPEN" } }),
    prisma.verification.count({ where: { guildId, verified: true, verifiedAt: { gte: startOfToday() } } }),
    prisma.log.count({ where: { guildId, createdAt: { gte: startOfToday() } } })
  ]);

  return { openTickets, verifiedToday, recentLogs, guildMembers };
}

export async function showStaffPanel(interaction: ChatInputCommandInteraction): Promise<void> {
  if (!interaction.guild) {
    await safeReply(interaction, { content: "Este painel só pode ser usado em servidor.", ephemeral: true });
    return;
  }

  const settings = await getGuildSettings(interaction.guild.id);
  if (!(await requireStaff(interaction, settings))) {
    return;
  }

  const stats = await getStats(interaction.guild.id, interaction.guild.memberCount);
  await createLog(interaction.guild, {
    type: "STAFF_PANEL",
    staffId: interaction.user.id,
    description: "Painel staff aberto."
  });

  await interaction.reply({
    embeds: [staffPanelEmbed(settings, stats)],
    components: [staffPanelButtons()],
    ephemeral: true
  });
}

export async function handleStaffButton(interaction: ButtonInteraction): Promise<void> {
  if (!interaction.guild) {
    return;
  }

  const settings = await getGuildSettings(interaction.guild.id);
  if (!(await requireStaff(interaction, settings))) {
    return;
  }

  if (interaction.customId === "staff:query") {
    await interaction.showModal(userQueryModal());
    return;
  }

  if (interaction.customId === "staff:tickets") {
    const tickets = await prisma.ticket.findMany({
      where: { guildId: interaction.guild.id, status: "OPEN" },
      orderBy: { createdAt: "desc" },
      take: 10
    });
    await interaction.update({ embeds: [ticketsOverviewEmbed(settings, tickets)], components: [staffPanelButtons()] });
    return;
  }

  if (interaction.customId === "staff:verifications") {
    const [verifications, totalToday] = await Promise.all([
      prisma.verification.findMany({
        where: { guildId: interaction.guild.id, verified: true, verifiedAt: { gte: startOfToday() } },
        orderBy: { verifiedAt: "desc" },
        take: 10
      }),
      prisma.verification.count({ where: { guildId: interaction.guild.id, verified: true, verifiedAt: { gte: startOfToday() } } })
    ]);
    await interaction.update({ embeds: [verificationsOverviewEmbed(settings, verifications, totalToday)], components: [staffPanelButtons()] });
    return;
  }

  if (interaction.customId === "staff:logs") {
    const logs = await getRecentLogs(interaction.guild.id, 8);
    await interaction.update({ embeds: [recentLogsEmbed(settings, logs)], components: [staffPanelButtons()] });
    return;
  }

  if (interaction.customId === "staff:stats") {
    const stats = await getStats(interaction.guild.id, interaction.guild.memberCount);
    await interaction.update({ embeds: [staffStatsEmbed(settings, stats)], components: [staffPanelButtons()] });
  }
}

export async function submitUserQuery(interaction: ModalSubmitInteraction): Promise<void> {
  if (!interaction.guild) {
    return;
  }

  const settings = await getGuildSettings(interaction.guild.id);
  if (!(await requireStaff(interaction, settings))) {
    return;
  }

  const userInput = interaction.fields.getTextInputValue("user").trim();
  const userId = extractUserId(userInput);

  if (!userId) {
    await safeReply(interaction, { embeds: [errorEmbed(settings, "Usuário inválido", "Informe uma menção ou ID válido.")], ephemeral: true });
    return;
  }

  const [openTickets, closedTickets, verification, latestTickets, latestLogs] = await Promise.all([
    prisma.ticket.count({ where: { guildId: interaction.guild.id, userId, status: "OPEN" } }),
    prisma.ticket.count({ where: { guildId: interaction.guild.id, userId, status: "CLOSED" } }),
    prisma.verification.findUnique({ where: { guildId_userId: { guildId: interaction.guild.id, userId } } }),
    prisma.ticket.findMany({
      where: { guildId: interaction.guild.id, userId },
      orderBy: { createdAt: "desc" },
      take: 5
    }),
    prisma.log.findMany({
      where: { guildId: interaction.guild.id, OR: [{ userId }, { staffId: userId }] },
      orderBy: { createdAt: "desc" },
      take: 5
    })
  ]);

  await createLog(interaction.guild, {
    type: "STAFF_COMMAND",
    staffId: interaction.user.id,
    userId,
    description: "Consulta de usuário no painel staff."
  });

  await interaction.reply({
    embeds: [userHistoryEmbed(settings, { userId, openTickets, closedTickets, verification, latestTickets, latestLogs })],
    ephemeral: true
  });
}
