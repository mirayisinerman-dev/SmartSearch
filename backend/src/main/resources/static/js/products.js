let productMap = new Map();

async function initProductsPage() {
    try {
        const categories = await apiFetch("/api/categories");
        const select = document.getElementById("cat-filter");
        categories.forEach(c => {
            const opt = document.createElement("option");
            opt.value = c.categoryId;
            opt.textContent = c.categoryName;
            select.appendChild(opt);
        });

        await loadProducts();

        const urlParams = new URLSearchParams(window.location.search);
        const directId = urlParams.get("id");
        if (directId) {
            openProductDetail(Number(directId));
        }
    } catch (err) {
        document.getElementById("catalog-message").innerHTML =
            `<div class="alert alert-error">${escapeHtml(err.message)}</div>`;
    }
}

async function loadProducts(event) {
    if (event) event.preventDefault();
    const params = new URLSearchParams();
    const search = document.getElementById("search-input").value.trim();
    const categoryId = document.getElementById("cat-filter").value;
    const minPrice = document.getElementById("min-price").value;
    const maxPrice = document.getElementById("max-price").value;
    const sort = document.getElementById("sort-select").value;

    if (search) params.append("search", search);
    if (categoryId) params.append("categoryId", categoryId);
    if (minPrice) params.append("minPrice", minPrice);
    if (maxPrice) params.append("maxPrice", maxPrice);
    if (sort) params.append("sort", sort);

    const grid = document.getElementById("products-grid");
    const msg = document.getElementById("catalog-message");
    msg.innerHTML = "";

    try {
        const products = await apiFetch(`/api/products?${params.toString()}`);
        document.getElementById("product-count").textContent = `${products.length} ürün listeleniyor`;

        if (!products.length) {
            grid.innerHTML = `<div class="alert alert-warn" style="grid-column:1/-1;">Kriterlere uygun ürün bulunamadı.</div>`;
            return;
        }

        productMap.clear();
        products.forEach(p => productMap.set(p.productId, p));

        grid.innerHTML = products.map(p => `
            <article class="product-card">
                <div>
                    <div class="product-meta">
                        <span class="badge badge-cat">${escapeHtml(p.categoryName)}</span>
                        ${stockBadgeHtml(p.stockQuantity)}
                    </div>
                    <h3 class="product-title">${escapeHtml(p.productName)}</h3>
                    <div style="font-size:0.84rem; color:#6b7280;">${escapeHtml(p.brand)}</div>
                    <div class="product-price" style="margin:6px 0;">${formatPrice(p.price)}</div>
                    <p class="product-desc">${escapeHtml(p.description)}</p>
                </div>
                <div class="btn-row">
                    <button class="btn btn-primary btn-sm" ${p.stockQuantity <= 0 ? "disabled" : ""}
                            onclick="addProduct(${p.productId})">Sepete Ekle</button>
                    <button class="btn btn-secondary btn-sm" onclick="openProductDetail(${p.productId})">Detaylar</button>
                </div>
            </article>
        `).join("");
    } catch (err) {
        msg.innerHTML = `<div class="alert alert-error">${escapeHtml(err.message)}</div>`;
    }
}

function addProduct(productId) {
    const p = productMap.get(productId);
    if (p) addToCart(p, 1);
}

async function openProductDetail(productId) {
    try {
        const p = await apiFetch(`/api/products/${productId}`);
        productMap.set(p.productId, p);

        document.getElementById("modal-cat").textContent = `${p.categoryName} · ${p.brand}`;
        document.getElementById("modal-title").textContent = p.productName;

        const featuresRows = (p.features || []).length
            ? `<table>
                <thead><tr><th>Özellik</th><th>Değer</th></tr></thead>
                <tbody>
                    ${p.features.map(f => `<tr><td>${escapeHtml(f.featureName)}</td><td>${escapeHtml(f.featureValue)}</td></tr>`).join("")}
                </tbody>
               </table>`
            : `<p style="color:#6b7280;">Teknik özellik kaydı bulunmuyor.</p>`;

        document.getElementById("modal-body").innerHTML = `
            <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px;">
                <span class="product-price">${formatPrice(p.price)}</span>
                ${stockBadgeHtml(p.stockQuantity)}
            </div>
            <p>${escapeHtml(p.description)}</p>
            <h4 style="margin:16px 0 8px;">Teknik Özellikler</h4>
            ${featuresRows}
            <div class="btn-row" style="margin-top:18px;">
                <button class="btn btn-primary" ${p.stockQuantity <= 0 ? "disabled" : ""}
                        onclick="addProduct(${p.productId}); closeDetailModal();">Sepete Ekle</button>
                <button class="btn btn-secondary" ${p.stockQuantity <= 0 ? "disabled" : ""}
                        onclick="addProduct(${p.productId}); window.location.href='/cart.html';">Doğrudan Sipariş Ver</button>
            </div>
        `;

        document.getElementById("detail-modal").classList.add("open");
    } catch (err) {
        showToast(err.message);
    }
}

function closeDetailModal() {
    document.getElementById("detail-modal").classList.remove("open");
}

document.addEventListener("DOMContentLoaded", () => {
    initProductsPage();
    document.getElementById("filter-form").addEventListener("submit", loadProducts);
    document.getElementById("clear-filter-btn").addEventListener("click", () => {
        document.getElementById("filter-form").reset();
        loadProducts();
    });
    document.getElementById("detail-modal").addEventListener("click", (e) => {
        if (e.target.id === "detail-modal") closeDetailModal();
    });
});
