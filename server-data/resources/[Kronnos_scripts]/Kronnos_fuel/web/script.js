/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_fuel: script.js.

==========================================================
*/
const resource = typeof GetParentResourceName === "function"
    ? GetParentResourceName()
    : "Kronnos_fuel";

const state = {
    fuel: 0,
    maxFuel: 100,
    price: 0,
    liters: 10,
    payment: "cash",
    busy: false
};

const elements = {
    panel: document.querySelector(".fuel-wrapper"),
    vehicleStatus: document.querySelector("#vehicleStatus"),
    purchaseSection: document.querySelector("#purchaseSection"),
    fuelFooter: document.querySelector("#fuelFooter"),
    stationName: document.querySelector("#stationName"),
    gaugeCircle: document.querySelector("#gaugeCircle"),
    fuelPercent: document.querySelector("#fuelPercent"),
    currentFuel: document.querySelector("#currentFuel"),
    maxFuel: document.querySelector("#maxFuel"),
    literPrice: document.querySelector("#literPrice"),
    litersInput: document.querySelector("#litersInput"),
    litersRange: document.querySelector("#litersRange"),
    cashBalance: document.querySelector("#cashBalance"),
    bankBalance: document.querySelector("#bankBalance"),
    totalPrice: document.querySelector("#totalPrice"),
    fuelButton: document.querySelector("#fuelButton"),
    feedback: document.querySelector("#feedback"),
    jerryActions: document.querySelector("#jerryActions"),
    jerryBuyPrice: document.querySelector("#jerryBuyPrice"),
    jerryRefillPrice: document.querySelector("#jerryRefillPrice"),
    progressPanel: document.querySelector("#progressPanel"),
    progressLiters: document.querySelector("#progressLiters"),
    progressTarget: document.querySelector("#progressTarget"),
    progressCost: document.querySelector("#progressCost"),
    progressFill: document.querySelector("#progressFill")
};

const money = value => new Intl.NumberFormat("pt-BR").format(Math.max(0, Number(value) || 0));

async function post(endpoint, payload = {}) {
    const response = await fetch(`https://${resource}/${endpoint}`, {
        method: "POST",
        headers: { "Content-Type": "application/json; charset=UTF-8" },
        body: JSON.stringify(payload)
    });
    return response.json().catch(() => ({}));
}

function availableLiters() {
    return Math.max(0, state.maxFuel - state.fuel);
}

function setFeedback(message = "") {
    elements.feedback.textContent = message;
}

function updateAmount(value) {
    const max = Math.max(1, Math.floor(availableLiters() * 2) / 2);
    const rounded = Math.round((Number(value) || 1) * 2) / 2;
    state.liters = Math.min(max, Math.max(1, rounded));
    
    if (elements.litersInput) elements.litersInput.value = state.liters;
    elements.litersRange.max = max;
    elements.litersRange.value = state.liters;
    elements.totalPrice.textContent = money(Math.round(state.liters * state.price));
    elements.fuelButton.disabled = availableLiters() < 1 || state.busy;
    setFeedback();
}

function render(data) {
    state.fuel = Number(data.fuel) || 0;
    state.maxFuel = Number(data.maxFuel) || 100;
    state.price = Number(data.price) || 0;
    state.busy = false;

    const percent = Math.min(100, Math.max(0, (state.fuel / state.maxFuel) * 100));
    elements.stationName.textContent = data.station || "Posto de Combustível";
    
    // Atualiza o Círculo SVG
    if (elements.gaugeCircle) {
        elements.gaugeCircle.setAttribute("stroke-dasharray", `${percent}, 100`);
    }
    
    elements.fuelPercent.textContent = Math.round(percent);
    elements.currentFuel.textContent = state.fuel.toFixed(1);
    elements.maxFuel.textContent = state.maxFuel.toFixed(0);
    elements.literPrice.textContent = money(state.price);
    elements.cashBalance.textContent = money(data.cash);
    elements.bankBalance.textContent = money(data.bank);
    
    const hasVehicle = data.hasVehicle !== false;
    elements.vehicleStatus.style.display = hasVehicle ? "block" : "none";
    elements.purchaseSection.style.display = hasVehicle ? "block" : "none";

    const jerry = data.jerryCan || {};
    elements.jerryActions.style.display = jerry.enabled === false ? "none" : "flex";
    if (elements.jerryBuyPrice) elements.jerryBuyPrice.textContent = `$${money(jerry.purchasePrice)}`;
    if (elements.jerryRefillPrice) elements.jerryRefillPrice.textContent = `$${money(jerry.refillPrice)}`;

    updateAmount(Math.min(10, Math.max(1, availableLiters())));
}

function hideUI() {
    document.body.classList.remove("is-open");
    setTimeout(() => {
        elements.panel.style.display = "none";
    }, 400);
}

document.querySelector("#closeButton").addEventListener("click", () => {
    hideUI();
    post("close");
});

function setPayment(payment) {
    state.payment = payment;
    document.querySelectorAll(".payment-option").forEach(button => {
        button.classList.toggle("active", button.dataset.payment === payment);
    });
}

window.addEventListener("message", event => {
    const data = event.data || {};

    if (data.action === "open") {
        render(data);
        elements.panel.style.display = "flex";
        requestAnimationFrame(() => {
            document.body.classList.add("is-open");
        });
        elements.progressPanel.style.display = "none";
    }

    if (data.action === "close") {
        hideUI();
        elements.progressPanel.style.display = "none";
    }

    if (data.action === "progress") {
        document.body.classList.toggle("is-open", data.visible === true);
        elements.panel.style.display = "none";
        
        if (data.visible) {
            elements.progressPanel.style.display = "block";
            const liters = Number(data.liters) || 0;
            const target = Math.max(0.1, Number(data.target) || 0.1);
            elements.progressLiters.textContent = liters.toFixed(1);
            elements.progressTarget.textContent = target.toFixed(1);
            elements.progressCost.textContent = money(data.cost);
            elements.progressFill.style.width = `${Math.min(100, (liters / target) * 100)}%`;
        } else {
            elements.progressPanel.style.display = "none";
        }
    }
});

// Reseta o display no inicio
document.body.classList.remove("is-open");

document.querySelector("#decreaseButton").addEventListener("click", () => updateAmount(state.liters - 1));
document.querySelector("#increaseButton").addEventListener("click", () => updateAmount(state.liters + 1));
document.querySelector("#fullTankButton").addEventListener("click", () => updateAmount(availableLiters()));
if (elements.litersInput) elements.litersInput.addEventListener("input", event => updateAmount(event.target.value));
elements.litersRange.addEventListener("input", event => updateAmount(event.target.value));

document.querySelectorAll(".quick-values button[data-liters], .quick-values button[data-full]").forEach(button => {
    button.addEventListener("click", () => {
        updateAmount(button.dataset.full ? availableLiters() : button.dataset.liters);
    });
});

document.querySelectorAll(".payment-option").forEach(button => {
    button.addEventListener("click", () => setPayment(button.dataset.payment));
});

elements.fuelButton.addEventListener("click", async () => {
    if (state.busy) return;
    state.busy = true;
    elements.fuelButton.disabled = true;
    setFeedback("Autorizando pagamento...");

    const result = await post("fuel", {
        liters: state.liters,
        payment: state.payment
    });

    if (!result.ok) {
        state.busy = false;
        elements.fuelButton.disabled = false;
        setFeedback(result.message || "Não foi possível iniciar o abastecimento.");
    }
});

document.querySelector("#buyJerryButton")?.addEventListener("click", () => {
    if (state.busy) return;
    state.busy = true;
    post("buyJerryCan", { payment: state.payment }).then(() => {
        state.busy = false;
        close();
    });
});

document.querySelector("#refillJerryButton")?.addEventListener("click", () => {
    if (state.busy) return;
    state.busy = true;
    post("refillJerryCan", { payment: state.payment }).then(() => {
        state.busy = false;
        close();
    });
});
