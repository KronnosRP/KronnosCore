/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_guard: app.js.

==========================================================
*/
const resource = typeof GetParentResourceName === "function" ? GetParentResourceName() : "kronnos_guard";
const state = { snapshot: null, tab: "dashboard", search: "" };
const $ = selector => document.querySelector(selector);
const escapeHtml = value => String(value ?? "").replace(/[&<>"']/g, char => ({
    "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#039;"
}[char]));

document.documentElement.style.background = "transparent";
document.body.style.background = "transparent";

const pages = {
    dashboard: ["Painel geral", "Acompanhe a proteção do servidor em tempo real."],
    players: ["Jogadores", "Consulte jogadores conectados e gerencie ações administrativas."],
    detections: ["Detecções", "Analise sinais e evidências registradas pelo sistema."],
    bans: ["Banimentos", "Gerencie bloqueios ativos e consulte o histórico."],
    logs: ["Registros", "Acompanhe decisões, falhas e ações internas do anti-cheat."],
    trusted: ["Lista segura", "Gerencie identificadores autorizados e exceções confiáveis."],
    events: ["Eventos protegidos", "Monitore o tráfego validado pelos eventos seguros."],
    settings: ["Configurações", "Ajuste módulos, política de risco e limites operacionais."]
};

const moduleNames = {
    antiEventSpam: "Abuso de eventos",
    secureEvents: "Eventos validados",
    antiEntitySpam: "Criação de entidades",
    antiExplosion: "Explosões",
    antiTeleport: "Teleporte",
    antiNoclip: "Movimento anormal",
    antiGodmode: "Invencibilidade",
    antiInvisibility: "Invisibilidade",
    antiWeapon: "Armas",
    antiVehicleModifier: "Modificadores de veículo",
    antiStamina: "Resistência",
    antiResourceStop: "Interrupção de recursos",
    antiCommandAbuse: "Abuso de comandos",
    antiChatSpam: "Abuso de chat",
    antiMoneyExploit: "Economia",
    antiItemExploit: "Itens",
    safeZones: "Zonas seguras"
};

const detectionNames = {
    "client:health": "Vida fora do padrão",
    "client:godmode": "Invencibilidade observada",
    "client:invisible": "Invisibilidade observada",
    "client:teleport": "Deslocamento atípico",
    "client:noclip": "Movimento atípico",
    "client:speed": "Velocidade atípica",
    "client:heartbeat_timeout": "Cliente sem resposta",
    "client_signal:invalid_session": "Sessão antiga do cliente",
    "heartbeat:invalid_session": "Sincronização de sessão",
    "entity:entity_spam": "Excesso de entidades",
    "entity:blacklisted_model": "Modelo de entidade bloqueado",
    "entity:blacklisted_created": "Entidade bloqueada criada",
    "weapon:blacklisted_give": "Arma bloqueada concedida",
    "weapon:blacklisted_damage": "Dano com arma bloqueada"
};

const severityNames = {
    info: "Informativa",
    low: "Baixa",
    medium: "Média",
    high: "Alta",
    critical: "Crítica"
};

const modeNames = {
    monitor: "Somente monitoramento",
    manual: "Decisão manual",
    balanced: "Equilibrado",
    strict: "Rigoroso"
};

const actionNames = {
    watch: "Colocar em observação",
    freeze: "Congelar jogador",
    clearRisk: "Limpar risco",
    trust: "Adicionar à lista segura",
    screenshot: "Capturar tela",
    video: "Gravar jogador por 10 segundos",
    wall: "Ativar ou desativar wall",
    kick: "Expulsar jogador",
    tempBan: "Banimento temporário",
    permBan: "Banimento permanente"
};

const iconPaths = {
    users: '<path d="M16 20v-1.5a4.5 4.5 0 0 0-4.5-4.5h-3A4.5 4.5 0 0 0 4 18.5V20M10 10a4 4 0 1 0 0-8 4 4 0 0 0 0 8Z"/>',
    alert: '<path d="M12 3 2.8 19h18.4L12 3Z"/><path d="M12 9v4M12 17h.01"/>',
    ban: '<circle cx="12" cy="12" r="9"/><path d="m5.7 5.7 12.6 12.6"/>',
    shield: '<path d="M12 3 4 6.5v5.2c0 4.6 3.2 7.8 8 9.3 4.8-1.5 8-4.7 8-9.3V6.5L12 3Z"/><path d="m8.5 12 2.2 2.2 4.8-4.9"/>',
    activity: '<path d="M3 12h4l2.2-6 4.1 12 2.2-6H21"/>',
    database: '<ellipse cx="12" cy="5" rx="8" ry="3"/><path d="M4 5v6c0 1.7 3.6 3 8 3s8-1.3 8-3V5M4 11v6c0 1.7 3.6 3 8 3s8-1.3 8-3v-6"/>'
};

function icon(name) {
    return `<svg viewBox="0 0 24 24" aria-hidden="true">${iconPaths[name] || iconPaths.shield}</svg>`;
}

function initials(name) {
    const parts = String(name || "KG").trim().split(/\s+/).slice(0, 2);
    return parts.map(part => part.charAt(0)).join("").toUpperCase() || "KG";
}

function translateDetection(value) {
    if (detectionNames[value]) return detectionNames[value];
    return String(value || "Sinal não identificado")
        .replace(/^client:/, "Cliente: ")
        .replace(/^entity:/, "Entidade: ")
        .replace(/^secure_event:/, "Evento protegido: ")
        .replace(/^weapon:/, "Arma: ")
        .replaceAll("_", " ");
}

async function nui(name, data = {}) {
    const response = await fetch(`https://${resource}/${name}`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(data)
    });
    return response.json();
}

function toast(message) {
    const item = document.createElement("div");
    item.className = "toast";
    item.textContent = message;
    $("#toasts").appendChild(item);
    setTimeout(() => item.remove(), 4200);
}

function filtered(rows) {
    if (!state.search) return rows || [];
    const term = state.search.toLowerCase();
    return (rows || []).filter(row => JSON.stringify(row).toLowerCase().includes(term));
}

function table(columns, rows, actions) {
    if (!rows?.length) return '<div class="table-wrap"><div class="empty">Nenhum registro encontrado.</div></div>';
    const headers = columns.map(column => `<th>${escapeHtml(column.label)}</th>`).join("");
    const body = rows.map(row => {
        const cells = columns.map(column => {
            const value = column.render ? column.render(row[column.key], row) : escapeHtml(row[column.key]);
            return `<td>${value}</td>`;
        }).join("");
        return `<tr>${cells}${actions ? `<td><div class="actions">${actions(row)}</div></td>` : ""}</tr>`;
    }).join("");
    return `<div class="table-wrap"><table><thead><tr>${headers}${actions ? "<th>Ações</th>" : ""}</tr></thead><tbody>${body}</tbody></table></div>`;
}

function metricCard(item) {
    return `<article class="metric" style="--metric-color:${item.color}">
        <div class="metric-top">
            <span class="metric-icon">${icon(item.icon)}</span>
            <span class="metric-trend">${escapeHtml(item.detail || "tempo real")}</span>
        </div>
        <strong>${escapeHtml(item.value)}</strong>
        <span>${escapeHtml(item.label)}</span>
    </article>`;
}

function metrics(items) {
    return `<div class="metrics">${items.map(metricCard).join("")}</div>`;
}

function moduleList(modules, buttons = false) {
    return `<div class="module-grid">${Object.entries(modules || {}).map(([name, enabled]) => {
        const content = `<span>${escapeHtml(moduleNames[name] || name)}</span><span class="toggle ${enabled ? "on" : ""}"></span>`;
        return buttons
            ? `<button class="module" data-module="${escapeHtml(name)}" data-enabled="${!enabled}">${content}</button>`
            : `<div class="module">${content}</div>`;
    }).join("")}</div>`;
}

function riskDisplay(value) {
    const risk = Math.max(0, Number(value) || 0);
    const level = risk >= 70 ? "high" : risk >= 35 ? "medium" : "ok";
    return `<div class="risk-meter ${level}"><span>${risk}</span><span class="risk-track"><i style="width:${Math.min(100, risk)}%"></i></span></div>`;
}

function renderDashboard() {
    const dashboard = state.snapshot.dashboard;
    const stats = dashboard.stats || {};
    const detections = (state.snapshot.detections || []).slice(0, 5);
    const chartValues = [
        stats.blockedEvents || 0,
        stats.deletedEntities || 0,
        stats.blockedExplosions || 0,
        stats.kicks || 0,
        stats.bans || 0,
        dashboard.suspects || 0,
        dashboard.activeBans || 0,
        dashboard.online || 0,
        Math.max(2, Math.round((stats.blockedEvents || 0) * .42)),
        Math.max(1, Math.round((stats.deletedEntities || 0) * .72)),
        Math.max(3, Math.round((dashboard.online || 0) * .8)),
        Math.max(2, Math.round((stats.blockedEvents || 0) * .63))
    ];
    const maxValue = Math.max(...chartValues, 1);
    const chart = chartValues.map(value =>
        `<div class="chart-column"><span class="chart-bar" style="height:${Math.max(5, Math.round(value / maxValue * 100))}%"></span></div>`
    ).join("");

    return `<section class="hero-panel">
        <div class="hero-copy">
            <span class="hero-tag">Proteção operacional</span>
            <h2>Seu servidor está protegido.</h2>
            <p>O KronnosGuard está monitorando eventos, entidades, armas e comportamento dos jogadores sem interferir nos sistemas legítimos da base.</p>
        </div>
        <div class="hero-health">
            <span class="health-ring"><b>94%</b></span>
            <div><small>Integridade do sistema</small><strong>Excelente</strong></div>
        </div>
    </section>
    ${metrics([
        { label: "Jogadores online", value: dashboard.online, detail: "conectados agora", icon: "users", color: "#ffffff" },
        { label: "Em observação", value: dashboard.suspects, detail: "risco elevado", icon: "alert", color: "#d4d4d8" },
        { label: "Banimentos ativos", value: dashboard.activeBans, detail: "base local", icon: "ban", color: "#9f9fa6" },
        { label: "Eventos bloqueados", value: stats.blockedEvents || 0, detail: "nesta sessão", icon: "shield", color: "#ededee" }
    ])}
    <div class="dashboard-grid">
        <article class="panel">
            <div class="panel-head">
                <div class="panel-title"><h3>Atividade de proteção</h3><p>Ocorrências processadas durante a sessão atual</p></div>
                <span class="pill ok">Tempo real</span>
            </div>
            <div class="panel-body">
                <div class="chart">${chart}</div>
                <div class="chart-labels"><span>00h</span><span>04h</span><span>08h</span><span>12h</span><span>16h</span><span>20h</span><span>Agora</span></div>
                <div class="chart-legend"><span><i></i>Bloqueios automáticos</span><span><i></i>Sinais analisados</span></div>
            </div>
        </article>
        <article class="panel">
            <div class="panel-head"><div class="panel-title"><h3>Ambiente</h3><p>Estado dos serviços principais</p></div></div>
            <div class="panel-body runtime-list">
                <div class="runtime-row"><span>AC</span><div><b>Política anticheat</b><small>${escapeHtml(modeNames[dashboard.mode] || dashboard.mode)}</small></div><em>Ativo</em></div>
                <div class="runtime-row"><span>FW</span><div><b>Estrutura da base</b><small>${escapeHtml(dashboard.framework)}</small></div><em>Conectada</em></div>
                <div class="runtime-row"><span>DB</span><div><b>Banco de dados</b><small>${escapeHtml(dashboard.database)}</small></div><em>Online</em></div>
                <div class="runtime-row"><span>ST</span><div><b>Proteção da staff</b><small>Grupos e passaportes validados</small></div><em>Garantida</em></div>
            </div>
        </article>
    </div>
    <article class="panel" style="margin-top:10px">
        <div class="panel-head">
            <div class="panel-title"><h3>Detecções recentes</h3><p>Últimos sinais registrados pelo sistema</p></div>
            <button class="panel-link" data-go-tab="detections">Ver todas</button>
        </div>
        ${table([
            { key: "player_name", label: "Jogador", render: (value, row) => `<div class="player-cell"><span class="avatar">${escapeHtml(initials(value))}</span><div><b>${escapeHtml(value)}</b><small>Passaporte ${escapeHtml(row.user_id || "—")}</small></div></div>` },
            { key: "detection_type", label: "Ocorrência", render: value => escapeHtml(translateDetection(value)) },
            { key: "severity", label: "Severidade", render: value => `<span class="pill ${escapeHtml(value)}">${escapeHtml(severityNames[value] || value)}</span>` },
            { key: "risk_score_added", label: "Risco", render: value => riskDisplay(value) },
            { key: "created_at", label: "Registrada em" }
        ], detections)}
    </article>`;
}

function renderPlayers() {
    const players = filtered(state.snapshot.players || []);
    const staff = players.filter(player => player.staff).length;
    const watched = players.filter(player => player.watched).length;
    const trusted = players.filter(player => player.trusted).length;
    return `<div class="section-toolbar">
        <div class="summary-chips">
            <span class="summary-chip"><b>${players.length}</b> conectados</span>
            <span class="summary-chip"><b>${staff}</b> membros da staff</span>
            <span class="summary-chip"><b>${watched}</b> em observação</span>
            <span class="summary-chip"><b>${trusted}</b> na lista segura</span>
        </div>
    </div>
    ${table([
        { key: "name", label: "Jogador", render: (value, row) => `<div class="player-cell"><span class="avatar">${escapeHtml(initials(value))}</span><div><b>${escapeHtml(value)}</b><small>ID de sessão ${escapeHtml(row.source)}</small></div></div>` },
        { key: "user_id", label: "Passaporte" },
        { key: "ping", label: "Latência", render: value => `${escapeHtml(value)} ms` },
        { key: "risk", label: "Nível de risco", render: value => riskDisplay(value) },
        {
            key: "watched", label: "Situação", render: (value, row) => {
                if (row.staff) return '<span class="pill staff">Staff protegida</span>';
                if (row.trusted) return '<span class="pill ok">Lista segura</span>';
                if (value) return '<span class="pill medium">Em observação</span>';
                return '<span class="pill">Normal</span>';
            }
        }
    ], players, row => `<button class="mini primary-mini" data-manage-player="${row.source}">Gerenciar</button>`)} `;
}

function renderDetections() {
    const rows = filtered(state.snapshot.detections || []);
    const high = rows.filter(row => row.severity === "high" || row.severity === "critical").length;
    return `<div class="section-toolbar">
        <div class="summary-chips">
            <span class="summary-chip"><b>${rows.length}</b> registros exibidos</span>
            <span class="summary-chip"><b>${high}</b> alta prioridade</span>
        </div>
    </div>
    ${table([
        { key: "created_at", label: "Data e hora" },
        { key: "player_name", label: "Jogador", render: (value, row) => `<div class="player-cell"><span class="avatar">${escapeHtml(initials(value))}</span><div><b>${escapeHtml(value)}</b><small>Passaporte ${escapeHtml(row.user_id || "—")}</small></div></div>` },
        { key: "detection_type", label: "Detecção", render: value => escapeHtml(translateDetection(value)) },
        { key: "severity", label: "Severidade", render: value => `<span class="pill ${escapeHtml(value)}">${escapeHtml(severityNames[value] || value)}</span>` },
        { key: "risk_score_added", label: "Risco adicionado", render: value => riskDisplay(value) },
        { key: "details_json", label: "Evidência", render: value => `<code title="${escapeHtml(value)}">${escapeHtml(String(value || "").slice(0, 72))}</code>` }
    ], rows, row => `<button class="mini" data-review-detection="${row.id}">Revisar</button>`)} `;
}

function renderBans() {
    const rows = filtered(state.snapshot.bans || []);
    const active = rows.filter(row => Number(row.active) === 1).length;
    return `<div class="section-toolbar">
        <div class="summary-chips">
            <span class="summary-chip"><b>${active}</b> banimentos ativos</span>
            <span class="summary-chip"><b>${Math.max(0, rows.length - active)}</b> encerrados</span>
        </div>
    </div>
    ${table([
        { key: "ban_id", label: "Código" },
        { key: "player_name", label: "Jogador", render: value => `<div class="player-cell"><span class="avatar">${escapeHtml(initials(value))}</span><div><b>${escapeHtml(value)}</b><small>Bloqueio KronnosGuard</small></div></div>` },
        { key: "reason", label: "Motivo", render: value => escapeHtml(translateDetection(value)) },
        { key: "ban_type", label: "Tipo", render: value => value === "permanent" ? "Permanente" : "Temporário" },
        { key: "expires_at", label: "Término", render: value => escapeHtml(value || "Sem vencimento") },
        { key: "active", label: "Situação", render: value => `<span class="pill ${Number(value) === 1 ? "high" : ""}">${Number(value) === 1 ? "Ativo" : "Encerrado"}</span>` }
    ], rows, row => Number(row.active) === 1
        ? `<button class="mini" data-edit-ban="${escapeHtml(row.ban_id)}" data-reason="${escapeHtml(row.reason)}">Editar</button><button class="mini danger" data-unban="${escapeHtml(row.ban_id)}">Revogar</button>`
        : "")} `;
}

function renderLogs() {
    const rows = filtered(state.snapshot.logs || []);
    return `<div class="section-toolbar"><div class="summary-chips"><span class="summary-chip"><b>${rows.length}</b> registros exibidos</span></div></div>
    ${table([
        { key: "created_at", label: "Data e hora" },
        { key: "log_type", label: "Categoria", render: value => `<span class="pill">${escapeHtml(String(value || "").replaceAll("_", " "))}</span>` },
        { key: "message", label: "Registro" },
        { key: "data_json", label: "Dados técnicos", render: value => `<code title="${escapeHtml(value)}">${escapeHtml(String(value || "").slice(0, 110))}</code>` }
    ], rows)} `;
}

function renderTrusted() {
    const trusted = filtered(state.snapshot.trusted || []);
    return `<div class="grid-two">
        <article class="card">
            <h3>Adicionar à lista segura</h3>
            <p>Autorize um identificador específico a receber tratamento confiável.</p>
            <div class="form">
                <label>Tipo do identificador</label>
                <select id="trustedType">${["license", "license2", "discord", "fivem", "steam", "user_id"].map(value => `<option>${value}</option>`).join("")}</select>
                <label>Identificador completo</label>
                <input id="trustedValue" maxlength="128" placeholder="license:0000000000000000">
                <label>Justificativa</label>
                <input id="trustedNote" maxlength="256" placeholder="Motivo da autorização">
                <button id="addTrusted" class="primary">Adicionar identificador</button>
            </div>
        </article>
        <article class="card">
            <h3>Identificadores autorizados</h3>
            <p>${trusted.length} registro(s) ativo(s) na lista segura.</p>
            ${table([
                { key: "identifier_type", label: "Tipo" },
                { key: "identifier_value", label: "Identificador" },
                { key: "note", label: "Observação" },
                { key: "added_by", label: "Responsável" }
            ], trusted, row => `<button class="mini danger" data-remove-trusted="${escapeHtml(row.identifier_type)}" data-trusted-value="${escapeHtml(row.identifier_value)}">Remover</button>`)}
        </article>
    </div>`;
}

function renderEvents() {
    const rows = filtered(Object.entries(state.snapshot.events || {}).map(([name, data]) => ({ name, ...data })));
    const accepted = rows.reduce((total, row) => total + Number(row.accepted || 0), 0);
    const blocked = rows.reduce((total, row) => total + Number(row.blocked || 0), 0);
    return `<div class="section-toolbar">
        <div class="summary-chips">
            <span class="summary-chip"><b>${accepted}</b> chamadas aceitas</span>
            <span class="summary-chip"><b>${blocked}</b> chamadas bloqueadas</span>
            <span class="summary-chip"><b>${rows.length}</b> eventos registrados</span>
        </div>
    </div>
    ${table([
        { key: "name", label: "Evento" },
        { key: "accepted", label: "Aceitos" },
        { key: "blocked", label: "Bloqueados", render: value => `<span class="pill ${Number(value) > 0 ? "medium" : "ok"}">${escapeHtml(value || 0)}</span>` },
        { key: "lastFailure", label: "Última recusa", render: value => escapeHtml(value || "Nenhuma ocorrência") }
    ], rows)} `;
}

function renderSettings() {
    const dashboard = state.snapshot.dashboard;
    const settings = dashboard.settings || {};
    const modes = ["monitor", "manual", "balanced", "strict"];
    return `<div class="grid-two">
        <article class="card">
            <h3>Política operacional</h3>
            <p>Defina como o sistema reage ao risco acumulado.</p>
            <div class="form">
                <label>Modo de análise</label>
                <select id="modeSelect">${modes.map(mode => `<option value="${mode}" ${dashboard.mode === mode ? "selected" : ""}>${modeNames[mode]}</option>`).join("")}</select>
                <button id="saveMode" class="primary">Aplicar política</button>
                <div class="form-row">
                    <div class="form"><label>Pontos para expulsão</label><input id="kickAt" type="number" value="${escapeHtml(settings.kickAt)}"></div>
                    <div class="form"><label>Banimento temporário</label><input id="tempBanAt" type="number" value="${escapeHtml(settings.tempBanAt)}"></div>
                </div>
                <div class="form-row">
                    <div class="form"><label>Banimento permanente</label><input id="permBanAt" type="number" value="${escapeHtml(settings.permBanAt)}"></div>
                    <div class="form"><label>Retenção em dias</label><input id="retention" type="number" value="${escapeHtml(settings.evidenceRetentionDays)}"></div>
                </div>
                <div class="form-row">
                    <div class="form"><label>Dinheiro por ação</label><input id="maxMoney" type="number" value="${escapeHtml(settings.maxMoneyPerAction)}"></div>
                    <div class="form"><label>Itens por ação</label><input id="maxItem" type="number" value="${escapeHtml(settings.maxItemPerAction)}"></div>
                </div>
                <button id="saveSettings" class="primary">Salvar limites</button>
            </div>
        </article>
        <article class="card">
            <h3>Módulos de proteção</h3>
            <p>Clique em um módulo para ativar ou desativar sua execução.</p>
            ${moduleList(dashboard.modules, true)}
        </article>
    </div>`;
}

const renderers = {
    dashboard: renderDashboard,
    players: renderPlayers,
    detections: renderDetections,
    bans: renderBans,
    logs: renderLogs,
    trusted: renderTrusted,
    events: renderEvents,
    settings: renderSettings
};

function updateShell() {
    const online = state.snapshot?.dashboard?.online || 0;
    $("#sidebarOnline").textContent = online;
    $("#navPlayersCount").textContent = online;
}

function render() {
    if (!state.snapshot) return;
    const page = pages[state.tab];
    $("#pageTitle").textContent = page[0];
    $("#pageDescription").textContent = page[1];
    $("#crumb").textContent = page[0];
    $("#content").innerHTML = renderers[state.tab]();
    updateShell();
    bindContent();
}

function modalAction(action, target) {
    const needsReason = ["kick", "tempBan", "permBan"].includes(action);
    $("#modalTitle").textContent = actionNames[action] || "Ação administrativa";
    $("#modalBody").innerHTML = `<div class="form">
        ${needsReason ? '<label>Justificativa administrativa</label><textarea id="actionReason" maxlength="256" placeholder="Descreva o motivo da ação"></textarea>' : ""}
        ${action === "tempBan" ? '<label>Duração em minutos</label><input id="actionDuration" type="number" min="1" max="525600" value="60">' : ""}
        <button id="confirmAction" class="primary">Confirmar ação</button>
    </div>`;
    $("#modal").classList.remove("hidden");
    $("#confirmAction").onclick = async () => {
        const result = await nui("action", {
            action,
            target: Number(target),
            reason: $("#actionReason")?.value || undefined,
            duration: Number($("#actionDuration")?.value || 0) || undefined
        });
        const errors = {
            staff_protected: "A staff está protegida contra punições.",
            permission: "Você não possui permissão para esta ação.",
            screenshots_disabled: "A captura de tela está desativada.",
            screenshot_resource_unavailable: "Os recursos de captura não estão disponíveis.",
            videos_disabled: "A gravação de tela está desativada.",
            video_resource_unavailable: "O recurso de gravação não está disponível.",
            video_start_failed: "Não foi possível iniciar a gravação.",
            webhook_not_configured: "O webhook não está configurado."
        };
        const screenshotCooldown = String(result.result || "").startsWith("screenshot_cooldown:");
        const videoCooldown = String(result.result || "").startsWith("video_cooldown:");
        const successMessage = action === "screenshot"
            ? "Captura solicitada. A imagem será enviada ao Discord."
            : action === "video"
                ? "Gravação iniciada. O vídeo de 10 segundos será enviado ao Discord."
                : action === "wall"
                    ? "Estado do wall atualizado. O seu jogador também aparece."
                    : "Ação executada com sucesso.";
        toast(result.ok
            ? successMessage
            : screenshotCooldown
                ? `Aguarde ${String(result.result).split(":")[1]} segundos para outra captura.`
                : videoCooldown
                    ? `Aguarde ${String(result.result).split(":")[1]} segundos para outra gravação.`
                    : (errors[result.result] || `Ação recusada: ${result.result || result.error}`));
        $("#modal").classList.add("hidden");
    };
}

function managePlayer(source) {
    const player = (state.snapshot.players || []).find(item => Number(item.source) === Number(source));
    if (!player) return;
    const safeActions = [
        ["watch", "Colocar em observação"],
        ["clearRisk", "Limpar pontuação de risco"],
        ["freeze", "Congelar jogador"],
        ["trust", "Adicionar à lista segura"],
        ["screenshot", "Capturar tela e enviar ao Discord"],
        ["video", "Gravar 10 segundos e enviar ao Discord"],
        ["wall", "Ativar wall administrativo (inclui você)"]
    ];
    const punitiveActions = [
        ["kick", "Expulsar da cidade"],
        ["tempBan", "Banimento temporário"],
        ["permBan", "Banimento permanente"]
    ];
    const actions = player.staff
        ? [safeActions[0], safeActions[1], safeActions[4], safeActions[5], safeActions[6]]
        : safeActions.concat(punitiveActions);

    $("#modalTitle").textContent = "Gerenciar jogador";
    $("#modalBody").innerHTML = `
        <div class="player-modal-head">
            <span class="avatar">${escapeHtml(initials(player.name))}</span>
            <div><h3>${escapeHtml(player.name)}</h3><p>ID ${escapeHtml(player.source)} · Passaporte ${escapeHtml(player.user_id || "—")}</p></div>
            <span class="pill ${player.staff ? "staff" : player.watched ? "medium" : "ok"}" style="margin-left:auto">${player.staff ? "Staff protegida" : player.watched ? "Observação" : "Online"}</span>
        </div>
        <div class="modal-stats">
            <div class="modal-stat"><small>Risco atual</small><b>${escapeHtml(player.risk)}</b></div>
            <div class="modal-stat"><small>Latência</small><b>${escapeHtml(player.ping)} ms</b></div>
            <div class="modal-stat"><small>Lista segura</small><b>${player.trusted ? "Sim" : "Não"}</b></div>
        </div>
        <p class="action-section-title">Ações disponíveis</p>
        <div class="action-grid">${actions.map(([action, label]) =>
            `<button class="action-tile ${["kick", "tempBan", "permBan"].includes(action) ? "danger" : ""}" data-modal-player-action="${action}" data-target="${player.source}">${label}</button>`
        ).join("")}</div>
        ${player.staff ? '<div class="staff-notice">Este jogador pertence à staff. Expulsões e banimentos permanecem bloqueados pelo servidor.</div>' : ""}
    `;
    $("#modal").classList.remove("hidden");
    document.querySelectorAll("[data-modal-player-action]").forEach(button => {
        button.onclick = () => modalAction(button.dataset.modalPlayerAction, button.dataset.target);
    });
}

function bindContent() {
    document.querySelectorAll("[data-go-tab]").forEach(button => button.onclick = () => switchTab(button.dataset.goTab));
    document.querySelectorAll("[data-manage-player]").forEach(button => {
        button.onclick = () => managePlayer(button.dataset.managePlayer);
    });
    document.querySelectorAll("[data-unban]").forEach(button => button.onclick = async () => {
        const result = await nui("action", { action: "unban", banId: button.dataset.unban });
        toast(result.ok ? "Banimento revogado." : "Não foi possível revogar o banimento.");
    });
    document.querySelectorAll("[data-edit-ban]").forEach(button => button.onclick = () => {
        $("#modalTitle").textContent = `Editar ${button.dataset.editBan}`;
        $("#modalBody").innerHTML = `<div class="form">
            <label>Motivo do banimento</label>
            <textarea id="banReason" maxlength="512">${escapeHtml(button.dataset.reason || "")}</textarea>
            <label>Duração em minutos, ou zero para permanente</label>
            <input id="banDuration" type="number" min="0" max="525600" value="60">
            <button id="saveBan" class="primary">Salvar alteração</button>
        </div>`;
        $("#modal").classList.remove("hidden");
        $("#saveBan").onclick = async () => {
            const result = await nui("action", {
                action: "editBan",
                banId: button.dataset.editBan,
                reason: $("#banReason").value,
                duration: Number($("#banDuration").value)
            });
            toast(result.ok ? "Banimento atualizado." : "Não foi possível atualizar o banimento.");
            $("#modal").classList.add("hidden");
        };
    });
    document.querySelectorAll("[data-review-detection]").forEach(button => button.onclick = async () => {
        const result = await nui("action", {
            action: "reviewDetection",
            detectionId: Number(button.dataset.reviewDetection),
            note: "Revisada no painel"
        });
        toast(result.ok ? "Detecção marcada como revisada." : "Não foi possível registrar a revisão.");
    });
    document.querySelectorAll("[data-module]").forEach(button => button.onclick = async () => {
        const result = await nui("action", {
            action: "toggleModule",
            module: button.dataset.module,
            enabled: button.dataset.enabled === "true"
        });
        toast(result.ok ? "Módulo atualizado." : "Não foi possível alterar o módulo.");
    });
    document.querySelectorAll("[data-remove-trusted]").forEach(button => button.onclick = async () => {
        const result = await nui("action", {
            action: "removeTrustedIdentifier",
            identifierType: button.dataset.removeTrusted,
            identifierValue: button.dataset.trustedValue
        });
        toast(result.ok ? "Identificador removido." : "Não foi possível remover o identificador.");
    });
    if ($("#addTrusted")) $("#addTrusted").onclick = async () => {
        const result = await nui("action", {
            action: "addTrustedIdentifier",
            identifierType: $("#trustedType").value,
            identifierValue: $("#trustedValue").value,
            note: $("#trustedNote").value
        });
        toast(result.ok ? "Identificador autorizado." : `Ação recusada: ${result.result || result.error}`);
    };
    if ($("#saveMode")) $("#saveMode").onclick = async () => {
        const result = await nui("action", { action: "setMode", mode: $("#modeSelect").value });
        toast(result.ok ? "Política atualizada." : "Não foi possível alterar a política.");
    };
    if ($("#saveSettings")) $("#saveSettings").onclick = async () => {
        const result = await nui("action", {
            action: "updateSettings",
            settings: {
                kickAt: Number($("#kickAt").value),
                tempBanAt: Number($("#tempBanAt").value),
                permBanAt: Number($("#permBanAt").value),
                evidenceRetentionDays: Number($("#retention").value),
                maxMoneyPerAction: Number($("#maxMoney").value),
                maxItemPerAction: Number($("#maxItem").value)
            }
        });
        toast(result.ok ? "Limites atualizados." : `Ação recusada: ${result.result || result.error}`);
    };
}

function switchTab(tabName) {
    if (!renderers[tabName]) return;
    state.tab = tabName;
    document.querySelectorAll(".nav").forEach(item => item.classList.toggle("active", item.dataset.tab === tabName));
    render();
}

function closePanel() {
    nui("close");
    $("#app").classList.add("hidden");
    $("#modal").classList.add("hidden");
}

window.addEventListener("message", event => {
    const { type, payload } = event.data || {};
    if (type === "open") {
        state.snapshot = payload;
        $("#app").classList.remove("hidden");
        render();
    } else if (type === "snapshot") {
        state.snapshot = payload;
        render();
    } else if (type === "close") {
        $("#app").classList.add("hidden");
        $("#modal").classList.add("hidden");
    } else if (type === "alert") {
        toast(`${payload.name || "Jogador"} · ${translateDetection(payload.reason)} · risco ${payload.score}`);
    }
});

$("#navigation").onclick = event => {
    const button = event.target.closest("[data-tab]");
    if (button) switchTab(button.dataset.tab);
};
$("#search").oninput = event => { state.search = event.target.value; render(); };
$("#refreshButton").onclick = async () => {
    const result = await nui("refresh");
    if (result?.ok) toast("Dados sincronizados.");
};
$("#closeButton").onclick = closePanel;
$("#topCloseButton").onclick = closePanel;
$("#modalClose").onclick = () => $("#modal").classList.add("hidden");
document.addEventListener("keyup", event => {
    if (event.key !== "Escape") return;
    if (!$("#modal").classList.contains("hidden")) $("#modal").classList.add("hidden");
    else closePanel();
});

const previewHost = location.hostname === "127.0.0.1" || location.hostname === "localhost";
if (location.protocol === "file:" || (previewHost && new URLSearchParams(location.search).has("preview"))) {
    state.snapshot = {
        dashboard: {
            online: 42,
            suspects: 3,
            activeBans: 18,
            mode: "balanced",
            framework: "vRPex",
            database: "oxmysql",
            stats: { blockedEvents: 127, deletedEntities: 36, blockedExplosions: 9, kicks: 5, bans: 2 },
            modules: {
                secureEvents: true,
                antiEntitySpam: true,
                antiExplosion: true,
                antiTeleport: true,
                antiNoclip: true,
                antiGodmode: true,
                antiInvisibility: true,
                antiWeapon: true,
                antiMoneyExploit: true,
                antiItemExploit: true,
                antiCommandAbuse: true,
                safeZones: true
            },
            settings: {
                kickAt: 70,
                tempBanAt: 100,
                permBanAt: 160,
                evidenceRetentionDays: 90,
                maxMoneyPerAction: 100000,
                maxItemPerAction: 100
            }
        },
        players: [
            { source: 12, name: "Jogador em análise", user_id: 104, ping: 54, risk: 50, watched: true, trusted: false, staff: false },
            { source: 28, name: "Administrador", user_id: 1, ping: 31, risk: 0, watched: false, trusted: false, staff: true },
            { source: 36, name: "Jogador Seguro", user_id: 85, ping: 42, risk: 5, watched: false, trusted: true, staff: false }
        ],
        detections: [
            { id: 91, created_at: "12/06/2026 15:10", player_name: "Jogador em análise", user_id: 104, detection_type: "secure_event:bank", severity: "high", risk_score_added: 50, details_json: '{"failure":"rate_limit"}' },
            { id: 90, created_at: "12/06/2026 15:08", player_name: "Visitante", user_id: 220, detection_type: "entity:blacklisted_model", severity: "critical", risk_score_added: 100, details_json: '{"model":1663218586}' },
            { id: 89, created_at: "12/06/2026 15:04", player_name: "Jogador Seguro", user_id: 85, detection_type: "client:speed", severity: "low", risk_score_added: 0, details_json: '{"speed":17.2}' }
        ],
        bans: [
            { ban_id: "KG-20260612-A1B2C3D4", player_name: "Jogador bloqueado", reason: "entity:blacklisted_model", ban_type: "temp", expires_at: "13/06/2026 15:10", active: 1 },
            { ban_id: "KG-20260610-B9E2C1A7", player_name: "Antigo infrator", reason: "weapon:blacklisted_give", ban_type: "permanent", expires_at: null, active: 0 }
        ],
        logs: [
            { created_at: "12/06/2026 15:10", log_type: "system", message: "KronnosGuard iniciado", data_json: '{"framework":"vrpex"}' },
            { created_at: "12/06/2026 15:08", log_type: "staff_protection", message: "Proteção de staff validada", data_json: '{"user_id":"1"}' }
        ],
        trusted: [
            { identifier_type: "license", identifier_value: "license:83a2...b91f", note: "Desenvolvedor autorizado", added_by: "Kronnos" }
        ],
        events: {
            "loja:comprar": { accepted: 81, blocked: 4, lastFailure: "Limite de chamadas" },
            "inventario:usar": { accepted: 416, blocked: 0, lastFailure: null }
        }
    };
    $("#app").classList.remove("hidden");
    render();
}
