/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_notify: script.js.

==========================================================
*/
const container = document.getElementById('notify-container');
let config = null;

window.addEventListener('message', (event) => {
    if (event.data.action === 'init') {
        config = event.data.config;
    } else if (event.data.action === 'notify') {
        createNotification(event.data);
    }
});

// Avisa Lua que NUI está pronta
document.addEventListener('DOMContentLoaded', () => {
    fetch(`https://${GetParentResourceName()}/nuiReady`, {
        method: 'POST', body: JSON.stringify({})
    }).catch(()=>{});
});

function createNotification(data) {
    if (!config) return;

    // Tratamento de bugs comuns do vRP
    let title = data.title;
    let message = data.message;
    let duration = data.time;
    let type = data.type || 'info';

    if (!message || message === "undefined") message = "";
    
    // Se a mensagem for número, é o tempo
    if (!isNaN(message) && message !== "" && typeof message !== 'string') {
        duration = parseInt(message);
        message = "";
    }
    if (typeof message === 'string' && !isNaN(parseInt(message)) && message.length < 6) {
         duration = parseInt(message);
         message = "";
    }

    if (!duration) duration = config.DefaultTime || 5000;
    
    let typeConfig = config.Types[type] || config.Types['info'];

    // --- CRIAR HTML ---
    const card = document.createElement('div');
    card.classList.add('notify');

    card.innerHTML = `
        <div class="notify-border" style="background: ${typeConfig.color}"></div>
        <div class="notify-icon" style="color: ${typeConfig.color}">
            <i class="${typeConfig.icon} anim-${typeConfig.anim || 'pulse'}"></i>
        </div>
        <div class="notify-content">
            <div class="notify-title" style="color: ${typeConfig.color}">${title || typeConfig.title}</div>
            ${message ? `<div class="notify-message">${message}</div>` : ''}
        </div>
        <div class="notify-bar">
            <span style="background: ${typeConfig.color}"></span>
        </div>
    `;

    container.appendChild(card);

    // Animação Barra
    const bar = card.querySelector('.notify-bar span');
    setTimeout(() => {
        bar.style.transition = `width ${duration}ms linear`;
        bar.style.width = '0%';
    }, 50);

    // Remover
    setTimeout(() => {
        card.style.animation = 'slideOut 0.4s forwards';
        card.addEventListener('animationend', () => card.remove());
    }, duration);
}