/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso tabletpolicia: script.js.

==========================================================
*/
(function () {
    "use strict";

    const resourceName = typeof GetParentResourceName === "function" ? GetParentResourceName() : "tabletpolicia";
    const isPreview = location.search.includes("preview=1");
    const state = {
        currentStep: 1,
        selectedUserId: null,
        selectedCrimes: [],
        crimes: [],
        registros: [],
        oficiais: [],
        saving: false,
        open: false
    };

    const pageMeta = {
        dashboard: ["CENTRAL OPERACIONAL", "Visão geral"],
        dados: ["BANCO DE DADOS", "Consulta civil"],
        boletim: ["REGISTRO OPERACIONAL", "Novo boletim"],
        registros: ["ARQUIVO OPERACIONAL", "Ocorrências"],
        oficiais: ["RECURSOS HUMANOS", "Efetivo"]
    };

    const $ = (selector, root = document) => root.querySelector(selector);
    const $$ = (selector, root = document) => Array.from(root.querySelectorAll(selector));

    function post(endpoint, payload = {}) {
        if (isPreview) {
            if (endpoint === "searchPerson") {
                renderSearchResult({
                    found: true,
                    user_id: payload.id,
                    nome: "Carlos",
                    sobrenome: "Andrade",
                    idade: 31,
                    rg: "KR-48291",
                    telefone: "555-0192",
                    multas: 2500,
                    veiculos: [
                        { vehicle: "sultanrs", plate: "KRN2026" },
                        { vehicle: "bati", plate: "SPD1042" }
                    ]
                });
            }
            if (endpoint === "getRegistros") renderRecords(state.registros);
            if (endpoint === "getOficiais") renderOfficers(state.oficiais);
            if (endpoint === "getPersonHistory") renderHistory(state.registros);
            if (endpoint === "saveBoletim") setTimeout(() => {
                resetReport();
                showToast("Boletim registrado com sucesso.");
                navigate("dashboard");
            }, 250);
            return Promise.resolve();
        }
        return fetch(`https://${resourceName}/${endpoint}`, {
            method: "POST",
            headers: { "Content-Type": "application/json; charset=UTF-8" },
            body: JSON.stringify(payload)
        }).catch(() => null);
    }

    function text(selector, value) {
        const element = $(selector);
        if (element) element.textContent = value == null || value === "" ? "--" : String(value);
    }

    function escapeHtml(value) {
        return String(value == null ? "" : value)
            .replace(/&/g, "&amp;")
            .replace(/</g, "&lt;")
            .replace(/>/g, "&gt;")
            .replace(/"/g, "&quot;")
            .replace(/'/g, "&#039;");
    }

    function initials(name) {
        const parts = String(name || "Kronnos Core").trim().split(/\s+/).filter(Boolean);
        return parts.slice(0, 2).map(part => part.charAt(0).toUpperCase()).join("") || "KC";
    }

    function formatMoney(value) {
        return new Intl.NumberFormat("pt-BR", { style: "currency", currency: "BRL", maximumFractionDigits: 0 })
            .format(Number(value) || 0);
    }

    function formatDate(value, withTime = false) {
        const date = value ? new Date(value) : new Date();
        if (Number.isNaN(date.getTime())) return "--";
        return new Intl.DateTimeFormat("pt-BR", withTime
            ? { dateStyle: "short", timeStyle: "short" }
            : { dateStyle: "short" }
        ).format(date);
    }

    function parseCrimes(value) {
        if (Array.isArray(value)) return value;
        try {
            const parsed = JSON.parse(value || "[]");
            return Array.isArray(parsed) ? parsed : [];
        } catch (_) {
            return [];
        }
    }

    function showToast(message, type = "success") {
        const toast = $("#notification-toast");
        toast.textContent = message;
        toast.style.background = type === "error" ? "#32171b" : type === "warning" ? "#302711" : "#14271f";
        toast.style.borderColor = type === "error" ? "#71313a" : type === "warning" ? "#66521e" : "#275943";
        toast.style.display = "block";
        clearTimeout(showToast.timer);
        showToast.timer = setTimeout(() => { toast.style.display = "none"; }, 3000);
    }

    function updateClock() {
        const now = new Date();
        text("#system-clock", now.toLocaleTimeString("pt-BR", { hour: "2-digit", minute: "2-digit" }));
        text("#dash-date", new Intl.DateTimeFormat("pt-BR", {
            weekday: "long", day: "numeric", month: "long", year: "numeric"
        }).format(now));
        text("#shift-date", formatDate(now));
        text("#shift-time", now.toLocaleTimeString("pt-BR", { hour: "2-digit", minute: "2-digit" }));
    }

    function openTablet(data) {
        state.open = true;
        state.selectedUserId = null;
        $(".tablet-container").style.display = "block";
        $("#search-result").style.display = "none";
        $("#search-empty").style.display = "flex";
        $("#search-id").value = "";
        setupDashboard(data.dashboard || {});
        setupCrimes(data.crimesList || []);
        navigate("dashboard");
        closeAllModals();
    }

    function closeTablet() {
        state.open = false;
        $(".tablet-container").style.display = "none";
        closeAllModals();
        post("close");
    }

    function navigate(page) {
        if (!pageMeta[page]) return;
        $$(".nav-item").forEach(item => item.classList.toggle("active", item.dataset.page === page));
        $$(".page").forEach(section => section.classList.toggle("active", section.id === page));
        text("#page-eyebrow", pageMeta[page][0]);
        text("#page-title", pageMeta[page][1]);

        if (page === "registros") post("getRegistros");
        if (page === "oficiais") post("getOficiais");
        if (page === "boletim") updateWizard(1);
    }

    function setupDashboard(data) {
        const officerName = data.userNome || "Oficial";
        text("#stat-oficiais", Number(data.oficiaisOnline) || 0);
        text("#stat-boletins", Number(data.totalBoletins) || 0);
        text("#user-name-side", officerName);
        text("#user-initials", initials(officerName));
        text("#shift-operator", officerName);
        renderActivity(data.feed || []);
    }

    function activityType(item) {
        const crimes = parseCrimes(item.crimes);
        const first = crimes[0] || "";
        if (/multa/i.test(first)) return { name: "Multa", symbol: "$" };
        if (/pris[aã]o|pena/i.test(first)) return { name: "Prisão", symbol: "!" };
        return { name: "Boletim", symbol: "B" };
    }

    function renderActivity(list) {
        const container = $("#dashboard-feed");
        if (!list.length) {
            container.innerHTML = '<div class="empty-row">Nenhuma atividade recente.</div>';
            return;
        }
        container.innerHTML = list.map(item => {
            const type = activityType(item);
            return `<div class="activity-item">
                <div class="activity-type">${type.symbol}</div>
                <div class="activity-copy">
                    <strong>${escapeHtml(type.name)} registrado</strong>
                    <small>${escapeHtml(item.acusado_nome || "Cidadão não identificado")}</small>
                </div>
                <span class="activity-id">#${escapeHtml(item.id)}</span>
            </div>`;
        }).join("");
    }

    function renderSearchResult(data) {
        if (!data || !data.found) {
            state.selectedUserId = null;
            $("#search-result").style.display = "none";
            $("#search-empty").style.display = "flex";
            showToast("Cidadão não encontrado.", "error");
            return;
        }

        state.selectedUserId = data.user_id;
        const fullName = `${data.nome || ""} ${data.sobrenome || ""}`.trim() || "Sem nome";
        const fines = Number(data.multas) || 0;
        const vehicles = Array.isArray(data.veiculos) ? data.veiculos : [];

        $("#search-empty").style.display = "none";
        $("#search-result").style.display = "grid";
        text("#res-nome", fullName);
        text("#res-initials", initials(fullName));
        text("#res-id", data.user_id);
        text("#res-rg", data.rg);
        text("#res-idade", data.idade);
        text("#res-telefone", data.telefone);
        text("#res-multas", formatMoney(fines));
        text("#vehicle-count", `${vehicles.length} ${vehicles.length === 1 ? "veículo" : "veículos"}`);

        const badge = $("#res-status-badge");
        badge.textContent = fines > 0 ? "COM PENDÊNCIAS" : "REGULAR";
        badge.className = `status-badge ${fines > 0 ? "wanted" : "clean"}`;

        $("#res-veiculos-list").innerHTML = vehicles.length
            ? vehicles.map(vehicle => `<div class="vehicle-row">
                <span class="vehicle-icon">◆</span>
                <strong>${escapeHtml(vehicle.vehicle || "Modelo desconhecido")}</strong>
                <span>${escapeHtml(vehicle.plate || "SEM PLACA")}</span>
            </div>`).join("")
            : '<div class="empty-row">Nenhum veículo registrado.</div>';
    }

    function setupCrimes(crimes) {
        state.crimes = Array.isArray(crimes) ? crimes : [];
        state.selectedCrimes = [];
        renderCrimeOptions();
        updateReportSummary();
    }

    function renderCrimeOptions(filter = "") {
        const normalized = filter.trim().toLocaleLowerCase("pt-BR");
        const visible = state.crimes.filter(crime => crime.toLocaleLowerCase("pt-BR").includes(normalized));
        $("#crimes-grid-container").innerHTML = visible.length
            ? visible.map(crime => `<div class="crime-item ${state.selectedCrimes.includes(crime) ? "selected" : ""}" data-crime="${escapeHtml(crime)}">${escapeHtml(crime)}</div>`).join("")
            : '<div class="empty-row">Nenhuma infração encontrada.</div>';
    }

    function toggleCrime(crime) {
        if (state.selectedCrimes.includes(crime)) {
            state.selectedCrimes = state.selectedCrimes.filter(item => item !== crime);
        } else {
            state.selectedCrimes.push(crime);
        }
        renderCrimeOptions($("#crime-filter").value);
        updateReportSummary();
    }

    function updateWizard(step) {
        state.currentStep = step;
        $$(".step").forEach(item => item.classList.toggle("active", item.id === `step-${step}`));
        $$(".prog-step").forEach(item => item.classList.toggle("active", Number(item.dataset.step) <= step));
        text("#current-step-label", step);
        updateReportSummary();
    }

    function goNext(step) {
        if (step === 2 && !$("#bol-acusado-id").value) {
            showToast("Informe o passaporte do envolvido.", "error");
            return;
        }
        if (step === 3 && !state.selectedCrimes.length) {
            showToast("Selecione ao menos uma infração.", "error");
            return;
        }
        updateWizard(step);
    }

    function updateReportSummary() {
        const passport = $("#bol-acusado-id").value.trim();
        text("#summary-passport", passport || "Não informado");
        text("#summary-crime-count", `${state.selectedCrimes.length} selecionada${state.selectedCrimes.length === 1 ? "" : "s"}`);
        $("#selected-crimes-summary").innerHTML = state.selectedCrimes.length
            ? state.selectedCrimes.map(crime => `<span class="selected-tag">• ${escapeHtml(crime)}</span>`).join("")
            : "<span>Nenhuma infração selecionada.</span>";
    }

    function saveReport() {
        const passport = $("#bol-acusado-id").value.trim();
        const description = $("#bol-descricao").value.trim();
        if (state.saving) return;
        if (!passport || !state.selectedCrimes.length || !description) {
            showToast("Informe passaporte, infrações e relato.", "error");
            return;
        }
        state.saving = true;
        $("#btn-save-boletim").textContent = "Protocolando...";
        post("saveBoletim", {
            acusado_id: passport,
            crimes: state.selectedCrimes,
            descricao: description,
            atenuantes: $("#bol-atenuantes").value.trim()
        });
    }

    function resetReport() {
        state.saving = false;
        state.selectedCrimes = [];
        $("#btn-save-boletim").textContent = "Protocolar boletim";
        $("#bol-acusado-id").value = "";
        $("#bol-atenuantes").value = "";
        $("#bol-descricao").value = "";
        $("#crime-filter").value = "";
        text("#report-char-count", 0);
        renderCrimeOptions();
        updateWizard(1);
    }

    function renderRecords(list) {
        state.registros = Array.isArray(list) ? list : [];
        filterRecords();
    }

    function filterRecords() {
        const query = $("#records-filter").value.trim().toLocaleLowerCase("pt-BR");
        const filtered = state.registros.filter(record => {
            return [record.id, record.autor_nome, record.acusado_nome]
                .some(value => String(value || "").toLocaleLowerCase("pt-BR").includes(query));
        });
        text("#records-count", `${filtered.length} registro${filtered.length === 1 ? "" : "s"}`);
        $("#registros-list").innerHTML = filtered.length
            ? filtered.map(record => `<div class="table-row record-row">
                <span class="protocol-id">#${escapeHtml(record.id)}</span>
                <span>${escapeHtml(record.autor_nome || "--")}</span>
                <span>${escapeHtml(record.acusado_nome || "--")}</span>
                <span class="cell-muted">${formatDate(record.data_criacao)}</span>
                <button class="secondary details-button" data-record-id="${escapeHtml(record.id)}">Abrir</button>
            </div>`).join("")
            : '<div class="empty-row">Nenhuma ocorrência encontrada.</div>';
    }

    function openRecordDetails(id) {
        const record = state.registros.find(item => String(item.id) === String(id));
        if (!record) return;
        text("#det-id", `#${record.id}`);
        text("#det-autor", record.autor_nome);
        text("#det-acusado", record.acusado_nome);
        text("#det-data", formatDate(record.data_criacao, true));
        text("#det-descricao", record.descricao || "Sem descrição.");
        const crimes = parseCrimes(record.crimes);
        $("#det-crimes").innerHTML = crimes.length
            ? crimes.map(crime => `<span class="crime-tag">${escapeHtml(crime)}</span>`).join("")
            : '<span class="cell-muted">Nenhuma infração informada.</span>';
        openModal("detalhes");
    }

    function renderOfficers(list) {
        state.oficiais = Array.isArray(list) ? list : [];
        filterOfficers();
    }

    function filterOfficers() {
        const query = $("#officers-filter").value.trim().toLocaleLowerCase("pt-BR");
        const filtered = state.oficiais.filter(officer => {
            return [officer.user_id, officer.nome].some(value => String(value || "").toLocaleLowerCase("pt-BR").includes(query));
        });
        text("#officers-count", `${filtered.length} online`);
        $("#oficiais-list").innerHTML = filtered.length
            ? filtered.map(officer => `<div class="officer-card">
                <div class="avatar">${escapeHtml(initials(officer.nome))}</div>
                <div><strong>${escapeHtml(officer.nome || "Oficial")}</strong><small>Distintivo ${escapeHtml(officer.user_id)}</small></div>
                <span class="online-dot" title="Em serviço"></span>
            </div>`).join("")
            : '<div class="empty-row">Nenhum oficial localizado.</div>';
    }

    function renderHistory(list) {
        const records = Array.isArray(list) ? list : [];
        $("#historico-list").innerHTML = records.length
            ? records.map(record => {
                const type = activityType(record).name;
                const description = String(record.descricao || "Sem descrição");
                return `<div class="table-row history-row">
                    <span class="protocol-id">#${escapeHtml(record.id)}</span>
                    <span>${escapeHtml(type)}</span>
                    <span>${escapeHtml(description.length > 55 ? `${description.slice(0, 55)}...` : description)}</span>
                    <span class="cell-muted">${formatDate(record.data_criacao)}</span>
                </div>`;
            }).join("")
            : '<div class="empty-row">Nenhum histórico encontrado.</div>';
        openModal("historico");
    }

    function openModal(name) {
        if ((name === "multa" || name === "prisao") && !state.selectedUserId) {
            showToast("Consulte um cidadão antes de continuar.", "warning");
            return;
        }
        const modal = $(`#modal-${name}`);
        if (modal) modal.style.display = "flex";
    }

    function closeModal(name) {
        const modal = $(`#modal-${name}`);
        if (modal) modal.style.display = "none";
    }

    function closeAllModals() {
        $$(".modal").forEach(modal => { modal.style.display = "none"; });
    }

    function confirmFine() {
        const value = Number($("#multa-valor").value);
        const reason = $("#multa-motivo").value.trim();
        if (!value || value <= 0 || !reason) {
            showToast("Informe valor e motivo da multa.", "error");
            return;
        }
        post("applyFine", { id: state.selectedUserId, valor: value, motivo: reason });
        $("#multa-valor").value = "";
        $("#multa-motivo").value = "";
        closeModal("multa");
        showToast("Multa encaminhada para registro.");
    }

    function confirmJail() {
        const months = Number($("#prisao-tempo").value);
        const reason = $("#prisao-motivo").value.trim();
        if (!months || months <= 0 || !reason) {
            showToast("Informe pena e motivo da prisão.", "error");
            return;
        }
        post("applyJail", { id: state.selectedUserId, tempo: months, motivo: reason });
        $("#prisao-tempo").value = "";
        $("#prisao-motivo").value = "";
        closeModal("prisao");
        showToast("Prisão encaminhada para registro.");
    }

    window.addEventListener("message", event => {
        const data = event.data || {};
        if (data.action === "open") openTablet(data);
        if (data.action === "updateSearch") renderSearchResult(data.result);
        if (data.action === "boletimSuccess") {
            resetReport();
            showToast("Boletim registrado com sucesso.");
            navigate("dashboard");
        }
        if (data.action === "updateRegistros") renderRecords(data.lista);
        if (data.action === "openHistory") renderHistory(data.lista);
        if (data.action === "updateOficiais") renderOfficers(data.lista);
    });

    document.addEventListener("click", event => {
        const nav = event.target.closest(".nav-item");
        if (nav) navigate(nav.dataset.page);

        const quick = event.target.closest("[data-go]");
        if (quick) navigate(quick.dataset.go);

        const next = event.target.closest("[data-next]");
        if (next) goNext(Number(next.dataset.next));

        const prev = event.target.closest("[data-prev]");
        if (prev) updateWizard(Number(prev.dataset.prev));

        const step = event.target.closest(".prog-step");
        if (step && Number(step.dataset.step) < state.currentStep) updateWizard(Number(step.dataset.step));

        const crime = event.target.closest(".crime-item[data-crime]");
        if (crime) toggleCrime(crime.dataset.crime);

        const modalTrigger = event.target.closest("[data-modal]");
        if (modalTrigger) openModal(modalTrigger.dataset.modal);

        const modalClose = event.target.closest("[data-close-modal]");
        if (modalClose) closeModal(modalClose.dataset.closeModal);

        const details = event.target.closest("[data-record-id]");
        if (details) openRecordDetails(details.dataset.recordId);

        if (event.target.classList.contains("modal")) event.target.style.display = "none";
    });

    $(".close-btn").addEventListener("click", closeTablet);
    $("#btn-search").addEventListener("click", () => {
        const id = $("#search-id").value.trim();
        if (!id) return showToast("Informe um passaporte.", "warning");
        post("searchPerson", { id });
    });
    $("#search-id").addEventListener("keydown", event => {
        if (event.key === "Enter") $("#btn-search").click();
    });
    $("#btn-person-history").addEventListener("click", () => {
        if (!state.selectedUserId) return;
        text("#hist-id-target", state.selectedUserId);
        post("getPersonHistory", { id: state.selectedUserId });
    });
    $("#crime-filter").addEventListener("input", event => renderCrimeOptions(event.target.value));
    $("#bol-acusado-id").addEventListener("input", updateReportSummary);
    $("#bol-descricao").addEventListener("input", event => text("#report-char-count", event.target.value.length));
    $("#records-filter").addEventListener("input", filterRecords);
    $("#officers-filter").addEventListener("input", filterOfficers);
    $("#btn-save-boletim").addEventListener("click", saveReport);
    $("#confirm-fine").addEventListener("click", confirmFine);
    $("#confirm-jail").addEventListener("click", confirmJail);
    document.addEventListener("keydown", event => {
        if (event.key === "Escape" && state.open) closeTablet();
    });

    updateClock();
    setInterval(updateClock, 1000);

    if (isPreview) {
        openTablet({
            dashboard: {
                oficiaisOnline: 12,
                totalBoletins: 184,
                userNome: "Kronnos Dev",
                feed: [
                    { id: 184, acusado_nome: "Carlos Andrade", crimes: '["Direção Perigosa"]' },
                    { id: 183, acusado_nome: "Marina Souza", crimes: '["Multa: R$2500"]' },
                    { id: 182, acusado_nome: "Rafael Lima", crimes: '["Pena: 12 meses"]' }
                ]
            },
            crimesList: [
                "Homicídio Doloso", "Roubo a Banco", "Roubo de Veículo", "Desacato",
                "Posse Ilegal de Armas", "Tráfico de Drogas", "Direção Perigosa",
                "Excesso de Velocidade", "Vandalismo", "Agressão", "Tentativa de Fuga"
            ]
        });
        state.registros = [
            { id: 184, autor_nome: "Kronnos Dev", acusado_nome: "Carlos Andrade", data_criacao: new Date().toISOString(), crimes: '["Direção Perigosa"]', descricao: "Condutor abordado após acompanhamento na região central." },
            { id: 183, autor_nome: "Paiva", acusado_nome: "Marina Souza", data_criacao: new Date(Date.now() - 86400000).toISOString(), crimes: '["Multa: R$2500"]', descricao: "Infração administrativa registrada." }
        ];
        state.oficiais = [
            { user_id: 1, nome: "Kronnos Dev" },
            { user_id: 17, nome: "Paiva" },
            { user_id: 24, nome: "Ramos" }
        ];
    }
})();
