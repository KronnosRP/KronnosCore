const app = document.getElementById('app');
const container = document.getElementById('outfit-container');
const logoDiv = document.getElementById('org-logo');
const orgNameSpan = document.getElementById('org-name');

// Escuta as mensagens vindas do Lua
window.addEventListener('message', (event) => {
    const item = event.data;

    if (item.showmenu) {
        openMenu(item.set);
    }

    if (item.hidemenu) {
        closeUI();
    }
});

function openMenu(config) {
    // Mostra o APP com display flex
    app.style.display = 'flex';
    app.classList.add('fade-in'); // Adiciona animação
    container.innerHTML = ''; // Limpa cards anteriores
    
    // Configura a Logo e o Nome da Organização
    if (config && config.diretorio) {
        // Tenta pegar a logo do config, se não tiver usa uma padrão ou vazia
        const logoFile = config.tema && config.tema.logo ? config.tema.logo : 'logo.png';
        const logoUrl = `${config.diretorio}/${logoFile}`;
        
        logoDiv.style.backgroundImage = `url('${logoUrl}')`;
        
        // Pega o nome da pasta para usar como nome da organização (Ex: .../policia -> POLICIA)
        const pathParts = config.diretorio.split('/');
        const folderName = pathParts[pathParts.length - 1] || 'TÁTICO';
        orgNameSpan.textContent = folderName.toUpperCase();
        
        // Se tiver config de tema (cores), você pode aplicar aqui se quiser
        // Mas o CSS moderno já está forçando um estilo padrão bonito.
    }

    // Gera os Cards das Fardas
    // O lua manda: config.cargos = { [1] = "Nome", [2] = "Nome2" }
    // O JS lê isso como um Objeto ou Array dependendo de como o Lua converteu.
    if (config && config.cargos) {
        // Converte para array caso venha como objeto do Lua
        const cargosList = Object.values(config.cargos);
        
        cargosList.forEach(cargoName => {
            if (typeof cargoName === 'string') {
                const card = createCard(cargoName, config.diretorio);
                container.appendChild(card);
            }
        });
    }
}

function createCard(cargoName, path) {
    const div = document.createElement('div');
    div.classList.add('card');

    // Remove underlines para ficar bonito no texto (Ex: ROTA_SOLDADO -> ROTA SOLDADO)
    const displayName = cargoName.replace(/_/g, ' '); 

    div.innerHTML = `
        <div class="card-img-container">
            <div class="card-img" style="background-image: url('${path}/${cargoName}.png');"></div>
        </div>
        <div class="card-info">
            <div class="card-title">${displayName}</div>
            <button class="btn-select" onclick="selectOutfit('${cargoName}')">
                EQUIPAR
            </button>
        </div>
    `;

    return div;
}

// Função chamada pelos botões
function selectOutfit(data) {
    // Envia para o 'client.lua' no callback 'ButtonClickhp'
    // IMPORTANTE: Enviamos JSON.stringify(data) direto porque seu script espera uma string simples
    fetch(`https://${GetParentResourceName()}/ButtonClickhp`, {
        method: "POST",
        body: JSON.stringify(data)
    }).catch(err => console.error('Erro no fetch:', err));
}

// Função para fechar
function closeMenu() {
    fetch(`https://${GetParentResourceName()}/ButtonClickhp`, {
        method: "POST",
        body: JSON.stringify("fechar")
    });
    closeUI();
}

function closeUI() {
    app.style.display = 'none';
    app.classList.remove('fade-in');
    container.innerHTML = '';
}

// Fechar com a tecla ESC
document.onkeyup = function(data) {
    if (data.which == 27) {
        closeMenu();
    }
};