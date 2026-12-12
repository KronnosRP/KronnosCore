/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_inventory: script.js.

==========================================================
*/
const mySlots = 50;
const inSlots = 150;
let shiftPressed = false;

const isValidText = (value) => {
    return value !== undefined && value !== null && String(value).trim() !== "";
};

$(document).ready(function () {
    window.addEventListener("message", function (event) {
        switch (event.data.action) {
            case "hideMenu":
                $("body").fadeOut(200);
                break;

            case "showMenu":
                currentMode = "mochila";
                updateMochila();
                $("body").fadeIn(200);
                $(".amount").val(""); 
                break;

            case "updateMochila":
                updateMochila();
                break;

            case "showVehicles":
                currentMode = "vehicles";
                updateMochila();
                $("body").fadeIn(200);
                break;
            case "showOrgChest":
                currentMode = "orgChest";
                updateMochila();
                $("body").fadeIn(200);
                break;
            case "showChestHouse":
                currentMode = "chestHouse";
                updateMochila();
                $("body").fadeIn(200);
                break;
            case "showStore":
                currentMode = "store";
                updateMochila();
                $("body").fadeIn(200);
                break;
            case "showRevistar":
                currentMode = "revistar";
                updateMochila();
                $("body").fadeIn(200);
                break;
        }
    });

    document.onkeydown = data => {
        if (data.key === "Shift") shiftPressed = true;
        if (data.key === "Escape") $.post("http://Kronnos_inventory/invClose");
    };

    document.onkeyup = data => {
        if (data.key === "Shift") shiftPressed = false;
    };
});

let currentMode = "mochila";

const updateMochila = () => {
    let endpoint = "requestMochila";
    if (currentMode === "vehicles") endpoint = "requestVehicle";
    else if (currentMode === "orgChest") endpoint = "requestOrgChest";
    else if (currentMode === "chestHouse") endpoint = "requestChestHouse";
    else if (currentMode === "store") endpoint = "requestStore";
    else if (currentMode === "revistar") endpoint = "requestRevistar";

    $.post(`http://Kronnos_inventory/${endpoint}`, JSON.stringify({}), (data) => {
        $(".invLeft").empty();
        $(".invRight").empty();

        // Dados do Jogador Dinâmicos
        if (data.infos) {
            const infos = Array.isArray(data.infos) ? data.infos : Object.values(data.infos);
            const playerName = infos.find((info) => isValidText(info) && isNaN(Number(info)));
            const playerId = infos.find((info) => isValidText(info) && !isNaN(Number(info)));

            $("#playerName").text(isValidText(playerName) ? playerName : "Mochila");
            $("#playerId").text(isValidText(playerId) ? "#" + playerId : "");
        }

        // Atualizar Peso Principal
        const pesoPercent = (data.peso / data.maxpeso) * 100;
        $(".left .weight_info").text(`${data.peso.toFixed(2)} / ${data.maxpeso.toFixed(2)} kg`);
        $(".progress-weight").css("width", `${Math.min(pesoPercent, 100)}%`);

        // Atualizar Título Secundário se existir
        if (data.peso2 !== undefined) {
            $("#invRightTitle").text("Bau");
            $("#invpeso").text("Compartimento");
            $(".secondary-weight").addClass("has-weight");
            const maxPeso2 = data.maxpeso2 || data.maxPeso2 || data.maxpeso || 1;
            const pesoPercent2 = (data.peso2 / maxPeso2) * 100;
            $(".secondary-weight-info").text(`${data.peso2.toFixed(2)} / ${maxPeso2.toFixed(2)} kg`);
            $(".secondary-progress-weight").css("width", `${Math.min(pesoPercent2, 100)}%`);
        } else {
            $("#invRightTitle").text("Proximidade");
            $("#invpeso").text("Chao");
            $(".secondary-weight").removeClass("has-weight");
            $(".secondary-progress-weight").css("width", "0%");
        }

        // Renderizar Inventário Principal
        for (let x = 1; x <= mySlots; x++) {
            const slot = x.toString();
            const item = data.inventario[slot];
            
            // Adiciona numeração da Hotbar nos slots de 1 a 5
            const hotbarClass = x <= 5 ? " hotbar-slot" : "";
            const hotbarData = x <= 5 ? ` data-hotbar="${x}"` : "";

            if (item) {
                $(".invLeft").append(`
                    <div class="item populated${hotbarClass}"${hotbarData} style="background-image: url('http://localhost/inventario/${item.key}.png');" 
                         data-item-key="${item.key}" data-name-key="${item.name}" data-amount="${item.amount}" data-peso="${item.peso}" data-slot="${slot}">
                        <div class="item_name">${item.name}</div>
                        <div class="item_amount">x${item.amount}</div>
                        <div class="item_weight">${Number(item.peso || 0).toFixed(2)}kg</div>
                    </div>
                `);
            } else {
                $(".invLeft").append(`<div class="item empty${hotbarClass}"${hotbarData} data-slot="${slot}"></div>`);
            }
        }

        // Renderizar Inventário Secundário
        const secondaryItems = data.inventario2 || data.drop || [];
        if (Array.isArray(secondaryItems)) {
            secondaryItems.sort((a, b) => (a.name > b.name ? 1 : -1));
        }

        for (let x = 1; x <= inSlots; x++) {
            const slot = x.toString();
            const item = data.inventario2 ? data.inventario2[slot] : secondaryItems[x - 1];

            if (item) {
                $(".invRight").append(`
                    <div class="item populated" style="background-image: url('http://localhost/inventario/${item.key}.png');" 
                         data-item-key="${item.key}" data-name-key="${item.name}" data-id="${item.id}" data-grid="${item.grid}" 
                         data-amount="${item.amount}" data-peso="${item.peso}" data-slot="${slot}">
                        <div class="item_name">${item.name}</div>
                        <div class="item_amount">x${item.amount}</div>
                        <div class="item_weight">${Number(item.peso || 0).toFixed(2)}kg</div>
                    </div>
                `);
            } else {
                $(".invRight").append(`<div class="item empty" data-slot="${slot}"></div>`);
            }
        }
        setupDragDrop();
    });
};

const setupDragDrop = () => {
    $(".populated").draggable({
        helper: "clone",
        appendTo: "body",
        zIndex: 99999,
        revert: "invalid",
        scroll: false,
        containment: "window",
        distance: 5,
        opacity: 0.9,
        start: function(event, ui) {
            $(this).addClass("active-drag");
            $(ui.helper).css({
                width: $(this).width(),
                height: $(this).height()
            });
        },
        stop: function(event, ui) {
            $(this).removeClass("active-drag");
        }
    });

    // Mover entre slots
    $(".item").droppable({
        hoverClass: "hoverControl",
        drop: function (event, ui) {
            const origin = ui.draggable.parent().hasClass("invLeft") ? "invLeft" : "invRight";
            const target = $(this).parent().hasClass("invLeft") ? "invLeft" : "invRight";
            
            const itemData = {
                key: ui.draggable.data("item-key"),
                slot: ui.draggable.data("slot"),
                amount: parseInt(ui.draggable.data("amount")),
                id: ui.draggable.data("id"),
                grid: ui.draggable.data("grid")
            };

            const targetSlot = $(this).data("slot");
            let moveAmount = parseInt($(".amount").val());

            if (isNaN(moveAmount) || moveAmount <= 0 || moveAmount > itemData.amount || shiftPressed) {
                moveAmount = itemData.amount;
            }

            if (origin === "invLeft" && target === "invLeft") {
                $.post("http://Kronnos_inventory/updateSlot", JSON.stringify({ item: itemData.key, slot: itemData.slot, amount: moveAmount, target: targetSlot }));
            } else if (origin === "invRight" && target === "invLeft") {
                if (currentMode === "mochila") $.post("http://Kronnos_inventory/pickupItem", JSON.stringify({ id: itemData.id, grid: itemData.grid, target: targetSlot, amount: moveAmount }));
                else if (currentMode === "vehicles") $.post("http://Kronnos_inventory/takeVehicle", JSON.stringify({ item: itemData.key, slot: itemData.slot, amount: moveAmount, target: targetSlot }));
                else if (currentMode === "orgChest") $.post("http://Kronnos_inventory/takeOrgChest", JSON.stringify({ item: itemData.key, slot: itemData.slot, amount: moveAmount, target: targetSlot }));
                else if (currentMode === "chestHouse") $.post("http://Kronnos_inventory/takeChestHouse", JSON.stringify({ item: itemData.key, slot: itemData.slot, amount: moveAmount, target: targetSlot }));
                else if (currentMode === "store") $.post("http://Kronnos_inventory/buyStore", JSON.stringify({ item: itemData.key, slot: itemData.slot, amount: moveAmount, target: targetSlot }));
                else if (currentMode === "revistar") $.post("http://Kronnos_inventory/takeRevistar", JSON.stringify({ item: itemData.key, slot: itemData.slot, amount: moveAmount, target: targetSlot }));
            } else if (origin === "invLeft" && target === "invRight") {
                if (currentMode === "mochila") $.post("http://Kronnos_inventory/dropItem", JSON.stringify({ item: itemData.key, slot: itemData.slot, amount: moveAmount }));
                else if (currentMode === "vehicles") $.post("http://Kronnos_inventory/storeVehicle", JSON.stringify({ item: itemData.key, slot: itemData.slot, amount: moveAmount, target: targetSlot }));
                else if (currentMode === "orgChest") $.post("http://Kronnos_inventory/storeOrgChest", JSON.stringify({ item: itemData.key, slot: itemData.slot, amount: moveAmount, target: targetSlot }));
                else if (currentMode === "chestHouse") $.post("http://Kronnos_inventory/storeChestHouse", JSON.stringify({ item: itemData.key, slot: itemData.slot, amount: moveAmount, target: targetSlot }));
                else if (currentMode === "store") $.post("http://Kronnos_inventory/sellStore", JSON.stringify({ item: itemData.key, slot: itemData.slot, amount: moveAmount, target: targetSlot }));
                else if (currentMode === "revistar") $.post("http://Kronnos_inventory/storeRevistar", JSON.stringify({ item: itemData.key, slot: itemData.slot, amount: moveAmount, target: targetSlot }));
            }
            updateMochila();
        }
    });

    // Arrastar para os Botões de Ação
    $(".btn-action").droppable({
        hoverClass: "btn-hover",
        drop: function(event, ui) {
            const itemData = {
                key: ui.draggable.data("item-key"),
                slot: ui.draggable.data("slot"),
                amount: parseInt(ui.draggable.data("amount"))
            };
            
            let moveAmount = parseInt($(".amount").val());
            
            if ($(this).hasClass("use")) {
                $.post("http://Kronnos_inventory/useItem", JSON.stringify({ item: itemData.key, slot: itemData.slot, amount: (isNaN(moveAmount) || moveAmount <= 0) ? 1 : moveAmount }));
            } else if ($(this).hasClass("send")) {
                $.post("http://Kronnos_inventory/sendItem", JSON.stringify({ item: itemData.key, slot: itemData.slot, amount: (isNaN(moveAmount) || moveAmount <= 0) ? 1 : moveAmount }));
            } else if ($(this).hasClass("drop")) {
                $.post("http://Kronnos_inventory/dropItem", JSON.stringify({ item: itemData.key, slot: itemData.slot, amount: (isNaN(moveAmount) || moveAmount <= 0) ? itemData.amount : moveAmount }));
            }
            updateMochila();
        }
    });
};

// Botões de Ação na barra inferior (Clique normal)
$(".use").click(() => {
    const item = $(".item.selected");
    if (item.length && item.hasClass("populated")) {
        const amount = parseInt($(".amount").val());
        $.post("http://Kronnos_inventory/useItem", JSON.stringify({
            item: item.data("item-key"),
            slot: item.data("slot"),
            amount: (isNaN(amount) || amount <= 0) ? 1 : amount
        }));
        updateMochila();
    }
});

$(".send").click(() => {
    const item = $(".item.selected");
    if (item.length && item.hasClass("populated")) {
        const amount = parseInt($(".amount").val());
        $.post("http://Kronnos_inventory/sendItem", JSON.stringify({
            item: item.data("item-key"),
            slot: item.data("slot"),
            amount: (isNaN(amount) || amount <= 0) ? 1 : amount
        }));
        updateMochila();
    }
});

$(".drop").click(() => {
    const item = $(".item.selected");
    if (item.length && item.hasClass("populated")) {
        const amount = parseInt($(".amount").val());
        $.post("http://Kronnos_inventory/dropItem", JSON.stringify({
            item: item.data("item-key"),
            slot: item.data("slot"),
            amount: (isNaN(amount) || amount <= 0) ? parseInt(item.data("amount")) : amount
        }));
        updateMochila();
    }
});

// Seleção de Item para Ações
$(document).on("click", ".item.populated", function() {
    $(".item").removeClass("selected");
    $(this).addClass("selected");
});
