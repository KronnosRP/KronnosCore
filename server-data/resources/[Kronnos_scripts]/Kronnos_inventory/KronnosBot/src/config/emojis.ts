/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: emojis.ts.

==========================================================
*/
import type { Guild } from "discord.js";
import { env } from "./env";

export const fallbackEmojis = {
  ticket: "🎫",
  verify: "✅",
  warning: "⚠️",
  gift: "🎁",
  staff: "🛠️",
  logs: "📋",
  lock: "🔒",
  user: "👤",
  chart: "📊"
} as const;

const configuredEmojis = {
  ticket: env.EMOJI_TICKET,
  verify: env.EMOJI_VERIFY,
  warning: env.EMOJI_WARNING,
  gift: env.EMOJI_GIFT,
  staff: env.EMOJI_STAFF,
  logs: env.EMOJI_LOGS,
  lock: env.EMOJI_LOCK,
  user: env.EMOJI_USER,
  chart: env.EMOJI_CHART
} as const;

export type EmojiKey = keyof typeof fallbackEmojis;

export function emoji(key: EmojiKey, guild?: Guild | null): string {
  const configured = configuredEmojis[key] || fallbackEmojis[key];
  const customEmojiId = configured.match(/^<a?:[a-zA-Z0-9_]+:(\d+)>$/)?.[1];

  if (customEmojiId && guild && !guild.emojis.cache.has(customEmojiId)) {
    return fallbackEmojis[key];
  }

  return configured;
}
