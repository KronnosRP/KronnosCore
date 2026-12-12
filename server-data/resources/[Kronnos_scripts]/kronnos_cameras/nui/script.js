/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso kronnos_cameras: script.js.

==========================================================
*/
let selectedCamId = null;
let selectedCamName = "";
let isAdmin = false;
let clockInterval = null;

window.addEventListener('message', function(event) {
    let item = event.data;

    if (item.action === 'open') {
        document.body.style.display = 'flex';
        document.getElementById('main-ui').style.display = 'flex';
        document.getElementById('camera-overlay').style.display = 'none';
        
        isAdmin = item.isAdmin;
        if(!isAdmin) document.getElementById('admin-controls').style.display = 'none';
        
        document.getElementById('preview-placeholder').style.display = 'flex';
        document.getElementById('preview-active').style.display = 'none';
        
        renderList(item.cameras);
    } 
    else if (item.action === 'updateList') {
        renderList(item.cameras);
    }
    else if (item.action === 'close') {
        // Recebeu ordem de fechar total (vem do ESC ou do botão fechar)
        document.body.style.display = 'none';
        stopClock();
    }
});

function renderList(cameras) {
    const list = document.getElementById('cam-list');
    list.innerHTML = '';
    if(!cameras) return;

    cameras.forEach(cam => {
        let activeClass = selectedCamId === cam.id ? 'active' : '';
        let deleteBtn = isAdmin ? `<i class="fa-solid fa-trash btn-trash" onclick="deleteCam(${cam.id}, event)"></i>` : '';

        list.innerHTML += `
            <div class="cam-item ${activeClass}" onclick="selectCam(${cam.id}, '${cam.name}', this)">
                <div><i class="fa-solid fa-video"></i> ${cam.name}</div>
                ${deleteBtn}
            </div>
        `;
    });
}

function selectCam(id, name, element) {
    selectedCamId = id;
    selectedCamName = name;
    
    document.querySelectorAll('.cam-item').forEach(el => el.classList.remove('active'));
    element.classList.add('active');

    document.getElementById('preview-placeholder').style.display = 'none';
    document.getElementById('preview-active').style.display = 'flex';
    document.getElementById('selected-cam-name').innerText = name;
}

function createCam() {
    const name = document.getElementById('new-cam-name').value;
    if (!name) return;
    fetch(`https://${GetParentResourceName()}/create`, { method: 'POST', body: JSON.stringify({ name: name }) });
    document.getElementById('new-cam-name').value = '';
}

function deleteCam(id, event) {
    event.stopPropagation();
    fetch(`https://${GetParentResourceName()}/delete`, { method: 'POST', body: JSON.stringify({ id: id }) });
}

function viewCam() {
    if (!selectedCamId) return;

    document.getElementById('main-ui').style.display = 'none';
    document.getElementById('camera-overlay').style.display = 'block';
    
    document.getElementById('overlay-cam-name').innerText = selectedCamName;
    startClock();

    fetch(`https://${GetParentResourceName()}/view`, { method: 'POST', body: JSON.stringify({ id: selectedCamId }) });
}

function closeUI() {
    document.body.style.display = 'none';
    fetch(`https://${GetParentResourceName()}/close`, { method: 'POST' });
}

function startClock() {
    if(clockInterval) clearInterval(clockInterval);
    const timeEl = document.getElementById('overlay-time');
    function update() {
        const now = new Date();
        timeEl.innerText = now.toLocaleDateString() + " " + now.toLocaleTimeString();
    }
    update();
    clockInterval = setInterval(update, 1000);
}

function stopClock() {
    if(clockInterval) clearInterval(clockInterval);
}


window.addEventListener('keydown', function(event) {
    if (event.key === 'Escape' || event.keyCode === 27) {
        closeUI();
    }
});