/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_loadingscreen: app.js.

==========================================================
*/
const progress = document.getElementById("progress");
const percentage = document.getElementById("percentage");
const status = document.getElementById("status");
const tipText = document.getElementById("tipText");
const clock = document.getElementById("clock");
const sessionHash = document.getElementById("sessionHash");
const canvas = document.getElementById("matrix");
const context = canvas.getContext("2d");

const messages = [
    "Sincronizando sistemas protegidos",
    "Validando integridade da sessão",
    "Carregando recursos do núcleo",
    "Ativando camada de segurança",
    "Preparando ambiente da cidade"
];

const stages = {
    startInitFunction: "Inicializando núcleo",
    startInitFunctionOrder: "Organizando recursos",
    initFunctionInvoking: "Carregando módulos",
    initFunctionInvoked: "Validando integridade",
    endInitFunction: "Finalizando conexão"
};

let currentProgress = 0;
let messageIndex = 0;
let columns = [];
let lastMatrixFrame = 0;

function randomHash() {
    const part = () => Math.random().toString(16).slice(2, 6).toUpperCase();
    return `${part()}-${part()}-${part()}`;
}

function setProgress(value) {
    currentProgress = Math.max(currentProgress, Math.min(100, Math.round(value)));
    progress.style.width = `${currentProgress}%`;
    percentage.textContent = currentProgress;

    if (currentProgress >= 98) status.textContent = "Acesso autorizado";
    else if (currentProgress >= 75) status.textContent = "Sincronizando personagem";
    else if (currentProgress >= 45) status.textContent = "Carregando recursos";
    else if (currentProgress >= 15) status.textContent = "Canal seguro estabelecido";
}

function resizeMatrix() {
    canvas.width = window.innerWidth;
    canvas.height = window.innerHeight;
    columns = Array.from({ length: Math.ceil(canvas.width / 28) }, () => Math.random() * -40);
}

function drawMatrix(timestamp) {
    if (timestamp - lastMatrixFrame < 50) {
        requestAnimationFrame(drawMatrix);
        return;
    }
    lastMatrixFrame = timestamp;
    context.fillStyle = "rgba(3, 5, 9, .08)";
    context.fillRect(0, 0, canvas.width, canvas.height);
    context.font = "10px Consolas";

    columns.forEach((position, index) => {
        const char = Math.random() > .5
            ? Math.floor(Math.random() * 2)
            : Math.floor(Math.random() * 16).toString(16).toUpperCase();
        context.fillStyle = Math.random() > .92 ? "rgba(140,85,255,.5)" : "rgba(53,242,255,.28)";
        context.fillText(char, index * 28, position * 17);
        columns[index] = position * 17 > canvas.height && Math.random() > .985 ? 0 : position + .32;
    });

    requestAnimationFrame(drawMatrix);
}

window.addEventListener("message", (event) => {
    const data = event.data || {};
    if (data.eventName === "loadProgress") {
        setProgress((Number(data.loadFraction) || 0) * 100);
    } else if (stages[data.eventName]) {
        status.textContent = stages[data.eventName];
    }
});

window.addEventListener("resize", resizeMatrix);
resizeMatrix();
requestAnimationFrame(drawMatrix);
sessionHash.textContent = randomHash();

setInterval(() => {
    clock.textContent = new Date().toLocaleTimeString("pt-BR", { hour12: false });
}, 1000);

setInterval(() => {
    messageIndex = (messageIndex + 1) % messages.length;
    tipText.textContent = messages[messageIndex];
    sessionHash.textContent = randomHash();
}, 4500);

if (!window.invokeNative) {
    const preview = setInterval(() => {
        if (currentProgress >= 93) return clearInterval(preview);
        setProgress(currentProgress + Math.random() * 2.4);
    }, 650);
}
