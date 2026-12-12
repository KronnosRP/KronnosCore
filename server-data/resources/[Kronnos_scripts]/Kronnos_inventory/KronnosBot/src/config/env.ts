/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: env.ts.

==========================================================
*/
import "dotenv/config";
import { z } from "zod";

const emptyToUndefined = (value: unknown) => (value === "" ? undefined : value);
const optionalString = z.preprocess(emptyToUndefined, z.string().trim().min(1).optional());

const envSchema = z.object({
  DISCORD_TOKEN: z.string().trim().min(1, "DISCORD_TOKEN e obrigatorio"),
  CLIENT_ID: z.string().trim().min(1, "CLIENT_ID e obrigatorio"),
  GUILD_ID: optionalString,
  DATABASE_URL: optionalString,

  STAFF_ROLE_ID: optionalString,
  TICKET_CATEGORY_ID: optionalString,
  TICKET_LOG_CHANNEL_ID: optionalString,
  VERIFICATION_LOG_CHANNEL_ID: optionalString,
  VERIFIED_ROLE_ID: optionalString,
  UNVERIFIED_ROLE_ID: optionalString,

  SERVER_NAME: z.string().trim().min(1).default("Kronnos"),
  SERVER_LOGO: optionalString,
  FOOTER_TEXT: z.string().trim().min(1).default("KronnosBot"),
  EMBED_COLOR: z.string().trim().min(1).default("#C9A227"),

  VERIFICATION_MODE: z.enum(["select", "modal"]).default("select"),
  MAX_ATTEMPTS: z.coerce.number().int().positive().default(3),
  CODE_EXPIRATION_MINUTES: z.coerce.number().int().positive().default(5),
  COOLDOWN_AFTER_FAIL_MINUTES: z.coerce.number().int().positive().default(15),

  EMOJI_TICKET: z.string().trim().default("🎫"),
  EMOJI_VERIFY: z.string().trim().default("✅"),
  EMOJI_WARNING: z.string().trim().default("⚠️"),
  EMOJI_GIFT: z.string().trim().default("🎁"),
  EMOJI_STAFF: z.string().trim().default("🛠️"),
  EMOJI_LOGS: z.string().trim().default("📋"),
  EMOJI_LOCK: z.string().trim().default("🔒"),
  EMOJI_USER: z.string().trim().default("👤"),
  EMOJI_CHART: z.string().trim().default("📊")
});

const parsed = envSchema.safeParse(process.env);

if (!parsed.success) {
  const message = parsed.error.issues.map((issue) => `${issue.path.join(".")}: ${issue.message}`).join("\n");
  throw new Error(`Configuracao de ambiente invalida:\n${message}`);
}

export const env = parsed.data;
export type VerificationMode = typeof env.VERIFICATION_MODE;
