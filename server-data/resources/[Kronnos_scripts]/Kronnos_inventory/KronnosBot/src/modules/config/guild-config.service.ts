/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: guild-config.service.ts.

==========================================================
*/
import { env, type VerificationMode } from "../../config/env";
import { prisma } from "../../database/prisma";

export interface GuildSettings {
  guildId: string;
  staffRoleId?: string | null;
  ticketCategoryId?: string | null;
  ticketLogChannelId?: string | null;
  verificationLogChannelId?: string | null;
  verifiedRoleId?: string | null;
  unverifiedRoleId?: string | null;
  embedColor: string;
  serverName: string;
  serverLogo?: string | null;
  footerText: string;
  verificationMode: VerificationMode;
  maxAttempts: number;
  codeExpirationMinutes: number;
  cooldownAfterFailMinutes: number;
}

function envDefaults(guildId: string) {
  return {
    guildId,
    staffRoleId: env.STAFF_ROLE_ID,
    ticketCategoryId: env.TICKET_CATEGORY_ID,
    ticketLogChannelId: env.TICKET_LOG_CHANNEL_ID,
    verificationLogChannelId: env.VERIFICATION_LOG_CHANNEL_ID,
    verifiedRoleId: env.VERIFIED_ROLE_ID,
    unverifiedRoleId: env.UNVERIFIED_ROLE_ID,
    embedColor: env.EMBED_COLOR,
    serverName: env.SERVER_NAME,
    serverLogo: env.SERVER_LOGO,
    verificationMode: env.VERIFICATION_MODE,
    maxAttempts: env.MAX_ATTEMPTS,
    codeExpirationMinutes: env.CODE_EXPIRATION_MINUTES,
    cooldownAfterFailMinutes: env.COOLDOWN_AFTER_FAIL_MINUTES
  };
}

export async function getGuildSettings(guildId: string): Promise<GuildSettings> {
  const defaults = envDefaults(guildId);
  const config = await prisma.guildConfig.upsert({
    where: { guildId },
    create: defaults,
    update: {}
  });

  return {
    guildId,
    staffRoleId: config.staffRoleId ?? defaults.staffRoleId,
    ticketCategoryId: config.ticketCategoryId ?? defaults.ticketCategoryId,
    ticketLogChannelId: config.ticketLogChannelId ?? defaults.ticketLogChannelId,
    verificationLogChannelId: config.verificationLogChannelId ?? defaults.verificationLogChannelId,
    verifiedRoleId: config.verifiedRoleId ?? defaults.verifiedRoleId,
    unverifiedRoleId: config.unverifiedRoleId ?? defaults.unverifiedRoleId,
    embedColor: config.embedColor || defaults.embedColor,
    serverName: config.serverName || defaults.serverName,
    serverLogo: config.serverLogo ?? defaults.serverLogo,
    footerText: env.FOOTER_TEXT,
    verificationMode: config.verificationMode === "modal" ? "modal" : "select",
    maxAttempts: config.maxAttempts || defaults.maxAttempts,
    codeExpirationMinutes: config.codeExpirationMinutes || defaults.codeExpirationMinutes,
    cooldownAfterFailMinutes: config.cooldownAfterFailMinutes || defaults.cooldownAfterFailMinutes
  };
}
