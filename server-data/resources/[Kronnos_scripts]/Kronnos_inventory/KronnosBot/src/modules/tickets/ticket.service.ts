/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: ticket.service.ts.

==========================================================
*/
import {
  ChannelType,
  PermissionFlagsBits,
  type ChatInputCommandInteraction,
  type Guild,
  GuildMember,
  type RepliableInteraction,
  type StringSelectMenuInteraction,
  type TextChannel
} from "discord.js";
import { prisma } from "../../database/prisma";
import { getGuildSettings } from "../config/guild-config.service";
import { createLog } from "../logs/log.service";
import { fetchInteractionMember, canManageTicket, isStaffMember, requireStaff } from "../../utils/permissions";
import { errorEmbed, successEmbed } from "../../utils/embedBuilder";
import { safeReply } from "../../utils/errors";
import {
  findTicketCategory,
  ticketClosedEmbed,
  ticketControls,
  ticketOpenedEmbed,
  ticketSetupMissingEmbed,
  transcriptEmbed
} from "./ticket.embeds";
import { createTicketTranscript } from "./ticket.transcript";

const ticketPermissions = [
  PermissionFlagsBits.ViewChannel,
  PermissionFlagsBits.SendMessages,
  PermissionFlagsBits.ReadMessageHistory,
  PermissionFlagsBits.AttachFiles,
  PermissionFlagsBits.EmbedLinks
];

function ticketChannelName(categoryId: string, member: GuildMember): string {
  const username = member.user.username.toLowerCase().replace(/[^a-z0-9-]/g, "").slice(0, 18) || member.id.slice(-6);
  return `ticket-${categoryId}-${username}`.slice(0, 90);
}

async function getOpenTicketByChannel(guildId: string, channelId: string) {
  return prisma.ticket.findFirst({
    where: { guildId, channelId, status: "OPEN" }
  });
}

function requireTextChannel(interaction: RepliableInteraction): TextChannel | null {
  const channel = interaction.channel;
  if (channel?.type === ChannelType.GuildText) {
    return channel;
  }

  return null;
}

async function sendTranscriptCopies(guild: Guild, channel: TextChannel, ticket: Awaited<ReturnType<typeof getOpenTicketByChannel>>) {
  if (!ticket) {
    return null;
  }

  const settings = await getGuildSettings(guild.id);
  const transcript = await createTicketTranscript(channel, ticket);
  const logChannelId = settings.ticketLogChannelId ?? settings.verificationLogChannelId;
  const logChannel = logChannelId ? await guild.channels.fetch(logChannelId).catch(() => null) : null;

  if (logChannel?.isTextBased()) {
    await logChannel
      .send({
        embeds: [transcriptEmbed(settings, ticket.id, transcript.messageCount)],
        files: [transcript.attachment()]
      })
      .catch(() => undefined);
  }

  const member = await guild.members.fetch(ticket.userId).catch(() => null);
  await member?.send({ files: [transcript.attachment()] }).catch(() => undefined);

  return transcript;
}

export async function openTicket(interaction: StringSelectMenuInteraction, categoryId: string): Promise<void> {
  if (!interaction.guild) {
    await safeReply(interaction, { content: "Este comando só pode ser usado em servidor.", ephemeral: true });
    return;
  }

  const settings = await getGuildSettings(interaction.guild.id);
  if (!settings.ticketCategoryId || !settings.staffRoleId || !settings.ticketLogChannelId) {
    await safeReply(interaction, { embeds: [ticketSetupMissingEmbed(settings)], ephemeral: true });
    return;
  }

  const member = await fetchInteractionMember(interaction);
  if (!member) {
    await safeReply(interaction, { embeds: [errorEmbed(settings, "Erro", "Não consegui carregar seu membro no servidor.")], ephemeral: true });
    return;
  }

  const existing = await prisma.ticket.findFirst({
    where: { guildId: interaction.guild.id, userId: interaction.user.id, status: "OPEN" }
  });

  if (existing) {
    await safeReply(interaction, {
      embeds: [
        errorEmbed(
          settings,
          "Ticket já aberto",
          `Você já possui um ticket aberto em <#${existing.channelId}>. Finalize o atendimento atual antes de abrir outro.`
        )
      ],
      ephemeral: true
    });
    return;
  }

  const category = findTicketCategory(categoryId);
  await interaction.deferReply({ ephemeral: true });

  const channel = await interaction.guild.channels.create({
    name: ticketChannelName(category.id, member),
    type: ChannelType.GuildText,
    parent: settings.ticketCategoryId,
    topic: `Ticket de ${interaction.user.tag} (${interaction.user.id}) | Categoria: ${category.label}`,
    permissionOverwrites: [
      { id: interaction.guild.id, deny: [PermissionFlagsBits.ViewChannel] },
      { id: interaction.user.id, allow: ticketPermissions },
      { id: interaction.client.user.id, allow: [...ticketPermissions, PermissionFlagsBits.ManageChannels] },
      { id: settings.staffRoleId, allow: [...ticketPermissions, PermissionFlagsBits.ManageMessages] }
    ]
  });

  const ticket = await prisma.ticket.create({
    data: {
      guildId: interaction.guild.id,
      channelId: channel.id,
      userId: interaction.user.id,
      category: category.id
    }
  });

  await channel.send({
    content: `<@${interaction.user.id}> <@&${settings.staffRoleId}>`,
    embeds: [ticketOpenedEmbed(settings, { ticketId: ticket.id, userId: interaction.user.id, categoryId: category.id })],
    components: [ticketControls()],
    allowedMentions: { users: [interaction.user.id], roles: [settings.staffRoleId] }
  });

  await createLog(interaction.guild, {
    type: "TICKET_OPENED",
    userId: interaction.user.id,
    channelId: channel.id,
    description: `Ticket aberto na categoria ${category.label}.`
  });

  await interaction.editReply({
    embeds: [successEmbed(settings, "Ticket criado", `Seu atendimento foi aberto em <#${channel.id}>.`)]
  });
}

export async function claimTicket(interaction: RepliableInteraction): Promise<void> {
  if (!interaction.guild || !interaction.channelId) {
    return;
  }

  const settings = await getGuildSettings(interaction.guild.id);
  if (!(await requireStaff(interaction, settings))) {
    return;
  }

  const ticket = await getOpenTicketByChannel(interaction.guild.id, interaction.channelId);
  if (!ticket) {
    await safeReply(interaction, { embeds: [errorEmbed(settings, "Ticket não encontrado", "Este canal não possui ticket aberto.")], ephemeral: true });
    return;
  }

  await prisma.ticket.update({
    where: { id: ticket.id },
    data: { claimedBy: interaction.user.id }
  });

  const channel = requireTextChannel(interaction);
  await channel?.setTopic(`${channel.topic ?? ""} | Assumido por ${interaction.user.tag}`).catch(() => undefined);
  await channel?.send({ embeds: [successEmbed(settings, "Ticket assumido", `Atendimento assumido por <@${interaction.user.id}>.`)] });

  await createLog(interaction.guild, {
    type: "TICKET_CLAIMED",
    userId: ticket.userId,
    staffId: interaction.user.id,
    channelId: ticket.channelId,
    description: `Ticket ${ticket.id} assumido.`
  });

  await safeReply(interaction, { embeds: [successEmbed(settings, "Atendimento assumido", "Você assumiu este ticket.")], ephemeral: true });
}

export async function closeTicket(interaction: RepliableInteraction, reason = "Fechado pela equipe."): Promise<void> {
  if (!interaction.guild || !interaction.channelId) {
    return;
  }

  const settings = await getGuildSettings(interaction.guild.id);
  const ticket = await getOpenTicketByChannel(interaction.guild.id, interaction.channelId);
  const member = await fetchInteractionMember(interaction);

  if (!ticket) {
    await safeReply(interaction, { embeds: [errorEmbed(settings, "Ticket não encontrado", "Este canal não possui ticket aberto.")], ephemeral: true });
    return;
  }

  if (!canManageTicket(member, ticket.userId, settings)) {
    await safeReply(interaction, {
      embeds: [errorEmbed(settings, "Acesso negado", "Apenas o dono do ticket ou a staff podem fechar este atendimento.")],
      ephemeral: true
    });
    return;
  }

  const channel = requireTextChannel(interaction);
  if (!channel) {
    await safeReply(interaction, { embeds: [errorEmbed(settings, "Canal inválido", "Só é possível fechar tickets em canais de texto.")], ephemeral: true });
    return;
  }

  await safeReply(interaction, { embeds: [successEmbed(settings, "Fechamento iniciado", "Gerando transcript e encerrando o ticket.")], ephemeral: true });

  await sendTranscriptCopies(interaction.guild, channel, ticket);
  await prisma.ticket.update({
    where: { id: ticket.id },
    data: {
      status: "CLOSED",
      closedBy: interaction.user.id,
      closeReason: reason,
      closedAt: new Date()
    }
  });

  await createLog(interaction.guild, {
    type: "TICKET_CLOSED",
    userId: ticket.userId,
    staffId: interaction.user.id,
    channelId: ticket.channelId,
    description: `Ticket ${ticket.id} fechado. Motivo: ${reason}`
  });

  await channel.send({ embeds: [ticketClosedEmbed(settings, interaction.user.id, reason)] }).catch(() => undefined);
  setTimeout(() => void channel.delete(`Ticket fechado por ${interaction.user.tag}: ${reason}`).catch(() => undefined), 5_000);
}

export async function generateTicketTranscript(interaction: RepliableInteraction): Promise<void> {
  if (!interaction.guild || !interaction.channelId) {
    return;
  }

  const settings = await getGuildSettings(interaction.guild.id);
  if (!(await requireStaff(interaction, settings))) {
    return;
  }

  const ticket = await getOpenTicketByChannel(interaction.guild.id, interaction.channelId);
  const channel = requireTextChannel(interaction);

  if (!ticket || !channel) {
    await safeReply(interaction, { embeds: [errorEmbed(settings, "Ticket não encontrado", "Este canal não possui ticket aberto.")], ephemeral: true });
    return;
  }

  await interaction.deferReply({ ephemeral: true });
  const transcript = await createTicketTranscript(channel, ticket);

  await createLog(interaction.guild, {
    type: "TICKET_TRANSCRIPT",
    userId: ticket.userId,
    staffId: interaction.user.id,
    channelId: ticket.channelId,
    description: `Transcript manual gerado para o ticket ${ticket.id}.`
  });

  await interaction.editReply({
    embeds: [transcriptEmbed(settings, ticket.id, transcript.messageCount)],
    files: [transcript.attachment()]
  });
}

export async function addMemberToTicket(interaction: RepliableInteraction, targetUserId: string): Promise<void> {
  await updateTicketMember(interaction, targetUserId, "add");
}

export async function removeMemberFromTicket(interaction: RepliableInteraction, targetUserId: string): Promise<void> {
  await updateTicketMember(interaction, targetUserId, "remove");
}

async function updateTicketMember(interaction: RepliableInteraction, targetUserId: string, mode: "add" | "remove"): Promise<void> {
  if (!interaction.guild || !interaction.channelId) {
    return;
  }

  const settings = await getGuildSettings(interaction.guild.id);
  if (!(await requireStaff(interaction, settings))) {
    return;
  }

  const ticket = await getOpenTicketByChannel(interaction.guild.id, interaction.channelId);
  const channel = requireTextChannel(interaction);

  if (!ticket || !channel) {
    await safeReply(interaction, { embeds: [errorEmbed(settings, "Ticket não encontrado", "Este canal não possui ticket aberto.")], ephemeral: true });
    return;
  }

  const target = await interaction.guild.members.fetch(targetUserId).catch(() => null);
  if (!target) {
    await safeReply(interaction, { embeds: [errorEmbed(settings, "Usuário não encontrado", "Informe um ID ou menção válida.")], ephemeral: true });
    return;
  }

  if (mode === "add") {
    await channel.permissionOverwrites.edit(target.id, { ViewChannel: true, SendMessages: true, ReadMessageHistory: true });
  } else {
    await channel.permissionOverwrites.delete(target.id).catch(() => undefined);
  }

  await createLog(interaction.guild, {
    type: mode === "add" ? "TICKET_MEMBER_ADDED" : "TICKET_MEMBER_REMOVED",
    userId: target.id,
    staffId: interaction.user.id,
    channelId: ticket.channelId,
    description: `${mode === "add" ? "Adicionado" : "Removido"} no ticket ${ticket.id}.`
  });

  await safeReply(interaction, {
    embeds: [
      successEmbed(
        settings,
        mode === "add" ? "Membro adicionado" : "Membro removido",
        `<@${target.id}> foi ${mode === "add" ? "adicionado ao" : "removido do"} ticket.`
      )
    ],
    ephemeral: true
  });
}

export function extractUserId(input: string): string | null {
  return input.match(/^<@!?(\d+)>$/)?.[1] ?? input.match(/^(\d{15,25})$/)?.[1] ?? null;
}

export async function closeTicketFromCommand(interaction: ChatInputCommandInteraction): Promise<void> {
  await closeTicket(interaction, interaction.options.getString("motivo") ?? "Fechado pela equipe.");
}

export async function addTicketMemberFromCommand(interaction: ChatInputCommandInteraction): Promise<void> {
  const user = interaction.options.getUser("usuario", true);
  await addMemberToTicket(interaction, user.id);
}

export async function removeTicketMemberFromCommand(interaction: ChatInputCommandInteraction): Promise<void> {
  const user = interaction.options.getUser("usuario", true);
  await removeMemberFromTicket(interaction, user.id);
}
