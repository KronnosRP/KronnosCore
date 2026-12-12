/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: ticket.transcript.ts.

==========================================================
*/
import { AttachmentBuilder, type Message, type TextChannel } from "discord.js";
import type { Ticket } from "@prisma/client";
import { formatDateTime } from "../../utils/time";

export interface TranscriptResult {
  filename: string;
  html: string;
  messageCount: number;
  attachment(): AttachmentBuilder;
}

function escapeHtml(value: string): string {
  return value
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#039;");
}

async function fetchMessages(channel: TextChannel, limit = 1000): Promise<Message<true>[]> {
  const messages: Message<true>[] = [];
  let before: string | undefined;

  while (messages.length < limit) {
    const batch = await channel.messages.fetch({ limit: Math.min(100, limit - messages.length), before });
    if (batch.size === 0) {
      break;
    }

    messages.push(...batch.values());
    before = batch.last()?.id;

    if (batch.size < 100) {
      break;
    }
  }

  return messages.sort((a, b) => a.createdTimestamp - b.createdTimestamp);
}

function renderMessage(message: Message<true>): string {
  const attachments = [...message.attachments.values()]
    .map((attachment) => `<a href="${escapeHtml(attachment.url)}">${escapeHtml(attachment.name ?? attachment.url)}</a>`)
    .join("<br>");
  const embeds = message.embeds.length > 0 ? `<div class="embeds">${message.embeds.length} embed(s)</div>` : "";
  const content = message.content ? escapeHtml(message.content) : "<span class=\"muted\">Sem texto</span>";

  return `
    <article class="message">
      <img class="avatar" src="${escapeHtml(message.author.displayAvatarURL())}" alt="">
      <div class="body">
        <div class="meta">
          <strong>${escapeHtml(message.author.tag)}</strong>
          <span>${escapeHtml(formatDateTime(message.createdAt))}</span>
        </div>
        <div class="content">${content.replaceAll("\n", "<br>")}</div>
        ${attachments ? `<div class="attachments">${attachments}</div>` : ""}
        ${embeds}
      </div>
    </article>`;
}

export async function createTicketTranscript(channel: TextChannel, ticket: Ticket): Promise<TranscriptResult> {
  const messages = await fetchMessages(channel);
  const filename = `transcript-${ticket.id}.html`;
  const html = `<!doctype html>
<html lang="pt-BR">
<head>
  <meta charset="utf-8">
  <title>Transcript ${escapeHtml(ticket.id)}</title>
  <style>
    body { margin: 0; background: #0f1117; color: #edf0f7; font-family: Inter, Arial, sans-serif; }
    header { padding: 28px 32px; border-bottom: 1px solid #2a2f3a; background: #151924; }
    h1 { margin: 0 0 10px; font-size: 24px; }
    .summary { color: #b9c0cf; line-height: 1.5; }
    main { padding: 24px 32px; }
    .message { display: flex; gap: 14px; padding: 16px 0; border-bottom: 1px solid #202634; }
    .avatar { width: 42px; height: 42px; border-radius: 50%; }
    .body { flex: 1; min-width: 0; }
    .meta { display: flex; gap: 10px; align-items: baseline; color: #d7dceb; }
    .meta span, .muted { color: #8d96aa; font-size: 13px; }
    .content { margin-top: 6px; white-space: normal; overflow-wrap: anywhere; line-height: 1.45; }
    .attachments, .embeds { margin-top: 8px; color: #c9a227; }
    a { color: #c9a227; }
  </style>
</head>
<body>
  <header>
    <h1>Transcript do Ticket</h1>
    <div class="summary">
      <div><strong>ID:</strong> ${escapeHtml(ticket.id)}</div>
      <div><strong>Categoria:</strong> ${escapeHtml(ticket.category)}</div>
      <div><strong>Usuário:</strong> ${escapeHtml(ticket.userId)}</div>
      <div><strong>Criado em:</strong> ${escapeHtml(formatDateTime(ticket.createdAt))}</div>
      <div><strong>Mensagens:</strong> ${messages.length}</div>
    </div>
  </header>
  <main>${messages.map(renderMessage).join("\n")}</main>
</body>
</html>`;

  return {
    filename,
    html,
    messageCount: messages.length,
    attachment() {
      return new AttachmentBuilder(Buffer.from(html, "utf8"), { name: filename });
    }
  };
}
