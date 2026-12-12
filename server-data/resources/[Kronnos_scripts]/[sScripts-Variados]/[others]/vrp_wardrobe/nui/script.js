document.addEventListener('DOMContentLoaded', function() {
    // Elementos DOM
    const container = document.getElementById('container');
    const closeBtn = document.getElementById('close-btn');
    const uniformsList = document.getElementById('uniforms-list');
    const removeUniformBtn = document.getElementById('remove-uniform');
    
    // Função para mostrar o menu
    function showMenu(uniformes) {
        container.classList.remove('hidden');
        renderUniformes(uniformes);
    }
    
    // Função para esconder o menu
    function hideMenu() {
        container.classList.add('hidden');
        fetch('https://vrp_wardrobe/fecharMenu', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({})
        });
    }
    
    // Função para renderizar os uniformes
    function renderUniformes(uniformes) {
        uniformsList.innerHTML = '';
        
        if (uniformes.length === 0) {
            const noUniformsMsg = document.createElement('div');
            noUniformsMsg.className = 'no-uniforms-msg';
            noUniformsMsg.textContent = 'Nenhum uniforme disponível para você.';
            uniformsList.appendChild(noUniformsMsg);
            return;
        }
        
        uniformes.forEach((uniforme, index) => {
            const uniformeEl = document.createElement('div');
            uniformeEl.className = 'uniform-item fade-in';
            uniformeEl.style.animationDelay = `${index * 0.05}s`;
            
            // Ícone baseado no grupo
            let iconSvg = '';
            
            if (uniforme.grupo.includes('POLICIA')) {
                iconSvg = `<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M3.85 8.62a4 4 0 0 1 4.78-4.77 4 4 0 0 1 6.74 0 4 4 0 0 1 4.78 4.78 4 4 0 0 1 0 6.74 4 4 0 0 1-4.77 4.78 4 4 0 0 1-6.75 0 4 4 0 0 1-4.78-4.77 4 4 0 0 1 0-6.76Z"></path>
                    <path d="M12 12h.01"></path>
                </svg>`;
            } else if (uniforme.grupo === 'BOMBEIRO') {
                iconSvg = `<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M8.5 14.5A2.5 2.5 0 0 0 11 12c0-1.38-.5-2-1-3-1.072-2.143-.224-4.054 2-6 .5 2.5 2 4.9 4 6.5 2 1.6 3 3.5 3 5.5a7 7 0 1 1-14 0c0-1.153.433-2.294 1-3a2.5 2.5 0 0 0 2.5 2.5z"></path>
                </svg>`;
            } else if (uniforme.grupo === 'HOSPITAL') {
                iconSvg = `<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M8 3v3a2 2 0 0 1-2 2H3"></path>
                    <path d="M16 3v3a2 2 0 0 0 2 2h3"></path>
                    <path d="M8 21v-3a2 2 0 0 0-2-2H3"></path>
                    <path d="M16 21v-3a2 2 0 0 1 2-2h3"></path>
                    <path d="M12 8v8"></path>
                    <path d="M8 12h8"></path>
                </svg>`;
            } else {
                iconSvg = `<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M20.38 3.46 16 2a4 4 0 0 1-8 0L3.62 3.46a2 2 0 0 0-1.34 2.23l.58 3.47a1 1 0 0 0 .99.84H6v10c0 1.1.9 2 2 2h8a2 2 0 0 0 2-2V10h2.15a1 1 0 0 0 .99-.84l.58-3.47a2 2 0 0 0-1.34-2.23z"></path>
                </svg>`;
            }
            
            uniformeEl.innerHTML = `
                <div class="uniform-icon">
                    ${iconSvg}
                </div>
                <div class="uniform-name">${uniforme.nome}</div>
                <div class="uniform-group">${uniforme.grupo}</div>
            `;
            
            // Adicionar evento de clique
            uniformeEl.addEventListener('click', function() {
                aplicarUniforme(uniforme.id);
                hideMenu();
            });
            
            uniformsList.appendChild(uniformeEl);
        });
    }
    
    // Função para aplicar o uniforme
    function aplicarUniforme(uniformeId) {
        fetch('https://vrp_wardrobe/aplicarUniforme', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({
                uniforme: uniformeId
            })
        });
    }
    
    // Função para remover o uniforme
    function removerUniforme() {
        fetch('https://vrp_wardrobe/removerUniforme', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({})
        });
        hideMenu();
    }
    
    // Event Listeners
    closeBtn.addEventListener('click', hideMenu);
    removeUniformBtn.addEventListener('click', removerUniforme);
    
    // Listener para mensagens do jogo
    window.addEventListener('message', function(event) {
        const data = event.data;
        
        if (data.action === 'showMenu') {
            showMenu(data.uniformes);
        }
    });
    
    // Fechar menu com ESC
    document.addEventListener('keyup', function(event) {
        if (event.key === 'Escape' && !container.classList.contains('hidden')) {
            hideMenu();
        }
    });
});