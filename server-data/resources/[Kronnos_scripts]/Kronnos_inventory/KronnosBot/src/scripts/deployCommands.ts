/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: deployCommands.ts.

==========================================================
*/
import { REST, Routes } from "discord.js";
import { env } from "../config/env";
import { commands } from "../commands";

const rest = new REST({ version: "10" }).setToken(env.DISCORD_TOKEN);
const body = commands.map((command) => command.data.toJSON());

async function deployCommands() {
  if (env.GUILD_ID) {
    await rest.put(Routes.applicationGuildCommands(env.CLIENT_ID, env.GUILD_ID), { body });
    console.log(`Registrados ${body.length} slash commands no servidor ${env.GUILD_ID}.`);
    return;
  }

  await rest.put(Routes.applicationCommands(env.CLIENT_ID), { body });
  console.log(`Registrados ${body.length} slash commands globais.`);
}

void deployCommands().catch((error) => {
  console.error("Falha ao registrar slash commands:", error);
  process.exit(1);
});
