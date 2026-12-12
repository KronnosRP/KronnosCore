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
import { Events } from "discord.js";
import { env } from "./config/env";
import { client } from "./client";
import { handleInteraction } from "./interactions";
import { prisma } from "./database/prisma";

client.once(Events.ClientReady, (readyClient) => {
  console.log(`KronnosBot online como ${readyClient.user.tag}`);
  readyClient.user.setPresence({
    activities: [{ name: "Kronnos RP | Tickets e Verificação" }],
    status: "online"
  });
});

client.on(Events.InteractionCreate, (interaction) => {
  void handleInteraction(interaction);
});

client.on(Events.Error, (error) => {
  console.error("Erro do cliente Discord:", error);
});

process.on("unhandledRejection", (reason) => {
  console.error("Promise rejeitada sem tratamento:", reason);
});

process.on("uncaughtException", (error) => {
  console.error("Exceção não capturada:", error);
});

async function shutdown(signal: string) {
  console.log(`Recebido ${signal}. Encerrando KronnosBot...`);
  client.destroy();
  await prisma.$disconnect();
  process.exit(0);
}

process.once("SIGINT", () => void shutdown("SIGINT"));
process.once("SIGTERM", () => void shutdown("SIGTERM"));

void client.login(env.DISCORD_TOKEN);
