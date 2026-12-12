/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso ks_drugs: script.js.

==========================================================
*/
/* Script JS para ks_drugs
    Atualizado para buscar imagens externas
*/

const resourceName = 'ks_drugs'; // SE MUDAR O NOME DA PASTA, MUDE AQUI TAMBÉM
const imagePath = 'http://localhost/inventario/'; // Caminho das imagens

$(document).ready(function() {
    window.addEventListener('message', function(event) {
        let data = event.data;

        if (data.action === "open") {
            $('#app').fadeIn(200).css('display', 'flex');
            renderDrugs(data.drugs);
        } 
        else if (data.action === "close") {
            $('#app').fadeOut(200);
        }
    });
});

function renderDrugs(drugs) {
    const container = document.getElementById('drugs-list');
    container.innerHTML = ''; // Limpa a lista anterior

    // Loop pelas drogas enviadas pelo Lua
    for (const [key, drug] of Object.entries(drugs)) {
        
        // Monta a lista de ingredientes (HTML)
        let ingHtml = '';
        if (drug.ingredients) {
            drug.ingredients.forEach(ing => {
                ingHtml += `
                    <div class="ing-item">
                        <span>${ing.item}</span> <span>x${ing.amount}</span> </div>
                `;
            });
        }

        // Define a URL da imagem (Ex: http://localhost/inventario/cocaina.png)
        // Se drug.image for "cocaina.png", o link final será correto.
        const imageUrl = imagePath + drug.image;

        // Cria o elemento do card
        const card = document.createElement('div');
        card.className = 'drug-card';
        
        // Monta o HTML interno do card
        // O evento 'onerror' substitui a imagem caso ela não exista na pasta do inventário
        card.innerHTML = `
            <img src="${imageUrl}" class="drug-icon" onerror="this.src='${imagePath}default.png'">
            
            <div class="drug-title">${drug.label}</div>
            <div class="drug-desc">${drug.description}</div>
            
            <div class="ingredients-list">
                ${ingHtml}
            </div>
            
            <button class="btn-craft" onclick="craft('${key}')">PRODUZIR</button>
        `;

        container.appendChild(card);
    }
}

// Envia o pedido de craft para o LUA
function craft(drugId) {
    $.post(`https://${resourceName}/craft`, JSON.stringify({ drugId: drugId }));
}

// Fecha o menu ao pressionar ESC
window.addEventListener('keydown', function(event) {
    // Verifica se a tecla é ESC (Código 27 ou "Escape")
    if (event.key === "Escape" || event.which === 27) {
        // Envia o comando para o LUA fechar
        $.post(`https://${resourceName}/close`, JSON.stringify({}));
        
        // Esconde a tela imediatamente para dar feedback visual rápido
        $('#app').fadeOut(200);
    }
});