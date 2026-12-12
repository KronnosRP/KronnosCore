/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_conce: script.js.

==========================================================
*/
let dealershipData = {};
let currentCategory = "";
let selectedCar = null;

window.addEventListener('message', (event) => {
    const data = event.data;

    if (data.action === "open") {
        dealershipData = data.vehicles;
        document.getElementById('player-wallet').innerText = "$ " + formatMoney(data.wallet);
        renderCategories();
        document.getElementById('app').style.display = 'flex';
    }

    if (data.action === "close") {
        closeUI();
    }
});

window.addEventListener('keyup', (e) => {
    if (e.key === "Escape") {
        closeUI();
    }
});

function renderCategories() {
    const list = document.getElementById('category-list');
    list.innerHTML = "";
    
    const fragment = document.createDocumentFragment();
    let first = true;

    for (const category in dealershipData) {
        const btn = document.createElement('button');
        btn.className = "cat-btn";
        if (first) {
            btn.classList.add('active');
            currentCategory = category;
            first = false;
        }
        
        btn.innerHTML = `${category} <i class="fa-solid fa-chevron-right" style="font-size: 10px; opacity: 0.5;"></i>`;
        
        btn.onclick = () => {
            document.querySelectorAll('.cat-btn').forEach(b => b.classList.remove('active'));
            btn.classList.add('active');
            currentCategory = category;
            renderVehicles();
        };

        fragment.appendChild(btn);
    }
    
    list.appendChild(fragment);
    renderVehicles();
}

function renderVehicles() {
    const grid = document.getElementById('vehicle-list');
    const title = document.getElementById('current-category-title');
    
    grid.innerHTML = "";
    title.innerText = currentCategory;

    const vehicles = dealershipData[currentCategory];

    if (!vehicles || vehicles.length === 0) {
        grid.innerHTML = "<p style='color: #888;'>Nenhum veículo disponível.</p>";
        return;
    }

    const fragment = document.createDocumentFragment();

    vehicles.forEach(veh => {
        const imgPath = `http://localhost/veiculos/${veh.model}.png`; 

        const card = document.createElement('div');
        card.className = "veh-card";
        card.innerHTML = `
            <div class="veh-img-box">
                <img src="${imgPath}" onerror="this.src='https://via.placeholder.com/200x100/121214/ffffff?text=SEM+IMAGEM'">
            </div>
            <div class="veh-info">
                <h3>${veh.name}</h3>
                <div class="veh-price">$ ${formatMoney(veh.price)}</div>
                
                <div class="veh-performance">
                    <div class="perf-bar">
                        <span>Velocidade</span>
                        <div class="bar-bg"><div class="bar-fill" style="width: ${veh.speed}%"></div></div>
                    </div>
                    <div class="perf-bar">
                        <span>Motor</span>
                        <div class="bar-bg"><div class="bar-fill" style="width: ${veh.engine}%"></div></div>
                    </div>
                </div>

                <div class="veh-actions" style="display: flex; gap: 8px; margin-top: 15px;">
                    <button class="btn-outline" style="flex: 1; padding: 10px; font-size: 0.8rem; border-radius: 4px; color: #fff; background: transparent; border: 1px solid #1f1f23; cursor: pointer; text-transform: uppercase; font-weight: 700;" onclick="requestTestDrive('${veh.model}')">Teste</button>
                    <button class="btn-buy" style="flex: 2; margin-top: 0; padding: 10px;" onclick="openModal('${veh.model}', '${veh.name}', ${veh.price}, '${imgPath}')">Comprar</button>
                </div>
            </div>
        `;
        fragment.appendChild(card);
    });
    
    grid.appendChild(fragment);
}

function openModal(model, name, price, img) {
    selectedCar = { model: model, name: name, price: price };
    document.getElementById('modal-name').innerText = name;
    document.getElementById('modal-price').innerText = "$ " + formatMoney(price);
    document.getElementById('modal-img').src = img;
    document.getElementById('purchase-modal').style.display = 'flex';
}

function closeModal() {
    selectedCar = null;
    document.getElementById('purchase-modal').style.display = 'none';
}

function confirmPurchase() {
    if (!selectedCar) return;
    fetch(`https://${GetParentResourceName()}/buyVehicle`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ model: selectedCar.model })
    });
    closeUI();
}

// NOVA FUNÇÃO: Dispara o Test Drive e fecha a UI otimisticamente
function requestTestDrive(modelName) {
    fetch(`https://${GetParentResourceName()}/testDrive`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ model: modelName })
    });
    closeUI();
}

function closeUI() {
    document.getElementById('app').style.display = 'none'; 
    closeModal();
    fetch(`https://${GetParentResourceName()}/close`, { method: 'POST' });
}

function formatMoney(n) {
    return new Intl.NumberFormat('en-US').format(n);
}