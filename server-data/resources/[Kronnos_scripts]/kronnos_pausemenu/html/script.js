/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_pausemenu: script.js.

==========================================================
*/
const app = document.getElementById('app');

window.addEventListener('message', function(event) {
    const item = event.data;

    if (item.action === 'open_ui') {
        app.classList.add('show');
    } 
    else if (item.action === 'update_data') {
        const data = item.data;
        if(data) {
            setText('char-name', data.name);
            setText('char-job', data.job || "Desempregado");
            setText('char-money', "$ " + (data.money || "0"));
            setText('char-bank', "$ " + (data.bank || "0"));
        }
    }
    else if (item.action === 'close') {
        app.classList.remove('show');
    }
    else if (item.action === 'copyLink') {
        copyToClipboard(item.link);
    }
});

function setText(id, text) {
    const el = document.getElementById(id);
    if (el) el.innerText = text;
}

// Lógica para fechar com ESC quando o menu já está aberto
document.onkeydown = function(data) {
    if (data.key === "Escape" || data.which === 27) {
        resume();
    }
};

function resume() {
    fetch(`https://${GetParentResourceName()}/close`, { method: 'POST' });
}

function openMap() {
    fetch(`https://${GetParentResourceName()}/openMap`, { method: 'POST' });
}

function openSettings() {
    fetch(`https://${GetParentResourceName()}/openSettings`, { method: 'POST' });
}

function openLink(type) {
    fetch(`https://${GetParentResourceName()}/openUrl`, {
        method: 'POST',
        body: JSON.stringify({ type: type })
    });
}

function quit() {
    fetch(`https://${GetParentResourceName()}/disconnect`, { method: 'POST' });
}

function copyToClipboard(text) {
    const el = document.createElement('textarea');
    el.value = text;
    document.body.appendChild(el);
    el.select();
    document.execCommand('copy');
    document.body.removeChild(el);
}