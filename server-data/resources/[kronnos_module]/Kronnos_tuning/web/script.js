/*
==========================================================
KRONNOS SOLUTIONS | KRONNOSCORE
==========================================================

Desenvolvedor: Kronnos
Empresa: Kronnos Solutions
Projeto: KronnosCore

Descrição: Código-fonte do recurso Kronnos_tuning: script.js.

==========================================================
*/
const resource = typeof GetParentResourceName === "function" ? GetParentResourceName() : "Kronnos_tuning";

const state = {
    visible: false,
    categories: [],
    activeCategory: null,
    selected: new Map(),
    movingWindow: false,
    windowStartX: 0,
    windowStartY: 0,
    windowStartLeft: 0,
    windowStartTop: 0
};

const app = document.getElementById("app");
const topbar = document.querySelector(".topbar");
const categoryList = document.getElementById("categoryList");
const items = document.getElementById("items");
const vehicleName = document.getElementById("vehicleName");
const shopName = document.getElementById("shopName");
const categoryName = document.getElementById("categoryName");
const totalPrice = document.getElementById("totalPrice");
const cameraViews = document.getElementById("cameraViews");
const savingOverlay = document.getElementById("savingOverlay");
let savingTimer = null;
const windowPositionKey = "kronnos:tuning-window-position";

async function post(name, data = {}) {
    const response = await fetch(`https://${resource}/${name}`, {
        method: "POST",
        headers: { "Content-Type": "application/json; charset=UTF-8" },
        body: JSON.stringify(data)
    });

    try {
        return await response.json();
    } catch (_) {
        return {};
    }
}

function money(value) {
    return `$${Number(value || 0).toLocaleString("pt-BR")}`;
}

function optionValue(option) {
    return typeof option.value === "object" ? JSON.stringify(option.value) : String(option.value);
}

function parseOptionValue(raw) {
    if (typeof raw === "string" && (raw.startsWith("[") || raw.startsWith("{"))) {
        try { return JSON.parse(raw); } catch (_) { return raw; }
    }
    if (raw === "true") return true;
    if (raw === "false") return false;
    const number = Number(raw);
    return Number.isNaN(number) ? raw : number;
}

function itemPrice(item, value) {
    if (item.type === "toggle" || item.type === "extra") return value ? Number(item.price || 0) : 0;
    const option = (item.options || []).find((entry) => optionValue(entry) === optionValue({ value }));
    return Number((option && option.price) || item.price || 0);
}

function updateTotal() {
    let total = 0;
    for (const item of state.selected.values()) total += Number(item.price || 0);
    totalPrice.textContent = money(total);
}

function setSelected(item, value) {
    const baseValue = item.value;
    const changed = optionValue({ value: baseValue }) !== optionValue({ value });
    if (!changed) {
        state.selected.delete(item.key);
    } else {
        state.selected.set(item.key, { key: item.key, price: itemPrice(item, value) });
    }
    updateTotal();
}

function renderCategories() {
    categoryList.innerHTML = "";
    state.categories.forEach((category) => {
        const button = document.createElement("button");
        button.className = `category${category.id === state.activeCategory ? " active" : ""}`;
        button.textContent = category.label;
        button.addEventListener("click", () => {
            state.activeCategory = category.id;
            renderCategories();
            renderItems();
        });
        categoryList.appendChild(button);
    });
}

function renderItems() {
    const category = state.categories.find((entry) => entry.id === state.activeCategory);
    categoryName.textContent = category ? category.label : "Tunagem";
    items.innerHTML = "";

    if (!category || !category.items || category.items.length === 0) {
        const empty = document.createElement("div");
        empty.className = "empty";
        empty.textContent = "Nenhuma opcao disponivel para este veiculo nesta categoria.";
        items.appendChild(empty);
        return;
    }

    category.items.forEach((item) => {
        const card = document.createElement("article");
        card.className = "item";

        const head = document.createElement("div");
        head.className = "item-head";
        head.innerHTML = `<span class="item-title">${item.label}</span><span class="item-price">${money(item.price || 0)}</span>`;
        card.appendChild(head);

        if (item.type === "toggle" || item.type === "extra") {
            const row = document.createElement("label");
            row.className = "toggle-row";
            row.innerHTML = `<span>${item.value ? "Ativado" : "Desativado"}</span><span class="switch"><input type="checkbox" ${item.value ? "checked" : ""}><span></span></span>`;
            const input = row.querySelector("input");
            input.addEventListener("change", async () => {
                const value = input.checked;
                row.querySelector("span").textContent = value ? "Ativado" : "Desativado";
                setSelected(item, value);
                await post("preview", { ...item, value });
            });
            card.appendChild(row);
        } else {
            const select = document.createElement("select");
            (item.options || []).forEach((option) => {
                const opt = document.createElement("option");
                opt.value = optionValue(option);
                opt.textContent = option.price ? `${option.label} - ${money(option.price)}` : option.label;
                if (optionValue(option) === optionValue({ value: item.value })) opt.selected = true;
                select.appendChild(opt);
            });

            select.addEventListener("change", async () => {
                const value = parseOptionValue(select.value);
                setSelected(item, value);
                const result = await post("preview", { ...item, value });
                if (result.categories) {
                    state.categories = result.categories;
                    renderCategories();
                    renderItems();
                }
            });
            card.appendChild(select);
        }

        items.appendChild(card);
    });
}

function renderCameraViews(views) {
    cameraViews.innerHTML = "";
    Object.entries(views || {}).forEach(([id, view]) => {
        const button = document.createElement("button");
        button.textContent = view.label || id;
        button.addEventListener("click", () => post("camera", { view: id }));
        cameraViews.appendChild(button);
    });
}

function open(payload) {
    state.visible = true;
    state.categories = payload.categories || [];
    state.activeCategory = state.categories[0] ? state.categories[0].id : null;
    state.selected.clear();
    vehicleName.textContent = payload.vehicleName || "Veiculo";
    shopName.textContent = payload.shopName || "Centro de Tunagem";
    setSaving(false);
    app.classList.remove("hidden");
    renderCameraViews(payload.cameraViews);
    renderCategories();
    renderItems();
    updateTotal();
    requestAnimationFrame(restoreWindowPosition);
}

function close() {
    state.visible = false;
    app.classList.add("hidden");
    setSaving(false);
}

function setSaving(value) {
    savingOverlay.classList.toggle("hidden", !value);
    if (savingTimer) {
        clearTimeout(savingTimer);
        savingTimer = null;
    }
    if (value) {
        savingTimer = setTimeout(() => {
            savingOverlay.classList.add("hidden");
        }, 16000);
    }
}

function clamp(value, min, max) {
    return Math.max(min, Math.min(max, value));
}

function setWindowPosition(left, top, save) {
    const margin = 12;
    const width = app.offsetWidth || 560;
    const height = app.offsetHeight || 520;
    const maxLeft = Math.max(margin, window.innerWidth - width - margin);
    const maxTop = Math.max(margin, window.innerHeight - height - margin);
    const nextLeft = clamp(Math.round(left), margin, maxLeft);
    const nextTop = clamp(Math.round(top), margin, maxTop);

    app.style.left = `${nextLeft}px`;
    app.style.top = `${nextTop}px`;
    app.style.right = "auto";
    app.style.bottom = "auto";

    if (save) {
        try {
            localStorage.setItem(windowPositionKey, JSON.stringify({ left: nextLeft, top: nextTop }));
        } catch (_) {}
    }
}

function restoreWindowPosition() {
    try {
        const saved = JSON.parse(localStorage.getItem(windowPositionKey) || "null");
        if (saved && Number.isFinite(saved.left) && Number.isFinite(saved.top)) {
            setWindowPosition(saved.left, saved.top, false);
            return;
        }
    } catch (_) {}

    setWindowPosition(app.offsetLeft || 34, app.offsetTop || 72, false);
}

document.getElementById("cancelBtn").addEventListener("click", () => post("cancel"));
document.getElementById("resetBtn").addEventListener("click", async () => {
    state.selected.clear();
    updateTotal();
    const result = await post("reset");
    if (result.categories) {
        state.categories = result.categories;
        renderCategories();
        renderItems();
    }
});
document.getElementById("confirmBtn").addEventListener("click", async () => {
    setSaving(true);
    const result = await post("confirm");
    if (!result.ok) setSaving(false);
});

document.querySelectorAll("[data-rotate]").forEach((button) => {
    button.addEventListener("click", () => post("rotate", { delta: Number(button.dataset.rotate) }));
});

document.querySelectorAll("[data-zoom]").forEach((button) => {
    button.addEventListener("click", () => post("zoom", { delta: Number(button.dataset.zoom) }));
});

window.addEventListener("message", (event) => {
    const data = event.data || {};
    if (data.action === "open") open(data);
    if (data.action === "close") close();
    if (data.action === "saving") setSaving(data.value);
});

window.addEventListener("keydown", (event) => {
    if (event.key === "Escape" && state.visible) post("cancel");
});

topbar.addEventListener("mousedown", (event) => {
    if (!state.visible || event.button !== 0) return;
    if (event.target.closest("button, select, input, label, .window-actions")) return;

    const rect = app.getBoundingClientRect();
    state.movingWindow = true;
    state.windowStartX = event.clientX;
    state.windowStartY = event.clientY;
    state.windowStartLeft = rect.left;
    state.windowStartTop = rect.top;
    app.classList.add("moving");
    event.preventDefault();
});

window.addEventListener("mouseup", () => {
    if (!state.movingWindow) return;
    state.movingWindow = false;
    app.classList.remove("moving");
    setWindowPosition(app.offsetLeft, app.offsetTop, true);
});

window.addEventListener("mousemove", (event) => {
    if (!state.movingWindow || !state.visible) return;
    const nextLeft = state.windowStartLeft + (event.clientX - state.windowStartX);
    const nextTop = state.windowStartTop + (event.clientY - state.windowStartY);
    setWindowPosition(nextLeft, nextTop, false);
});

window.addEventListener("wheel", (event) => {
    if (!state.visible) return;
    if (event.target.closest(".items, .category-list, select")) return;
    post("zoom", { delta: event.deltaY > 0 ? 0.35 : -0.35 });
});

post("uiReady");
