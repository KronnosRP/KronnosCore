const ammo = {
    // Pistolas
    snspistol_mk2: {
        id: 'snspistol_mk2',
        name: 'Munição Pistola Frajuta',
        amount: 30,
        materials: {
            capsula: 2,
            placa: 1,
            polvora: 1
        }
    },
    combatpistol: {
        id: 'combatpistol',
        name: 'Munição Glock',
        amount: 30,
        materials: {
            capsula: 3,
            placa: 1,
            polvora: 2
        }
    },
    pistol_mk2: {
        id: 'pistol_mk2',
        name: 'Munição Five',
        amount: 30,
        materials: {
            capsula: 3,
            placa: 2,
            polvora: 2
        }
    },
    pistol50: {
        id: 'pistol50',
        name: 'Munição Desert Eagle',
        amount: 30,
        materials: {
            capsula: 4,
            placa: 2,
            polvora: 3
        }
    },
    // Submetralhadoras
    microsmg: {
        id: 'microsmg',
        name: 'Munição Micro SMG',
        amount: 50,
        materials: {
            capsula: 5,
            placa: 2,
            polvora: 3
        }
    },
    machinepistol: {
        id: 'machinepistol',
        name: 'Munição Tec 9',
        amount: 50,
        materials: {
            capsula: 5,
            placa: 2,
            polvora: 3
        }
    },
    smg: {
        id: 'smg',
        name: 'Munição SMG',
        amount: 50,
        materials: {
            capsula: 6,
            placa: 3,
            polvora: 4
        }
    },
    combatpdw: {
        id: 'combatpdw',
        name: 'Munição Combat PDW',
        amount: 50,
        materials: {
            capsula: 7,
            placa: 3,
            polvora: 4
        }
    },
    // Rifles
    assaultrifle: {
        id: 'assaultrifle',
        name: 'Munição AK-47',
        amount: 60,
        materials: {
            capsula: 8,
            placa: 4,
            polvora: 5
        }
    },
    carbinerifle: {
        id: 'carbinerifle',
        name: 'Munição M4',
        amount: 60,
        materials: {
            capsula: 8,
            placa: 4,
            polvora: 5
        }
    },
    specialcarbine_mk2: {
        id: 'specialcarbine_mk2',
        name: 'Munição G3',
        amount: 60,
        materials: {
            capsula: 9,
            placa: 4,
            polvora: 6
        }
    },
    specialcarbine: {
        id: 'specialcarbine',
        name: 'Munição Carabina Especial',
        amount: 60,
        materials: {
            capsula: 9,
            placa: 5,
            polvora: 6
        }
    },
    compactrifle: {
        id: 'compactrifle',
        name: 'Munição Parafal',
        amount: 60,
        materials: {
            capsula: 7,
            placa: 4,
            polvora: 5
        }
    }
};

const materials = {
    capsula: { name: 'Cápsulas', icon: '🔫' },
    placa: { name: 'Placa de Metal', icon: '🛡️' },
    polvora: { name: 'Pólvora', icon: '💨' }
};
let selectedAmmo = null;

document.addEventListener('DOMContentLoaded', () => {
    renderAmmo();
    setupEventListeners();

    window.addEventListener('message', (event) => {
        const data = event.data;

        switch (data.action) {
            case 'open':
                document.getElementById('craftingMenu').classList.remove('hidden');
                document.getElementById('productionMenu')?.classList.add('hidden');
                updatePlayerInfo(data.playerName);
                break;
            case 'close':
                document.getElementById('craftingMenu').classList.add('hidden');
                break;
            case 'openProduction':
                document.getElementById('productionMenu').classList.remove('hidden');
                document.getElementById('craftingMenu').classList.add('hidden');
                break;
            case 'closeProduction':
                document.getElementById('productionMenu').classList.add('hidden');
                break;
            case 'updateMaterials':
                updateMaterialsAvailability(data.materials);
                break;
            case 'updateProductions':
                updateProductionList(data.productions);
                break;
        }
    });
});

function setupEventListeners() {
    document.getElementById('craftBtn')?.addEventListener('click', () => {
        if (selectedAmmo) {
            fetch(`https://${GetParentResourceName()}/craftAmmo`, {
                method: 'POST',
                body: JSON.stringify({
                    ammoId: selectedAmmo.id
                })
            });
        }
    });

    document.getElementById('productionBtn')?.addEventListener('click', () => {
        fetch(`https://${GetParentResourceName()}/openProduction`, {
            method: 'POST'
        });
    });

    document.getElementById('closeProductionBtn')?.addEventListener('click', () => {
        fetch(`https://${GetParentResourceName()}/closeProduction`, {
            method: 'POST'
        });
    });

    document.addEventListener('keyup', (e) => {
        if (e.key === 'Escape') {
            fetch(`https://${GetParentResourceName()}/close`, {
                method: 'POST'
            });
            fetch(`https://${GetParentResourceName()}/closeProduction`, {
                method: 'POST'
            });
        }
    });
}

function renderAmmo() {
    const ammoList = document.getElementById('ammoList');
    if (!ammoList) return;
    
    ammoList.innerHTML = '';

    Object.values(ammo).forEach(ammoType => {
        const div = document.createElement('div');
        div.className = 'ammo-item';
        div.innerHTML = `
            <img src="http://localhost/inventario/AMMO_PISTOL_MK2.png"" alt="Munição" class="ammo-icon">
            <div>
                <h3 class="text-xl font-bold">${ammoType.name}</h3>
                <p class="text-sm text-gray-400">Quantidade: ${ammoType.amount}</p>
            </div>
        `;
        div.addEventListener('click', () => selectAmmo(ammoType));
        ammoList.appendChild(div);
    });
}

// Atualizar a função selectAmmo para incluir ícones nos materiais
function selectAmmo(ammoType) {
    selectedAmmo = ammoType;
    
    document.querySelectorAll('.ammo-item').forEach(item => {
        item.classList.remove('selected');
        if (item.querySelector('h3').textContent === ammoType.name) {
            item.classList.add('selected');
        }
    });

    document.getElementById('selectedAmmoName').textContent = ammoType.name;

    const materialsList = document.getElementById('materialsList');
    materialsList.innerHTML = '';

    Object.entries(ammoType.materials).forEach(([materialId, amount]) => {
        const material = materials[materialId];
        const div = document.createElement('div');
        div.className = 'material-item';
        div.innerHTML = `
            <img src="${getMaterialImage(materialId)}" alt="${material.name}" class="material-icon">
            <p class="text-sm text-gray-400">${material.name}</p>
            <p class="text-lg font-bold">${amount}</p>
        `;
        materialsList.appendChild(div);
    });
}
function getMaterialImage(materialId) {
    const images = {
        capsula: "https://localhost/inventario/capsulas.png",
        placa: "https://localhost/inventario/metal.png",
        polvora: "https://localhost/inventario/polvora.png"
    };
    
    return images[materialId] || images.capsula;
}
function updatePlayerInfo(name) {
    document.getElementById('playerName').textContent = name;
}

function updateMaterialsAvailability(availableMaterials) {
    if (!selectedAmmo) return;

    const canCraft = Object.entries(selectedAmmo.materials).every(
        ([materialId, required]) => availableMaterials[materialId] >= required
    );

    const craftBtn = document.getElementById('craftBtn');
    if (craftBtn) {
        if (canCraft) {
            craftBtn.classList.remove('disabled');
        } else {
            craftBtn.classList.add('disabled');
        }
    }
}

function updateProductionList(productions) {
    const productionList = document.getElementById('productionList');
    if (!productionList) return;

    productionList.innerHTML = '';

    if (productions.length === 0) {
        productionList.innerHTML = '<p class="text-center text-gray-400">Nenhuma produção em andamento</p>';
        return;
    }

    productions.forEach(prod => {
        const progress = ((prod.totalTime - prod.timeLeft) / prod.totalTime) * 100;
        const minutes = Math.floor(prod.timeLeft / 60);
        const seconds = prod.timeLeft % 60;

        const div = document.createElement('div');
        div.className = 'production-item';
        div.innerHTML = `
            <div class="flex justify-between items-center mb-2">
                <span class="font-bold">${prod.ammoName}</span>
                <span>${minutes}:${seconds.toString().padStart(2, '0')}</span>
            </div>
            <div class="progress-bar">
                <div class="progress" style="width: ${progress}%"></div>
            </div>
        `;
        productionList.appendChild(div);
    });
}