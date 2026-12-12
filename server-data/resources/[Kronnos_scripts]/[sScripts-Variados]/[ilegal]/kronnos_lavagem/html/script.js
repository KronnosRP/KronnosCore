/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_lavagem: script.js.

==========================================================
*/
let maxAmount = 0;
let taxRate = 0;

window.addEventListener('message', (event) => {
    const data = event.data;

    if (data.action === "open") {
        document.getElementById('app').classList.remove('hidden');
        
        maxAmount = data.currentMoney;
        taxRate = data.taxRate;
        
        // Reset Inputs
        resetInputs();
        
        // Animação de Entrada dos Números
        animateNumber("available-money", 0, maxAmount, 1500);
        
    } else if (data.action === "close") {
        document.getElementById('app').classList.add('hidden');
    }
});

function resetInputs() {
    const input = document.getElementById('input-amount');
    const slider = document.getElementById('range-slider');
    
    input.value = "";
    slider.max = maxAmount;
    slider.value = 0;
    
    updateCalculations(0);
}

// Sincronização Input <-> Slider
const inputEl = document.getElementById('input-amount');
const sliderEl = document.getElementById('range-slider');

inputEl.addEventListener('input', (e) => {
    let val = parseInt(e.target.value.replace(/\D/g, '')) || 0;
    if (val > maxAmount) val = maxAmount;
    
    e.target.value = val > 0 ? val : ""; // Mantém input limpo se for 0
    sliderEl.value = val;
    updateCalculations(val);
});

sliderEl.addEventListener('input', (e) => {
    const val = parseInt(e.target.value);
    inputEl.value = val > 0 ? val : "";
    updateCalculations(val);
});

function updateCalculations(amount) {
    const fee = Math.floor(amount * taxRate);
    const final = amount - fee;

    document.getElementById('tax-value').innerText = formatBRL(fee);
    document.getElementById('final-value').innerText = formatBRL(final);
}

function confirmWash() {
    const amount = parseInt(document.getElementById('input-amount').value) || 0;
    if (amount > 0 && amount <= maxAmount) {
        // Efeito visual no botão antes de enviar
        const btn = document.querySelector('.btn-primary');
        btn.innerHTML = "PROCESSANDO...";
        
        setTimeout(() => {
            fetch(`https://${GetParentResourceName()}/washMoney`, {
                method: 'POST',
                body: JSON.stringify({ amount: amount })
            });
            // Reset texto do botão depois
            setTimeout(() => { btn.innerHTML = "EXECUTAR TRANSAÇÃO"; }, 500);
        }, 300); // Pequeno delay dramático
    }
}

function closeUI() {
    fetch(`https://${GetParentResourceName()}/close`, { method: 'POST', body: JSON.stringify({}) });
}

document.onkeyup = (data) => {
    if (data.which == 27) closeUI();
};

// Utils
function formatBRL(value) {
    return value.toLocaleString('pt-BR', { style: 'currency', currency: 'BRL' });
}

function animateNumber(id, start, end, duration) {
    const obj = document.getElementById(id);
    let startTimestamp = null;
    const step = (timestamp) => {
        if (!startTimestamp) startTimestamp = timestamp;
        const progress = Math.min((timestamp - startTimestamp) / duration, 1);
        const current = Math.floor(progress * (end - start) + start);
        obj.innerHTML = current.toLocaleString('pt-BR'); // Formatação sem R$ para o número hero
        if (progress < 1) {
            window.requestAnimationFrame(step);
        }
    };
    window.requestAnimationFrame(step);
}