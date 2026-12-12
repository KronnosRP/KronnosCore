/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_jobs: app.js.

==========================================================
*/
const appContainer = document.querySelector("#app");
const jobList = document.querySelector("#jobList");

// Elementos da direita (Detalhes)
const jobImage = document.querySelector("#jobImage");
const jobCategory = document.querySelector("#jobCategory");
const jobTitle = document.querySelector("#jobTitle");
const jobDesc = document.querySelector("#jobDesc");
const jobVehicle = document.querySelector("#jobVehicle");
const jobStops = document.querySelector("#jobStops");
const jobPay = document.querySelector("#jobPay");
const jobDiff = document.querySelector("#jobDiff");

const startBtn = document.querySelector("#startBtn");
const closeBtn = document.querySelector("#closeBtn");

let jobsData = [];
let currentJob = null;

// Helper para chamadas NUI
const resourceName = typeof GetParentResourceName === "function" ? GetParentResourceName() : null;
const post = (name, data = {}) => {
    if (!resourceName) return Promise.resolve({ ok: true });
    return fetch(`https://${resourceName}/${name}`, {
        method: "POST",
        headers: { "Content-Type": "application/json; charset=UTF-8" },
        body: JSON.stringify(data)
    }).catch(() => ({ ok: false }));
};

const formatMoney = value => Number(value || 0).toLocaleString("pt-BR");

function closeAgency() {
    appContainer.classList.remove("visible");
    setTimeout(() => {
        post("close");
    }, 200); // Aguarda a animação acabar para avisar o client
}

function selectJob(jobId) {
    currentJob = jobsData.find(j => j.id === jobId) || jobsData[0];
    if (!currentJob) return;

    // Atualiza classes ativas na lista
    document.querySelectorAll(".job-card").forEach(card => {
        if (card.dataset.id === currentJob.id) {
            card.classList.add("active");
        } else {
            card.classList.remove("active");
        }
    });

    // Animação leve da imagem
    jobImage.style.opacity = "0";
    setTimeout(() => {
        jobImage.src = currentJob.image;
        jobImage.style.opacity = "1";
    }, 150);

    // Atualiza textos
    jobCategory.textContent = currentJob.category;
    jobTitle.textContent = currentJob.label;
    jobDesc.textContent = currentJob.description;
    
    jobVehicle.textContent = currentJob.vehicle.toUpperCase();
    jobStops.textContent = `${currentJob.stops} PONTOS`;
    jobPay.textContent = `$${formatMoney(currentJob.paymentMin)} - $${formatMoney(currentJob.paymentMax)}`;
    jobDiff.textContent = currentJob.difficulty.toUpperCase();
}

function renderJobList(activeJobId) {
    if (!Array.isArray(jobsData) || jobsData.length === 0) return;

    jobList.innerHTML = jobsData.map(job => `
        <button class="job-card" data-id="${job.id}">
            <img src="${job.image}" alt="${job.label}">
            <div class="job-card-info">
                <small>${job.category}</small>
                <strong>${job.label}</strong>
            </div>
        </button>
    `).join("");

    // Adiciona evento de clique para cada card
    document.querySelectorAll(".job-card").forEach(card => {
        card.addEventListener("click", () => selectJob(card.dataset.id));
    });

    // Seleciona o job atual ou o primeiro da lista
    selectJob(activeJobId || jobsData[0].id);
}

// Escutando comandos do Client Lua
window.addEventListener("message", event => {
    const data = event.data || {};

    if (data.action === "open") {
        jobsData = Array.isArray(data.jobs) ? data.jobs : [];
        renderJobList(data.activeJob);
        appContainer.classList.add("visible");
    } else if (data.action === "close") {
        appContainer.classList.remove("visible");
    }
});

// Botões de ação
closeBtn.addEventListener("click", closeAgency);

startBtn.addEventListener("click", () => {
    if (!currentJob) return;

    startBtn.disabled = true;
    appContainer.classList.remove("visible");
    
    post("selectJob", { jobId: currentJob.id });
    
    setTimeout(() => { 
        startBtn.disabled = false; 
    }, 1000);
});

// Fechar com ESC
document.addEventListener("keydown", event => {
    if (event.key === "Escape" && appContainer.classList.contains("visible")) {
        closeAgency();
    }
});

// Avisar o client que o DOM está carregado
async function announceReady(attempt = 0) {
    const response = await post("ready");
    if (response?.ok || attempt >= 10 || !resourceName) return;
    window.setTimeout(() => announceReady(attempt + 1), 500);
}
announceReady();

// Dados de simulação se abrir no navegador fora do FiveM
if (!resourceName && new URLSearchParams(location.search).has("preview")) {
    window.dispatchEvent(new MessageEvent("message", {
        data: {
            action: "open",
            jobs: [
                { id:"lixeiro", label:"Lixeiro", category:"Serviços Urbanos", description:"Mantenha a cidade limpa recolhendo resíduos em pontos residenciais e comerciais.", difficulty:"Fácil", image:"assets/lixeiro.jpg", vehicle:"Trash", stops:5, paymentMin:450, paymentMax:650 },
                { id:"entregador", label:"Entregador", category:"Logística", description:"Transporte encomendas pela cidade cumprindo uma rota comercial de entregas.", difficulty:"Médio", image:"assets/entregador.jpg", vehicle:"Boxville", stops:5, paymentMin:420, paymentMax:620 }
            ]
        }
    }));
}