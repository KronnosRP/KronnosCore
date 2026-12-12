/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso bank: script.js.

==========================================================
*/
let chartInstance = null;

window.addEventListener('message', function(event) {
    let item = event.data;

    if (item.action === 'bankmenu' || item.action === 'updatevalue') {
        document.getElementById('app').style.display = 'flex';
        
        // Atualiza Valores Financeiros
        setMoney('header-wallet', item.walletMoney || 0);
        setMoney('dash-balance', item.playerBankMoney || 0);
        
        // Atualiza Textos (Corrigido o bug do NaN)
        if(item.playerName) setTextOnly('player-name-header', item.playerName);

        if (item.graphDays) {
            updateChart(item.graphDays);
            setMoney('dash-income', item.graphDays[7] || 0);
            setMoney('dash-expense', item.graphDays[8] || 0);
        }

        if (item.db) renderTransactions(item.db);
        if (item.multas !== undefined) renderFines(item.multas);
    }
});

// Nova função exclusiva para formatar dinheiro
function setMoney(id, val) {
    const el = document.getElementById(id);
    if(el) el.innerText = "$" + formatMoney(val);
}

// Nova função exclusiva para injetar texto limpo
function setTextOnly(id, text) {
    const el = document.getElementById(id);
    if(el) el.innerText = text;
}

document.onkeyup = function(data) {
    if (data.which == 27) closeBank();
};

function closeBank() {
    document.getElementById('app').style.display = 'none';
    document.getElementById('action-amount').value = '';
    document.getElementById('transfer-id').value = '';
    fetch(`https://${GetParentResourceName()}/action`, { method: 'POST', body: JSON.stringify({ action: "close" }) });
}

function sendAction(type) {
    let amount = document.getElementById('action-amount').value;
    let iban = document.getElementById('transfer-id').value;
    if (!amount || amount <= 0) return;

    fetch(`https://${GetParentResourceName()}/action`, {
        method: 'POST', body: JSON.stringify({ action: type, value: amount, iban: iban })
    });
    
    document.getElementById('action-amount').value = '';
    document.getElementById('transfer-id').value = '';
}

function switchTab(tab) {
    document.querySelectorAll('.page').forEach(p => p.classList.remove('active'));
    document.querySelectorAll('.nav-item').forEach(b => b.classList.remove('active'));
    
    document.getElementById('tab-' + tab).classList.add('active');
    event.currentTarget.classList.add('active');
}

function renderTransactions(transactions) {
    let html = '';
    let list = Array.isArray(transactions) ? transactions : []; 

    if (list.length === 0) {
        html = '<div style="padding:20px; text-align:center; color:#555;">Nenhuma transação encontrada.</div>';
    } else {
        list.forEach(t => {
            let isDeposit = (t.type == 'deposit' || t.type == 'salary');
            let signal = isDeposit ? '+ ' : '- ';
            let label = t.type == 'deposit' ? 'Depósito Bancário' : (t.type == 'withdraw' ? 'Saque' : (t.type == 'salary' ? 'Salário' : 'Transferência'));

            html += `
                <div class="trans-item">
                    <div class="t-details">
                        <strong>${label}</strong>
                        <small>${t.date || 'Recente'}</small>
                    </div>
                    <div class="t-amount">
                        ${signal}$${formatMoney(t.value)}
                    </div>
                </div>
            `;
        });
    }
    
    // Injeta na lista do dashboard E na lista completa
    const dashList = document.getElementById('trans-list-dashboard');
    const fullList = document.getElementById('trans-list-full');
    if(dashList) dashList.innerHTML = html;
    if(fullList) fullList.innerHTML = html;
}

function renderFines(finesData) {
    let html = '';
    let total = parseInt(finesData) || 0;

    if (total <= 0) {
        html = '<div style="padding:20px; text-align:center; color:#555;">Nenhuma multa pendente.</div>';
    } else {
        html = `
        <div class="trans-item">
            <div class="t-details">
                <strong>Infrações Acumuladas</strong>
                <small>Governo de San Andreas</small>
            </div>
            <div class="t-amount" style="color: #fff;">
                -$${formatMoney(total)}
            </div>
            <button class="btn-pay-fine" onclick="payFine('total', ${total})">PAGAR</button>
        </div>`;
    }
    const el = document.getElementById('fines-list');
    if(el) el.innerHTML = html;
}

function payFine(id, price) {
    fetch(`https://${GetParentResourceName()}/finesPayment`, { method: 'POST', body: JSON.stringify({ id: id, price: price }) });
}

function formatMoney(n) {
    return new Intl.NumberFormat('en-US').format(n);
}

function updateChart(dataValues) {
    const ctx = document.getElementById('financeChart').getContext('2d');
    let weeklyData = dataValues.slice(0, 7).reverse();

    if (chartInstance) chartInstance.destroy();

    let gradient = ctx.createLinearGradient(0, 0, 0, 200);
    gradient.addColorStop(0, 'rgba(255, 255, 255, 0.1)');
    gradient.addColorStop(1, 'rgba(255, 255, 255, 0.0)');

    chartInstance = new Chart(ctx, {
        type: 'line',
        data: {
            labels: ['D-6', 'D-5', 'D-4', 'D-3', 'D-2', 'Ontem', 'Hoje'],
            datasets: [{
                label: 'Fluxo',
                data: weeklyData,
                borderColor: '#ffffff',
                backgroundColor: gradient,
                borderWidth: 2,
                tension: 0.3,
                fill: true,
                pointBackgroundColor: '#000',
                pointBorderColor: '#fff',
                pointRadius: 3
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: { legend: { display: false } },
            scales: {
                y: { display: false, min: 0 },
                x: { grid: { display: false }, ticks: { color: '#666', font: { size: 10 } } }
            }
        }
    });
}