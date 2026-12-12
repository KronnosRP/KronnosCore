/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso ks_admin: script.js.

==========================================================
*/
// ========================================
// VARIÁVEIS GLOBAIS
// ========================================
let selectedPlayerId = null;
let currentPlayers = [];
let currentInventory = [];
let itemCategories = [];
let allItems = {};
let availableGroups = {};
let staffState = { noclip: false, god: false, invisible: false, esp: false };
let autoRefreshInterval = null;

// ========================================
// CONFIGURAÇÕES
// ========================================
const CONFIG = {
    itemImagePath: 'http://localhost/inventario/',
    vehicleImagePath: 'http://localhost/veiculos/',
    autoRefreshDelay: 3000,
    imageFormat: '.png'
};

// ========================================
// COMUNICAÇÃO COM O JOGO
// ========================================
window.addEventListener('message', function(event) {
    const data = event.data;
    
    if (data.action === "open") {
        openPanel();
    }
    
    if (data.action === "updateDashboard") {
        updateDashboard(data.data);
        if (data.showroom) {
            renderShowroom(data.showroom);
        }
        if (data.itemCategories) {
            itemCategories = data.itemCategories;
            allItems = data.allItems;
            renderItemsPage();
        }
        if (data.availableGroups) {
            availableGroups = data.availableGroups;
        }
        if (data.logs) {
            renderLiveLogs(data.logs);
        }
    }
    
    if (data.action === "openDetails") {
        renderPlayerDetails(data.data);
    }
    
    if (data.action === "updateGroups") {
        renderGroupsManagement(data.availableGroups, data.userGroups, data.targetId);
    }
});

document.addEventListener('keyup', function(e) {
    if (e.key === "Escape") {
        const modal = document.getElementById('custom-modal');
        if (modal.style.display === 'flex') {
            closeModal();
        } else {
            closePanel();
        }
    }
});

// ========================================
// FUNÇÕES DE PAINEL
// ========================================
function openPanel() {
    document.getElementById("app").style.display = "flex";
    document.body.classList.add('panel-open');
    startAutoRefresh();
}

function closePanel() {
    document.getElementById("app").style.display = "none";
    document.body.classList.remove('panel-open');
    stopAutoRefresh();
    post("close");
}

function post(endpoint, data = {}) {
    fetch(`https://${GetParentResourceName()}/${endpoint}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(data)
    }).catch(err => console.error('Fetch error:', err));
}

function GetParentResourceName() {
    return window.location.hostname === 'nui-game-internal' 
        ? window.location.pathname.replace(/^\//, '').split('/')[0] 
        : 'ks_admin';
}

// ========================================
// NAVEGAÇÃO
// ========================================
document.querySelectorAll('.nav-item').forEach(btn => {
    btn.addEventListener('click', function() {
        document.querySelectorAll('.nav-item').forEach(b => b.classList.remove('active'));
        document.querySelectorAll('.page').forEach(p => p.classList.remove('active'));
        
        this.classList.add('active');
        const targetPage = document.getElementById(this.dataset.target);
        if (targetPage) {
            targetPage.classList.add('active');
        }
        
        const titles = {
            'dashboard': 'Dashboard Overview',
            'players': 'Gerenciamento de Jogadores',
            'items': 'Biblioteca de Itens',
            'groups': 'Gerenciamento de Grupos',
            'world': 'Mundo & Clima',
            'vehicles': 'Showroom de Veículos',
            'logs': 'Live Logs'
        };
        document.getElementById("page-title").innerText = titles[this.dataset.target] || 'Admin Panel';
        
        if (this.dataset.target === 'groups') {
            renderGroupsPlayerList(currentPlayers);
        }
    });
});

// ========================================
// DASHBOARD
// ========================================
function updateDashboard(data) {
    if (!data) return;

    document.getElementById("admin-name").innerText = data.adminName || "Admin";
    
    const onlineText = `${data.online}<span class="sub">/${data.max_slots}</span>`;
    document.getElementById("dash-online").innerHTML = onlineText;
    document.getElementById("nav-count").innerText = data.online;
    
    document.getElementById("dash-eco").innerText = data.economy || "$0";
    document.getElementById("dash-uptime").innerHTML = (data.uptime || "0h 0m");
    document.getElementById("dash-reports").innerText = "0";
    
    document.getElementById("stat-uptime").innerText = data.uptime || "0h 0m";
    document.getElementById("stat-eco").innerText = data.economy || "$0";
    document.getElementById("stat-players").innerText = data.online || "0";

    currentPlayers = data.players || [];
    renderPlayerList(currentPlayers);
    
    addActivityLog(`Dashboard atualizado - ${data.online} jogadores online`);
}

// ========================================
// JOGADORES - RENDERIZAÇÃO
// ========================================
function renderPlayerList(players) {
    const ul = document.getElementById("p-list-ul");
    ul.innerHTML = "";
    
    if (!players || players.length === 0) {
        ul.innerHTML = "<div style='padding:12px; color:#666; font-size:0.8rem'>Nenhum jogador online.</div>";
        return;
    }

    players.forEach(p => {
        const avatarUrl = `https://ui-avatars.com/api/?name=${encodeURIComponent(p.name)}&background=random&size=32`;
        
        ul.innerHTML += `
            <div class="p-card" onclick="selectPlayer(${p.id}, this)">
                <img src="${avatarUrl}" class="p-avatar" loading="lazy">
                <div class="p-info">
                    <h4>${escapeHtml(p.name)}</h4>
                    <span>ID: ${p.id} | Ping: ${p.ping}ms</span>
                </div>
            </div>
        `;
    });
}

document.getElementById("p-search").addEventListener("input", function(e) {
    const searchTerm = e.target.value.toLowerCase();
    
    const filtered = currentPlayers.filter(p => {
        const name = (p.name || "").toLowerCase();
        const id = (p.id || "").toString();
        return name.includes(searchTerm) || id.includes(searchTerm);
    });
    
    renderPlayerList(filtered);
});

// ========================================
// SELEÇÃO DE JOGADOR
// ========================================
window.selectPlayer = function(playerId, element) {
    document.querySelectorAll(".p-card").forEach(c => c.classList.remove("selected"));
    if (element) element.classList.add("selected");
    
    selectedPlayerId = playerId;
    
    document.getElementById("p-details").classList.remove("hidden");
    document.getElementById("d-name").innerText = "Carregando...";
    
    post("reqDetails", { target: playerId });
}

// ========================================
// DETALHES DO JOGADOR
// ========================================
function renderPlayerDetails(data) {
    if (data.id !== selectedPlayerId) return;
    
    const avatarUrl = `https://ui-avatars.com/api/?name=${encodeURIComponent(data.name)}&background=random&size=64`;
    document.getElementById("d-name").innerText = data.name;
    document.getElementById("d-id").innerText = "ID: " + data.id;
    document.getElementById("d-avatar").src = avatarUrl;
    
    let healthPercent = calculateHealthPercent(data.health);
    document.getElementById("bar-hp").style.width = healthPercent + "%";
    document.getElementById("val-hp").innerText = Math.floor(healthPercent) + "%";
    
    let armorPercent = Math.min(100, Math.max(0, data.armor));
    document.getElementById("bar-arm").style.width = armorPercent + "%";
    document.getElementById("val-arm").innerText = armorPercent + "%";

    let hungerPercent = Math.min(100, Math.max(0, data.hunger));
    document.getElementById("bar-hunger").style.width = hungerPercent + "%";
    document.getElementById("val-hunger").innerText = Math.floor(hungerPercent) + "%";

    let thirstPercent = Math.min(100, Math.max(0, data.thirst));
    document.getElementById("bar-thirst").style.width = thirstPercent + "%";
    document.getElementById("val-thirst").innerText = Math.floor(thirstPercent) + "%";

    currentInventory = data.inventory || [];
    renderInventory(currentInventory);
}

function calculateHealthPercent(health) {
    if (health <= 100) return health;
    let percent = ((health - 100) / 100) * 100;
    return Math.min(100, Math.max(0, percent));
}

// ========================================
// INVENTÁRIO
// ========================================
function renderInventory(inventory) {
    const invGrid = document.querySelector(".inv-grid");
    invGrid.innerHTML = "";
    
    if (!inventory || inventory.length === 0) {
        invGrid.innerHTML = `<div style='color:#aaa; grid-column:span 4; text-align:center; padding:16px; font-size:0.8rem'>Inventário Vazio</div>`;
        return;
    }

    inventory.forEach((item, index) => {
        const imageUrl = CONFIG.itemImagePath + item.img + CONFIG.imageFormat;
        
        const slot = document.createElement('div');
        slot.className = 'slot';
        slot.title = item.name;
        slot.dataset.itemIndex = index;
        
        slot.innerHTML = `
            <div class="img-wrapper">
                <img src="${imageUrl}" class="item-img" onerror="this.style.display='none'; this.nextElementSibling.style.display='block';" loading="lazy">
                <i class="fa-solid fa-box fallback-icon" style="display:none"></i>
            </div>
            <div class="item-info">
                <span class="item-name" title="${escapeHtml(item.name)}">${escapeHtml(item.name)}</span>
                <span class="item-amount">${item.amount}x</span>
            </div>
            <button class="btn-remove-item" data-item-index="${index}" title="Remover">
                <i class="fa-solid fa-xmark"></i>
            </button>
        `;
        
        invGrid.appendChild(slot);
    });
}

// ========================================
// ITENS - PÁGINA DE SPAWNAR ITENS
// ========================================
function renderItemsPage() {
    if (!itemCategories || itemCategories.length === 0) return;
    
    const tabsContainer = document.getElementById("categories-tabs");
    const itemsGrid = document.getElementById("items-grid");
    
    tabsContainer.innerHTML = "";
    itemsGrid.innerHTML = "";
    
    itemCategories.forEach((category, index) => {
        const tab = document.createElement('button');
        tab.className = 'category-tab' + (index === 0 ? ' active' : '');
        tab.innerHTML = `<i class="fa-solid ${category.icon}"></i> ${category.name}`;
        tab.onclick = () => filterItemsByCategory(category.items, tab);
        tabsContainer.appendChild(tab);
    });
    
    if (itemCategories[0]) {
        renderItemsGrid(itemCategories[0].items);
    }
    
    document.getElementById("items-search").addEventListener("input", function(e) {
        const searchTerm = e.target.value.toLowerCase();
        
        if (searchTerm === "") {
            const activeTab = document.querySelector('.category-tab.active');
            if (activeTab) {
                activeTab.click();
            }
            return;
        }
        
        const filtered = Object.entries(allItems).filter(([id, name]) => 
            name.toLowerCase().includes(searchTerm) || id.toLowerCase().includes(searchTerm)
        );
        
        renderItemsGrid(filtered.map(([id]) => id));
    });
}

function filterItemsByCategory(items, tabElement) {
    document.querySelectorAll('.category-tab').forEach(t => t.classList.remove('active'));
    tabElement.classList.add('active');
    renderItemsGrid(items);
}

function renderItemsGrid(itemIds) {
    const itemsGrid = document.getElementById("items-grid");
    itemsGrid.innerHTML = "";
    
    if (!itemIds || itemIds.length === 0) {
        itemsGrid.innerHTML = "<div style='color:#aaa; padding:16px; font-size:0.8rem'>Nenhum item encontrado.</div>";
        return;
    }
    
    itemIds.forEach(itemId => {
        const itemName = allItems[itemId] || itemId;
        const normalizedId = normalizeItemName(itemId);
        const imageUrl = CONFIG.itemImagePath + normalizedId + CONFIG.imageFormat;
        
        const card = document.createElement('div');
        card.className = 'item-card';
        
        card.innerHTML = `
            <img src="${imageUrl}" class="item-card-img" onerror="this.src='https://placehold.co/48x48?text=Item'" loading="lazy">
            <span class="item-card-name">${escapeHtml(itemName)}</span>
            <button class="item-card-spawn" onclick="openSpawnItemModal('${escapeHtml(itemId)}', '${escapeHtml(itemName)}')">SPAWNAR</button>
        `;
        
        itemsGrid.appendChild(card);
    });
}

function normalizeItemName(itemId) {
    let name = String(itemId);
    name = name.replace(/^wbody\|/, '').replace(/^wammo\|/, '').replace(/^WEAPON_/, 'weapon_');
    name = name.toLowerCase().replace(/\s+/g, '_').replace(/[^\w_-]/g, '');
    return name;
}

window.openSpawnItemModal = function(itemId, itemName) {
    openModal('spawnSelf', { id: itemId, name: itemName });
}

// ========================================
// MODAL DE SELEÇÃO DE ITENS (ATUALIZADO)
// ========================================
window.openItemSelectorModal = function() {
    if (!selectedPlayerId) {
        showNotification('Selecione um jogador primeiro!', 'error');
        return;
    }
    
    const modal = document.getElementById('custom-modal');
    const title = document.getElementById('modal-title');
    const content = document.getElementById('modal-content');
    
    title.innerHTML = '<i class="fa-solid fa-gift"></i> Dar Item ao Jogador';
    
    const initialItems = Object.entries(allItems).slice(0, 40);
    
    content.innerHTML = `
        <div class="modal-info">
            Dando item para <strong>ID ${selectedPlayerId}</strong>
        </div>
        <div class="search-wrapper">
            <i class="fa-solid fa-magnifying-glass"></i>
            <input type="text" id="modal-search-input" placeholder="Buscar item pelo nome..." oninput="filterModalItems(this.value)">
        </div>
        <div class="modal-items-grid" id="modal-items-grid">
            ${initialItems.map(([id, name]) => `
                <div class="modal-item-card" onclick="selectItemToGive('${escapeHtml(id)}', '${escapeHtml(name)}')">
                    <div class="modal-item-img">
                        <img src="${CONFIG.itemImagePath}${normalizeItemName(id)}${CONFIG.imageFormat}" 
                             onerror="this.style.display='none'; this.nextElementSibling.style.display='flex';">
                        <div class="modal-item-fallback">
                            <i class="fa-solid fa-box"></i>
                        </div>
                    </div>
                    <span class="modal-item-name">${escapeHtml(name)}</span>
                </div>
            `).join('')}
        </div>
        <div class="modal-buttons">
            <button class="modal-btn cancel" onclick="closeModal()">Fechar</button>
        </div>
    `;
    
    modal.style.display = 'flex';
    
    setTimeout(() => {
        document.getElementById('modal-search-input').focus();
    }, 100);
}

window.filterModalItems = function(searchTerm) {
    const term = searchTerm.toLowerCase();
    const grid = document.getElementById('modal-items-grid');
    
    const filtered = Object.entries(allItems).filter(([id, name]) => 
        name.toLowerCase().includes(term) || id.toLowerCase().includes(term)
    );
    
    grid.innerHTML = filtered.slice(0, 40).map(([id, name]) => `
        <div class="modal-item-card" onclick="selectItemToGive('${escapeHtml(id)}', '${escapeHtml(name)}')">
            <div class="modal-item-img">
                <img src="${CONFIG.itemImagePath}${normalizeItemName(id)}${CONFIG.imageFormat}" 
                     onerror="this.style.display='none'; this.nextElementSibling.style.display='flex';">
                <div class="modal-item-fallback">
                    <i class="fa-solid fa-box"></i>
                </div>
            </div>
            <span class="modal-item-name">${escapeHtml(name)}</span>
        </div>
    `).join('');
}

window.selectItemToGive = function(itemId, itemName) {
    closeModal();
    setTimeout(() => {
        openModal('giveItem', { id: itemId, name: itemName });
    }, 100);
}

// ========================================
// MODAL DE SPAWNAR ITEM (ATUALIZADO)
// ========================================
window.openModal = function(type, data = {}) {
    const modal = document.getElementById('custom-modal');
    const title = document.getElementById('modal-title');
    const content = document.getElementById('modal-content');
    
    if (type === 'giveItem') {
        title.innerHTML = '<i class="fa-solid fa-gift"></i> Dar Item';
        content.innerHTML = `
            <div class="modal-info">
                Dando <strong>${escapeHtml(data.name)}</strong> para <strong>ID ${selectedPlayerId}</strong>
            </div>
            <div class="modal-item-img-preview">
                <img src="${CONFIG.itemImagePath}${normalizeItemName(data.id)}${CONFIG.imageFormat}" 
                     onerror="this.style.display='none'; this.nextElementSibling.style.display='flex';">
                <div class="modal-item-fallback">
                    <i class="fa-solid fa-box"></i>
                </div>
            </div>
            <div class="modal-input-group">
                <button class="qty-btn" onclick="changeQuantity(-1, 'give')">-</button>
                <input type="number" id="input-give-amount" value="1" min="1" max="9999">
                <button class="qty-btn" onclick="changeQuantity(1, 'give')">+</button>
            </div>
            <div class="quantity-hint">
                Pressione <strong>ESC</strong> para cancelar
            </div>
            <div class="modal-buttons">
                <button class="modal-btn cancel" onclick="closeModal()">Cancelar</button>
                <button class="modal-btn confirm" onclick="confirmGiveItem('${escapeHtml(data.id)}')">Dar Item</button>
            </div>
        `;
    } else if (type === 'remove') {
        title.innerHTML = '<i class="fa-solid fa-trash"></i> Remover Item';
        content.innerHTML = `
            <div class="modal-info">
                Removendo <strong>${escapeHtml(data.name)}</strong> de <strong>ID ${selectedPlayerId}</strong>
            </div>
            <div class="modal-item-img-preview">
                <img src="${CONFIG.itemImagePath}${normalizeItemName(data.id)}${CONFIG.imageFormat}" 
                     onerror="this.style.display='none'; this.nextElementSibling.style.display='flex';">
                <div class="modal-item-fallback">
                    <i class="fa-solid fa-box"></i>
                </div>
            </div>
            <div class="modal-input-group">
                <button class="qty-btn" onclick="changeQuantity(-1, 'remove')">-</button>
                <input type="number" id="input-remove-amount" value="${data.amount}" min="1" max="${data.amount}">
                <button class="qty-btn" onclick="changeQuantity(1, 'remove')">+</button>
            </div>
            <div class="quantity-hint">
                Máximo disponível: ${data.amount}x
            </div>
            <div class="modal-buttons">
                <button class="modal-btn cancel" onclick="closeModal()">Cancelar</button>
                <button class="modal-btn confirm red" onclick="confirmRemoveItem('${escapeHtml(data.id)}', ${data.amount})">Remover</button>
            </div>
        `;
    } else if (type === 'spawnSelf') {
        title.innerHTML = '<i class="fa-solid fa-box"></i> Spawnar Item';
        content.innerHTML = `
            <div class="modal-info">
                Spawnando <strong>${escapeHtml(data.name)}</strong> para o seu inventário
            </div>
            <div class="modal-item-img-preview">
                <img src="${CONFIG.itemImagePath}${normalizeItemName(data.id)}${CONFIG.imageFormat}" 
                     onerror="this.style.display='none'; this.nextElementSibling.style.display='flex';">
                <div class="modal-item-fallback">
                    <i class="fa-solid fa-box"></i>
                </div>
            </div>
            <div class="modal-input-group">
                <button class="qty-btn" onclick="changeQuantity(-1, 'spawn')">-</button>
                <input type="number" id="input-spawn-amount" value="1" min="1" max="9999">
                <button class="qty-btn" onclick="changeQuantity(1, 'spawn')">+</button>
            </div>
            <div class="quantity-hint">
                Pressione <strong>ESC</strong> para cancelar
            </div>
            <div class="modal-buttons">
                <button class="modal-btn cancel" onclick="closeModal()">Cancelar</button>
                <button class="modal-btn confirm" onclick="confirmSpawnItemSelf('${escapeHtml(data.id)}')">Spawnar</button>
            </div>
        `;
    }
    
    modal.style.display = 'flex';
    
    setTimeout(() => {
        const input = content.querySelector('input');
        if (input) {
            input.focus();
            input.select();
        }
    }, 100);
}

// ========================================
// CONTROLES DE QUANTIDADE
// ========================================
window.changeQuantity = function(delta, type) {
    let inputId;
    if (type === 'give') inputId = 'input-give-amount';
    else if (type === 'remove') inputId = 'input-remove-amount';
    else if (type === 'spawn') inputId = 'input-spawn-amount';
    else return;
    
    const input = document.getElementById(inputId);
    if (!input) return;
    
    let current = parseInt(input.value) || 1;
    let newVal = current + delta;
    
    const min = parseInt(input.min) || 1;
    const max = parseInt(input.max) || 9999;
    
    newVal = Math.max(min, Math.min(max, newVal));
    input.value = newVal;
}

// ========================================
// CONFIRMAÇÕES
// ========================================
window.confirmGiveItem = function(itemId) {
    const amount = parseInt(document.getElementById('input-give-amount').value);
    
    if (isNaN(amount) || amount <= 0) {
        showNotification('Quantidade inválida!', 'error');
        return;
    }
    
    post("giveItem", {
        target: selectedPlayerId,
        itemId: itemId,
        amount: amount
    });
    
    addActivityLog(`Dando ${amount}x ${itemId} para ID ${selectedPlayerId}`);
    closeModal();
    
    setTimeout(() => {
        post("reqDetails", { target: selectedPlayerId });
    }, 500);
}

window.confirmSpawnItemSelf = function(itemId) {
    const amount = parseInt(document.getElementById('input-spawn-amount').value);
    
    if (isNaN(amount) || amount <= 0) {
        showNotification('Quantidade inválida!', 'error');
        return;
    }
    
    post("spawnItemSelf", {
        itemId: itemId,
        amount: amount
    });
    
    addActivityLog(`Spawnou ${amount}x ${itemId} para si mesmo`);
    closeModal();
}

window.confirmRemoveItem = function(itemId, maxAmount) {
    const amount = parseInt(document.getElementById('input-remove-amount').value);
    
    if (isNaN(amount) || amount <= 0) {
        showNotification('Quantidade inválida!', 'error');
        return;
    }
    
    if (amount > maxAmount) {
        showNotification(`Máximo: ${maxAmount}x`, 'error');
        return;
    }
    
    post("removeItem", {
        target: selectedPlayerId,
        itemId: itemId,
        amount: amount
    });
    
    addActivityLog(`Removendo ${amount}x ${itemId} de ID ${selectedPlayerId}`);
    closeModal();
    
    setTimeout(() => {
        post("reqDetails", { target: selectedPlayerId });
    }, 500);
}

// ========================================
// MODAL DE ANÚNCIO
// ========================================
window.openAnnouncementModal = function() {
    const modal = document.getElementById('custom-modal');
    const title = document.getElementById('modal-title');
    const content = document.getElementById('modal-content');
    
    title.innerHTML = '<i class="fa-solid fa-bullhorn"></i> Anúncio Global';
    content.innerHTML = `
        <div class="modal-info">
            Este anúncio será enviado para <strong>todos os jogadores online</strong>
        </div>
        <div class="modal-field">
            <label>Mensagem</label>
            <textarea id="input-announcement" placeholder="Digite a mensagem do anúncio..."></textarea>
        </div>
        <div class="modal-buttons">
            <button class="modal-btn cancel" onclick="closeModal()">Cancelar</button>
            <button class="modal-btn confirm" onclick="confirmAnnouncement()">Enviar</button>
        </div>
    `;
    
    modal.style.display = 'flex';
    setTimeout(() => document.getElementById('input-announcement').focus(), 100);
}

window.confirmAnnouncement = function() {
    const message = document.getElementById('input-announcement').value.trim();
    
    if (!message) {
        showNotification('Digite uma mensagem!', 'error');
        return;
    }
    
    post("sendAnnouncement", { message: message });
    
    addActivityLog(`Anúncio enviado: ${message}`);
    closeModal();
    showNotification('Anúncio enviado com sucesso!', 'success');
}

// ========================================
// MODAL DE TELEPORTE
// ========================================
window.openTeleportModal = function() {
    const modal = document.getElementById('custom-modal');
    const title = document.getElementById('modal-title');
    const content = document.getElementById('modal-content');
    
    title.innerHTML = '<i class="fa-solid fa-location-dot"></i> Teleporte XYZ';
    content.innerHTML = `
        <div class="modal-field">
            <label>Coordenada X</label>
            <input type="number" id="input-coord-x" value="0" step="0.1">
        </div>
        <div class="modal-field">
            <label>Coordenada Y</label>
            <input type="number" id="input-coord-y" value="0" step="0.1">
        </div>
        <div class="modal-field">
            <label>Coordenada Z</label>
            <input type="number" id="input-coord-z" value="0" step="0.1">
        </div>
        <div class="modal-buttons">
            <button class="modal-btn cancel" onclick="closeModal()">Cancelar</button>
            <button class="modal-btn confirm" onclick="confirmTeleport()">Teleportar</button>
        </div>
    `;
    
    modal.style.display = 'flex';
    setTimeout(() => document.getElementById('input-coord-x').focus(), 100);
}

window.confirmTeleport = function() {
    const x = parseFloat(document.getElementById('input-coord-x').value);
    const y = parseFloat(document.getElementById('input-coord-y').value);
    const z = parseFloat(document.getElementById('input-coord-z').value);
    
    if (isNaN(x) || isNaN(y) || isNaN(z)) {
        showNotification('Coordenadas inválidas!', 'error');
        return;
    }
    
    post("teleportXYZ", { x: x, y: y, z: z });
    
    addActivityLog(`Teleportou para XYZ: ${x.toFixed(1)}, ${y.toFixed(1)}, ${z.toFixed(1)}`);
    closeModal();
}

// ========================================
// FECHAR MODAL
// ========================================
function closeModal() {
    document.getElementById('custom-modal').style.display = 'none';
}

// ========================================
// REMOVER ITEM DO INVENTÁRIO
// ========================================
document.addEventListener('click', function(e) {
    if (e.target.closest('.btn-remove-item')) {
        const btn = e.target.closest('.btn-remove-item');
        const index = parseInt(btn.dataset.itemIndex);
        const item = currentInventory[index];
        
        if (item) {
            openModal('remove', item);
        }
    }
});

// ========================================
// NOTIFICAÇÕES
// ========================================
function showNotification(message, type = 'info') {
    const notif = document.createElement('div');
    notif.className = `notification ${type}`;
    notif.textContent = message;
    document.body.appendChild(notif);
    
    setTimeout(() => notif.classList.add('show'), 10);
    setTimeout(() => {
        notif.classList.remove('show');
        setTimeout(() => notif.remove(), 300);
    }, 3000);
}

// ========================================
// VEÍCULOS
// ========================================
function renderShowroom(vehicles) {
    const grid = document.getElementById("veh-list");
    grid.innerHTML = "";
    
    if (!vehicles || vehicles.length === 0) {
        grid.innerHTML = "<div style='color:#aaa; padding:16px; font-size:0.8rem'>Nenhum veículo configurado.</div>";
        return;
    }

    vehicles.forEach(v => {
        let imageUrl = v.img;
        
        if (!imageUrl || imageUrl.includes('wikia')) {
            imageUrl = CONFIG.vehicleImagePath + v.model + CONFIG.imageFormat;
        }
        
        const card = document.createElement('div');
        card.className = 'veh-card';
        
        card.innerHTML = `
            <img src="${imageUrl}" 
                 class="veh-img" 
                 alt="${escapeHtml(v.label)}"
                 onerror="this.src='https://placehold.co/400x200?text=${encodeURIComponent(v.label)}'"
                 loading="lazy">
            <div class="veh-info">
                <h4>${escapeHtml(v.label)}</h4>
                <button class="btn-spawn" onclick="spawnVehicle('${v.model}')">SPAWN</button>
            </div>
        `;
        
        grid.appendChild(card);
    });
}

// ========================================
// AÇÕES GLOBAIS
// ========================================
window.act = function(actionType) {
    post("vehicleAction", { action: actionType });
    addActivityLog(`Ação executada: ${actionType}`);
}

window.actP = function(actionType) {
    if (!selectedPlayerId) {
        showNotification('Selecione um jogador primeiro!', 'error');
        return;
    }
    
    post("performAction", { type: actionType, target: selectedPlayerId });
    addActivityLog(`Ação ${actionType} executada no ID ${selectedPlayerId}`);
}

window.spawnVehicle = function(model) {
    post("spawnVehicle", { model: model });
    addActivityLog(`Veículo ${model} spawnado`);
}

window.world = function(action, value) {
    post("worldAction", { action: action, value: value });
    addActivityLog(`Mundo alterado: ${action} = ${value}`);
}

window.freezeAll = function() {
    post("performAction", { type: "freezeall", target: 0 });
    addActivityLog("Todos os jogadores foram congelados");
}

// ========================================
// STAFF MODES
// ========================================
window.toggle = function(mode) {
    staffState[mode] = !staffState[mode];
    const btn = document.getElementById("btn-" + mode);
    
    const activeClass = {
        'noclip': 'active-red',
        'god': 'active-gold',
        'invisible': 'active-green',
        'esp': 'active-green'
    }[mode];
    
    if (staffState[mode]) {
        btn.classList.add(activeClass);
    } else {
        btn.classList.remove(activeClass);
    }
    
    post("toggleStaffMode", { mode: mode, state: staffState[mode] });
    addActivityLog(`${mode.toUpperCase()}: ${staffState[mode] ? 'ON' : 'OFF'}`);
}

// ========================================
// LOGS
// ========================================
function addActivityLog(message) {
    const logsContainer = document.getElementById("activity-logs");
    const timestamp = new Date().toLocaleTimeString('pt-BR');
    
    const logItem = document.createElement('div');
    logItem.className = 'log-item';
    logItem.innerHTML = `<span style="color:#888">${timestamp}</span> ${escapeHtml(message)}`;
    
    logsContainer.insertBefore(logItem, logsContainer.firstChild);
    
    while (logsContainer.children.length > 50) {
        logsContainer.removeChild(logsContainer.lastChild);
    }
}

function renderLiveLogs(logs) {
    const fullLogs = document.getElementById("full-logs");
    fullLogs.innerHTML = "";
    
    if (!logs || logs.length === 0) {
        fullLogs.innerHTML = "<div style='color:#666; padding:12px; font-size:0.8rem'>Nenhum log disponível.</div>";
        return;
    }
    
    logs.forEach(log => {
        const logItem = document.createElement('div');
        logItem.className = 'log-item';
        logItem.innerHTML = `<span style="color:#888">${log.timestamp}</span> ${escapeHtml(log.message)}`;
        fullLogs.appendChild(logItem);
    });
}

// ========================================
// GROUPS - GERENCIAMENTO
// ========================================
function renderGroupsPlayerList(players) {
    const list = document.getElementById("groups-players-list");
    list.innerHTML = "";
    
    if (!players || players.length === 0) {
        list.innerHTML = "<div style='padding:12px; color:#666; font-size:0.8rem'>Nenhum jogador online.</div>";
        return;
    }
    
    players.forEach(p => {
        const avatarUrl = `https://ui-avatars.com/api/?name=${encodeURIComponent(p.name)}&background=random&size=32`;
        
        const card = document.createElement('div');
        card.className = 'p-card';
        card.onclick = () => selectPlayerForGroups(p.id, card);
        
        card.innerHTML = `
            <img src="${avatarUrl}" class="p-avatar" loading="lazy">
            <div class="p-info">
                <h4>${escapeHtml(p.name)}</h4>
                <span>ID: ${p.id}</span>
            </div>
        `;
        
        list.appendChild(card);
    });
}

function selectPlayerForGroups(playerId, element) {
    document.querySelectorAll("#groups-players-list .p-card").forEach(c => c.classList.remove("selected"));
    element.classList.add("selected");
    
    selectedPlayerId = playerId;
    
    document.getElementById("groups-management").classList.remove("hidden");
    
    post("requestGroups", { target: playerId });
}

function renderGroupsManagement(availableGroupsData, userGroups, targetId) {
    if (targetId !== selectedPlayerId) return;
    
    const player = currentPlayers.find(p => p.id === targetId);
    if (player) {
        document.getElementById("groups-player-name").innerText = player.name;
    }
    
    const currentContainer = document.getElementById("groups-current");
    currentContainer.innerHTML = "";
    
    if (!userGroups || userGroups.length === 0) {
        currentContainer.innerHTML = "<div style='padding:8px; color:#666; font-size:0.75rem'>Nenhum grupo</div>";
    } else {
        userGroups.forEach(group => {
            const badge = document.createElement('div');
            badge.className = 'group-badge';
            badge.innerHTML = `
                ${escapeHtml(group)}
                <i class="fa-solid fa-xmark" onclick="removeGroupFromPlayer('${escapeHtml(group)}')"></i>
            `;
            currentContainer.appendChild(badge);
        });
    }
    
    const availableContainer = document.getElementById("groups-available");
    availableContainer.innerHTML = "";
    
    if (!availableGroupsData || Object.keys(availableGroupsData).length === 0) {
        availableContainer.innerHTML = "<div style='padding:8px; color:#666; font-size:0.75rem; grid-column: span 2;'>Nenhum grupo disponível</div>";
        return;
    }
    
    for (const [groupName, groupData] of Object.entries(availableGroupsData)) {
        if (userGroups && userGroups.includes(groupName)) continue;
        
        const btn = document.createElement('button');
        btn.className = 'group-add-btn';
        btn.textContent = groupData.title || groupName;
        btn.onclick = () => addGroupToPlayer(groupName);
        
        availableContainer.appendChild(btn);
    }
}

window.addGroupToPlayer = function(groupName) {
    if (!selectedPlayerId) return;
    
    post("addGroup", { target: selectedPlayerId, groupName: groupName });
    
    addActivityLog(`Grupo '${groupName}' adicionado ao ID ${selectedPlayerId}`);
    
    setTimeout(() => {
        post("requestGroups", { target: selectedPlayerId });
    }, 500);
}

window.removeGroupFromPlayer = function(groupName) {
    if (!selectedPlayerId) return;
    
    post("removeGroup", { target: selectedPlayerId, groupName: groupName });
    
    addActivityLog(`Grupo '${groupName}' removido do ID ${selectedPlayerId}`);
    
    setTimeout(() => {
        post("requestGroups", { target: selectedPlayerId });
    }, 500);
}

document.getElementById("groups-search").addEventListener("input", function(e) {
    const searchTerm = e.target.value.toLowerCase();
    
    const filtered = currentPlayers.filter(p => {
        const name = (p.name || "").toLowerCase();
        const id = (p.id || "").toString();
        return name.includes(searchTerm) || id.includes(searchTerm);
    });
    
    renderGroupsPlayerList(filtered);
});

// ========================================
// AUTO-REFRESH
// ========================================
function startAutoRefresh() {
    stopAutoRefresh();
    
    autoRefreshInterval = setInterval(() => {
        const playersPage = document.getElementById('players');
        if (playersPage && playersPage.classList.contains('active')) {
            post("requestUpdate", {});
        }
    }, CONFIG.autoRefreshDelay);
}

function stopAutoRefresh() {
    if (autoRefreshInterval) {
        clearInterval(autoRefreshInterval);
        autoRefreshInterval = null;
    }
}

// ========================================
// UTILITÁRIOS
// ========================================
function escapeHtml(text) {
    const div = document.createElement('div');
    div.textContent = text;
    return div.innerHTML;
}

// ========================================
// INICIALIZAÇÃO
// ========================================
document.addEventListener('DOMContentLoaded', () => {
    //console.log('[NEXUS PRIME] Interface carregada');
    addActivityLog('Sistema iniciado');
});