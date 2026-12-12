/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: log.service.ts.

==========================================================
*/
import type { Guild } from "discord.js";
import { prisma } from "../../database/prisma";
import { getGuildSettings } from "../config/guild-config.service";
import { logEmbed } from "./log.embeds";

export type LogType =
  | "TICKET_OPENED"
  | "TICKET_CLOSED"
  | "TICKET_CLAIMED"
  | "TICKET_TRANSCRIPT"
  | "TICKET_MEMBER_ADDED"
  | "TICKET_MEMBER_REMOVED"
  | "VERIFICATION_SUCCESS"
  | "VERIFICATION_FAILED"
  | "VERIFICATION_BLOCKED"
  | "VERIFICATION_EXPIRED"
  | "VERIFICATION_ROLE_ERROR"
  | "STAFF_COMMAND"
  | "STAFF_PANEL"
  | "SYSTEM";

export interface CreateLogInput {
  type: LogType;
  userId?: string | null;
  staffId?: string | null;
  channelId?: string | null;
  description: string;
}

function resolveLogChannelId(type: LogType, settings: Awaited<ReturnType<typeof getGuildSettings>>): string | null | undefined {
  if (type.startsWith("VERIFICATION")) {
    return settings.verificationLogChannelId ?? settings.ticketLogChannelId;
  }

  return settings.ticketLogChannelId ?? settings.verificationLogChannelId;
}

export async function createLog(guild: Guild, input: CreateLogInput): Promise<void> {
  const settings = await getGuildSettings(guild.id);
  const log = await prisma.log.create({
    data: {
      guildId: guild.id,
      type: input.type,
      userId: input.userId,
      staffId: input.staffId,
      channelId: input.channelId,
      description: input.description
    }
  });

  const logChannelId = resolveLogChannelId(input.type, settings);
  if (!logChannelId) {
    return;
  }

  const channel = await guild.channels.fetch(logChannelId).catch(() => null);
  if (!channel?.isTextBased()) {
    return;
  }

  await channel
    .send({
      embeds: [
        logEmbed(settings, {
          ...input,
          createdAt: log.createdAt
        })
      ]
    })
    .catch(() => undefined);
}

export async function getRecentLogs(guildId: string, take = 8) {
  return prisma.log.findMany({
    where: { guildId },
    orderBy: { createdAt: "desc" },
    take
  });
}
