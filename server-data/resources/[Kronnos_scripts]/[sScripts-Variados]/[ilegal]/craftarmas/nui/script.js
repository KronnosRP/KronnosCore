/* === CONFIGURAÇÃO DE DADOS === */
const weapons = {
    // Pistolas
    pistol: { id: 'pistol', name: 'Pistola Padrão', category: 'pistol', level: 0, image: 'http://localhost/crafts/arma/pistola.png', materials: { gatilho: 1, pecadearma: 1, placa: 1, mola: 1 } },
    combatpistol: { id: 'combatpistol', name: 'Pistola Glock', category: 'pistol', level: 1, image: 'http://localhost/crafts/arma/glock.png', materials: { gatilho: 2, pecadearma: 2, placa: 2, mola: 1 } },
    appistol: { id: 'appistol', name: 'Pistola Five', category: 'pistol', level: 2, image: 'http://localhost/crafts/arma/five.png', materials: { gatilho: 3, pecadearma: 2, placa: 2, mola: 2 } },
    heavypistol: { id: 'heavypistol', name: 'Desert Eagle', category: 'pistol', level: 2, image: 'http://localhost/crafts/arma/desert.png', materials: { gatilho: 2, pecadearma: 3, placa: 2, mola: 1 } },
    // SMGs
    microsmg: { id: 'microsmg', name: 'Micro SMG', category: 'sub', level: 3, image: 'http://localhost/crafts/arma/microsmg.png', materials: { gatilho: 3, pecadearma: 3, placa: 3, mola: 2 } },
    minismg: { id: 'minismg', name: 'Tec-9', category: 'sub', level: 3, image: 'http://localhost/crafts/arma/tec9.png', materials: { gatilho: 4, pecadearma: 3, placa: 3, mola: 2 } },
    smg: { id: 'smg', name: 'MP5', category: 'sub', level: 4, image: 'http://localhost/crafts/arma/SMG.png', materials: { gatilho: 4, pecadearma: 4, placa: 3, mola: 2 } },
    combatpdw: { id: 'combatpdw', name: 'Sig Sauer', category: 'sub', level: 5, image: 'http://localhost/crafts/arma/sigsauer.png', materials: { gatilho: 5, pecadearma: 4, placa: 3, mola: 3 } },
    // Rifles
    assaultrifle: { id: 'assaultrifle', name: 'AK-47', category: 'rifle', level: 6, image: 'http://localhost/crafts/arma/ak.png', materials: { gatilho: 6, pecadearma: 5, placa: 4, mola: 3 } },
    carbinerifle: { id: 'carbinerifle', name: 'M4A1', category: 'rifle', level: 6, image: 'http://localhost/crafts/arma/m4.png', materials: { gatilho: 6, pecadearma: 5, placa: 4, mola: 3 } },
    bullpuprifle: { id: 'bullpuprifle', name: 'Bullpup', category: 'rifle', level: 7, image: 'http://localhost/crafts/arma/g3.png', materials: { gatilho: 7, pecadearma: 6, placa: 4, mola: 3 } },
    specialcarbine: { id: 'specialcarbine', name: 'G36', category: 'rifle', level: 7, image: 'http://localhost/crafts/arma/especialcarabine.png', materials: { gatilho: 7, pecadearma: 6, placa: 5, mola: 4 } },
    compactrifle: { id: 'compactrifle', name: 'Parafal', category: 'rifle', level: 5, image: 'http://localhost/crafts/arma/fall.png', materials: { gatilho: 5, pecadearma: 4, placa: 4, mola: 3 } }
};

const materialsConfig = {
    gatilho: { name: 'Gatilho' },
    pecadearma: { name: 'Peça de Arma' },
    placa: { name: 'Placa de Metal' },
    mola: { name: 'Molas' }
};

let currentCategory = 'all';
let selectedWeapon = null;
let inventory = {};

/* === SISTEMA DE EVENTOS === */
window.addEventListener('message', (event) => {
    const data = event.data;
    const app = document.getElementById('app');

    switch (data.action) {
        case 'open':
            // Ativa o CSS para mostrar o menu suavemente
            app.style.display = 'flex';
            setTimeout(() => app.classList.add('visible'), 10);
            
            const money = data.money !== undefined ? data.money : 0;
            document.getElementById('playerMoney').innerText = `R$ ${money.toLocaleString('pt-BR')}`;
            
            renderWeapons();
            break;

        case 'close':
            app.classList.remove('visible');
            setTimeout(() => {
                if(!app.classList.contains('visible')) app.style.display = 'none';
            }, 300);
            selectedWeapon = null;
            break;

        case 'updateMaterials':
            inventory = data.materials || {};
            if(selectedWeapon) updateWeaponDetails(selectedWeapon);
            break;

        case 'updateProductions':
            renderProductionQueue(data.productions || []);
            break;
    }
});

// Fechar com ESC
document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') {
        fetch(`https://${GetParentResourceName()}/close`, { method: 'POST' });
    }
});

/* === FUNÇÕES DA INTERFACE === */
function filterCategory(category, btn) {
    currentCategory = category;
    document.querySelectorAll('.nav-btn').forEach(b => b.classList.remove('active'));
    btn.classList.add('active');
    renderWeapons();
}

function renderWeapons() {
    const list = document.getElementById('weaponsList');
    list.innerHTML = '';

    const filtered = Object.values(weapons).filter(w => 
        currentCategory === 'all' || w.category === currentCategory
    );

    filtered.forEach(weapon => {
        const card = document.createElement('div');
        card.className = 'weapon-card';
        card.onclick = () => selectWeapon(weapon, card);
        card.innerHTML = `
            <img src="${weapon.image}" onerror="this.src='https://placehold.co/100x50/141b22/FFF?text=IMG'">
            <h3>${weapon.name}</h3>
        `;
        list.appendChild(card);
    });
}

function selectWeapon(weapon, element) {
    selectedWeapon = weapon;
    
    document.querySelectorAll('.weapon-card').forEach(c => c.classList.remove('selected'));
    element.classList.add('selected');

    document.getElementById('emptyState').classList.add('hidden');
    document.getElementById('weaponDetails').classList.remove('hidden');

    document.getElementById('selectedWeaponName').innerText = weapon.name;
    document.getElementById('weaponLevel').innerText = weapon.level;
    document.getElementById('selectedWeaponImg').src = weapon.image;

    updateWeaponDetails(weapon);
}

function updateWeaponDetails(weapon) {
    const matList = document.getElementById('materialsList');
    matList.innerHTML = '';
    let canCraft = true;

    Object.entries(weapon.materials).forEach(([id, reqQtd]) => {
        const hasQtd = inventory[id] || 0;
        const hasEnough = hasQtd >= reqQtd;
        if(!hasEnough) canCraft = false;

        const matName = materialsConfig[id]?.name || id;
        
        const div = document.createElement('div');
        div.className = `mat-item ${hasEnough ? 'ok' : 'no'}`;
        div.innerHTML = `
            <span class="text-sm text-gray-300 font-bold">${matName}</span>
            <span class="font-mono ${hasEnough ? 'text-green-400' : 'text-red-400'}">
                ${hasQtd} / ${reqQtd}
            </span>
        `;
        matList.appendChild(div);
    });

    const btn = document.getElementById('craftBtn');
    btn.disabled = !canCraft;
    btn.onclick = () => {
        if(canCraft) {
            fetch(`https://${GetParentResourceName()}/craftWeapon`, {
                method: 'POST',
                body: JSON.stringify({ weaponId: weapon.id })
            });
            // Feedback visual no botão
            const originalContent = btn.innerHTML;
            btn.innerHTML = '<span class="btn-text">PROCESSANDO...</span>';
            btn.disabled = true;
            setTimeout(() => {
                btn.innerHTML = originalContent;
                if(selectedWeapon) updateWeaponDetails(selectedWeapon); // Reativa se ainda puder craftar
            }, 2000);
        }
    };
}

function renderProductionQueue(productions) {
    const queueContainer = document.getElementById('productionQueue');
    queueContainer.innerHTML = '';

    if (productions.length === 0) {
        queueContainer.innerHTML = '<div class="text-gray-500 text-sm ml-4 italic flex items-center h-full">Nenhuma produção ativa...</div>';
        return;
    }

    productions.forEach(prod => {
        const percent = ((prod.totalTime - prod.timeLeft) / prod.totalTime) * 100;
        
        const item = document.createElement('div');
        item.className = 'queue-item';
        item.innerHTML = `
            <div class="queue-header">
                <span>${prod.weaponName}</span>
                <span class="queue-timer font-mono">${prod.timeLeft}s</span>
            </div>
            <div class="progress-track">
                <div class="progress-fill" style="width: ${percent}%"></div>
            </div>
        `;
        queueContainer.appendChild(item);
    });
}

function searchWeapon() {
    const term = document.getElementById('searchInput').value.toLowerCase();
    document.querySelectorAll('.weapon-card').forEach(card => {
        const name = card.querySelector('h3').innerText.toLowerCase();
        card.style.display = name.includes(term) ? 'flex' : 'none';
    });
}