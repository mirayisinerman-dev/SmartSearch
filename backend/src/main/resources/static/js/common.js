const CART_KEY = "eticaret_cart_v1";

function formatPrice(value) {
    const num = Number(value || 0);
    return new Intl.NumberFormat("tr-TR", {
        minimumFractionDigits: 2,
        maximumFractionDigits: 2
    }).format(num) + " TL";
}

function formatDate(isoString) {
    if (!isoString) return "-";
    const d = new Date(isoString);
    return new Intl.DateTimeFormat("tr-TR", {
        dateStyle: "medium",
        timeStyle: "short"
    }).format(d);
}

function escapeHtml(str) {
    if (str == null) return "";
    return String(str)
        .replaceAll("&", "&amp;")
        .replaceAll("<", "&lt;")
        .replaceAll(">", "&gt;")
        .replaceAll('"', "&quot;")
        .replaceAll("'", "&#039;");
}

async function apiFetch(url, options = {}) {
    const headers = { ...(options.headers || {}) };
    if (options.body && !headers["Content-Type"]) {
        headers["Content-Type"] = "application/json";
    }
    const response = await fetch(url, { ...options, headers });

    if (response.status === 204) {
        return null;
    }

    const text = await response.text();
    let data = null;
    try {
        data = text ? JSON.parse(text) : null;
    } catch {
        data = null;
    }

    if (!response.ok) {
        const msg = (data && data.error) ? data.error : `İstek başarısız (HTTP ${response.status})`;
        throw new Error(msg);
    }
    return data;
}

function getCart() {
    try {
        const raw = localStorage.getItem(CART_KEY);
        return raw ? JSON.parse(raw) : [];
    } catch {
        return [];
    }
}

function saveCart(items) {
    localStorage.setItem(CART_KEY, JSON.stringify(items));
    updateCartBadge();
}

function addToCart(product, quantity = 1) {
    const cart = getCart();
    const existing = cart.find(item => item.productId === product.productId);
    if (existing) {
        existing.quantity += quantity;
        existing.price = product.price;
        existing.stockQuantity = product.stockQuantity;
    } else {
        cart.push({
            productId: product.productId,
            productName: product.productName,
            brand: product.brand,
            price: product.price,
            stockQuantity: product.stockQuantity,
            quantity
        });
    }
    saveCart(cart);
    showToast(`"${product.productName}" sepete eklendi.`);
}

function updateCartQuantity(productId, newQty) {
    let cart = getCart();
    if (newQty <= 0) {
        cart = cart.filter(i => i.productId !== productId);
    } else {
        const item = cart.find(i => i.productId === productId);
        if (item) item.quantity = newQty;
    }
    saveCart(cart);
}

function removeFromCart(productId) {
    const cart = getCart().filter(i => i.productId !== productId);
    saveCart(cart);
}

function clearCart() {
    localStorage.removeItem(CART_KEY);
    updateCartBadge();
}

function updateCartBadge() {
    const badge = document.getElementById("cart-count");
    if (!badge) return;
    const totalQty = getCart().reduce((sum, i) => sum + i.quantity, 0);
    badge.textContent = totalQty;
}

function stockBadgeHtml(stock) {
    if (stock <= 0) {
        return `<span class="badge badge-stock-out">Tükendi</span>`;
    }
    if (stock <= 5) {
        return `<span class="badge badge-stock-low">Son ${stock} adet</span>`;
    }
    return `<span class="badge badge-stock-ok">Stokta (${stock})</span>`;
}

function showToast(message) {
    let el = document.getElementById("app-toast");
    if (!el) {
        el = document.createElement("div");
        el.id = "app-toast";
        el.className = "toast";
        document.body.appendChild(el);
    }
    el.textContent = message;
    el.classList.add("show");
    clearTimeout(el._timer);
    el._timer = setTimeout(() => el.classList.remove("show"), 2600);
}

document.addEventListener("DOMContentLoaded", updateCartBadge);
