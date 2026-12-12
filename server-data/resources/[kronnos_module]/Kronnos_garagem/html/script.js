/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_garagem: script.js.

==========================================================
*/
let currentGarage = null;
let garageData = { blip: 357, color: 3, blipCoords: null, spawnCoords: null };
let dynamicGaragesCache = {};

document.addEventListener("DOMContentLoaded", () => { fetch(`https://${GetParentResourceName()}/uiReady`, { method: 'POST' }); });

window.addEventListener('message', (event) => {
    const data = event.data;

    if (data.action === "open") {
        document.getElementById('player-panel').style.display = 'flex';
        document.getElementById('admin-panel').style.display = 'none';
        document.getElementById('garage-title').innerText = data.garageName;
        currentGarage = data.garageId; 
        document.getElementById('kronnos-garage-app').style.display = 'flex';
        renderVehicles(data.vehicles); // O Array vem seguro do servidor agora
    }

    if (data.action === "openAdmin") {
        document.getElementById('player-panel').style.display = 'none';
        document.getElementById('admin-panel').style.display = 'flex';
        document.getElementById('kronnos-garage-app').style.display = 'flex';
        dynamicGaragesCache = data.garages;
        switchAdminTab('create');
        renderAdminGarages();
    }

    if (data.action === "hide") document.getElementById('kronnos-garage-app').style.display = 'none';
    if (data.action === "show") document.getElementById('kronnos-garage-app').style.display = 'flex';

    if (data.action === "setCoords") {
        if (data.type === "blip") {
            garageData.blipCoords = data.coords;
            let btn = document.getElementById('lbl-blip');
            btn.classList.add('set'); btn.innerText = "Terminal Definido";
        } else {
            garageData.spawnCoords = data.coords;
            let btn = document.getElementById('lbl-spawn');
            btn.classList.add('set'); btn.innerText = "Vaga Definida";
        }
    }
});

window.addEventListener('keyup', (e) => { if (e.key === "Escape") closeUI(); });

function switchAdminTab(tab) {
    document.getElementById('tab-create').classList.remove('active');
    document.getElementById('tab-manage').classList.remove('active');
    document.getElementById('admin-tab-create').style.display = 'none';
    document.getElementById('admin-tab-manage').style.display = 'none';

    document.getElementById(`tab-${tab}`).classList.add('active');
    document.getElementById(`admin-tab-${tab}`).style.display = 'block';
}

function selectOpt(element, type) {
    let parent = element.parentElement;
    parent.querySelectorAll('.box-btn').forEach(b => b.classList.remove('active'));
    element.classList.add('active');
    garageData[type] = parseInt(element.getAttribute('data-val'));
}

function startPlacement(type) { fetch(`https://${GetParentResourceName()}/startPlacement`, { method: 'POST', body: JSON.stringify({ type: type }) }); }

function submitNewGarage() {
    const id = document.getElementById('gar-id').value;
    const name = document.getElementById('gar-name').value;
    const type = document.getElementById('gar-type').value;
    const permission = document.getElementById('gar-permission').value;

    if (!id || !name || !garageData.blipCoords || !garageData.spawnCoords) return;

    fetch(`https://${GetParentResourceName()}/createGarageAdmin`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
            id: id, name: name, blip: garageData.blip, color: garageData.color,
            coords: garageData.blipCoords, spawnCoords: garageData.spawnCoords,
            type: type, permission: permission
        })
    });
    closeUI();
}

function deleteGarage(id) {
    fetch(`https://${GetParentResourceName()}/deleteGarageAdmin`, {
        method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ id: id })
    });
    closeUI();
}

function renderAdminGarages() {
    const list = document.getElementById('manage-list');
    list.innerHTML = "";

    if(!dynamicGaragesCache || Object.keys(dynamicGaragesCache).length === 0) {
        list.innerHTML = "<p style='color: var(--text-secondary); text-align: center; margin-top: 20px;'>Nenhuma infraestrutura detectada.</p>";
        return;
    }

    Object.keys(dynamicGaragesCache).forEach(id => {
        const gar = dynamicGaragesCache[id];
        const permText = gar.permission ? `<i class="fa-solid fa-lock"></i> ${gar.permission}` : `<i class="fa-solid fa-globe"></i> Acesso Livre`;
        
        list.innerHTML += `
            <div class="veh-item" style="flex-direction: column; align-items: stretch; gap: 10px;">
                <div style="display: flex; justify-content: space-between; align-items: center;">
                    <div class="veh-info">
                        <h3>${gar.name}</h3>
                        <div class="veh-stats">
                            <span class="stat"><i class="fa-solid fa-hashtag"></i> ${id}</span>
                            <span class="stat"><i class="fa-solid fa-sitemap"></i> ${gar.type.toUpperCase()}</span>
                        </div>
                        <div class="veh-stats" style="margin-top: 5px;">
                            <span class="stat" style="color: var(--status-out);">${permText}</span>
                        </div>
                    </div>
                    <button class="action-btn danger-btn" style="width: auto; padding: 10px 20px;" onclick="deleteGarage('${id}')"><i class="fa-solid fa-trash"></i></button>
                </div>
            </div>
        `;
    });
}

function renderVehicles(vehicles) {
    const list = document.getElementById('vehicle-list');
    list.innerHTML = "";

    if(!vehicles || vehicles.length === 0) {
        list.innerHTML = "<p style='color: var(--text-secondary); text-align: center; margin-top: 20px;'>Nenhum veículo disponível para você nesta instalação.</p>";
        return;
    }

    vehicles.forEach(v => {
        const isStored = v.state === 1;
        const statusClass = isStored ? "in" : "out";
        const statusText = isStored ? "Disponível" : "Em Trânsito";
        const actionBtn = isStored 
            ? `<button class="action-btn" style="width: auto; padding: 10px 25px;" onclick="spawnVehicle('${v.vehicle}')">RETIRAR</button>`
            : `<button class="action-btn secondary-btn" style="width: auto; padding: 10px 25px;" onclick="storeVehicle('${v.vehicle}')">GUARDAR</button>`;

        list.innerHTML += `
            <div class="veh-item">
                <div class="veh-img-box">
                    <img src="http://localhost/veiculos/${v.vehicle}.png" onerror="this.style.display='none'">
                </div>
                <div class="veh-info-wrapper">
                    <div class="veh-info">
                        <h3>${v.vehicle}</h3>
                        <div class="veh-stats">
                            <span class="stat"><i class="fa-solid fa-wrench"></i> ${(v.engine/10).toFixed(0)}%</span>
                            <span class="stat"><i class="fa-solid fa-gas-pump"></i> ${v.fuel}%</span>
                        </div>
                    </div>
                    <div style="display: flex; gap: 15px; align-items: center;">
                        <span class="badge ${statusClass}">${statusText}</span>
                        ${actionBtn}
                    </div>
                </div>
            </div>
        `;
    });
}

function spawnVehicle(model) { fetch(`https://${GetParentResourceName()}/spawnVehicle`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ model: model, garage: currentGarage }) }); closeUI(); }
function storeVehicle(model) { fetch(`https://${GetParentResourceName()}/storeVehicle`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ model: model, garage: currentGarage }) }); closeUI(); }
function closeUI() { document.getElementById('kronnos-garage-app').style.display = 'none'; fetch(`https://${GetParentResourceName()}/close`, { method: 'POST' }); }