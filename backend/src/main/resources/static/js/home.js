let cachedProducts = new Map();

async function initHomePage() {
    try {
        const [categories, purposes, featured] = await Promise.all([
            apiFetch("/api/categories"),
            apiFetch("/api/purposes"),
            apiFetch("/api/products?featured=true")
        ]);

        const catSelect = document.getElementById("category-select");
        categories.forEach(c => {
            const opt = document.createElement("option");
            opt.value = c.categoryId;
            opt.textContent = c.categoryName;
            catSelect.appendChild(opt);
        });

        const purposeSelect = document.getElementById("purpose-select");
        purposes.forEach(p => {
            const opt = document.createElement("option");
            opt.value = p.purposeId;
            opt.textContent = p.purposeName;
            purposeSelect.appendChild(opt);
        });

        renderFeatured(featured);
    } catch (err) {
        document.getElementById("recommend-message").innerHTML =
            `<div class="alert alert-error">${escapeHtml(err.message)}</div>`;
    }
}

function renderFeatured(products) {
    const grid = document.getElementById("featured-grid");
    if (!products.length) {
        grid.innerHTML = `<p>Öne çıkan ürün bulunamadı.</p>`;
        return;
    }

    products.forEach(p => cachedProducts.set(p.productId, p));
    grid.innerHTML = products.map(p => `
        <article class="product-card">
            <div>
                <div class="product-meta">
                    <span class="badge badge-cat">${escapeHtml(p.categoryName)}</span>
                    ${stockBadgeHtml(p.stockQuantity)}
                </div>
                <h3 class="product-title">${escapeHtml(p.productName)}</h3>
                <div class="product-price">${formatPrice(p.price)}</div>
                <p class="product-desc">${escapeHtml(p.description)}</p>
                <ul class="feature-list" style="margin-top:10px;">
                    ${(p.features || []).slice(0, 3).map(f =>
                        `<li>${escapeHtml(f.featureName)}: ${escapeHtml(f.featureValue)}</li>`
                    ).join("")}
                </ul>
            </div>
            <div class="btn-row">
                <button class="btn btn-primary btn-sm" ${p.stockQuantity <= 0 ? "disabled" : ""}
                        onclick="handleAddToCart(${p.productId})">Sepete Ekle</button>
                <a class="btn btn-secondary btn-sm" href="/products.html?id=${p.productId}">İncele</a>
            </div>
        </article>
    `).join("");
}

async function runRecommendation(event) {
    if (event) event.preventDefault();

    const minBudget = document.getElementById("min-budget").value;
    const maxBudget = document.getElementById("max-budget").value;
    const purposeId = document.getElementById("purpose-select").value;
    const categoryId = document.getElementById("category-select").value;
    const msgBox = document.getElementById("recommend-message");

    msgBox.innerHTML = "";

    const params = new URLSearchParams();
    if (minBudget) params.append("minBudget", minBudget);
    if (maxBudget) params.append("maxBudget", maxBudget);
    if (purposeId) params.append("purposeId", purposeId);
    if (categoryId) params.append("categoryId", categoryId);

    try {
        const items = await apiFetch(`/api/recommendations?${params.toString()}`);
        const section = document.getElementById("recommend-section");
        const grid = document.getElementById("recommend-results");
        const countEl = document.getElementById("recommend-count");

        section.style.display = "block";
        countEl.textContent = `${items.length} ürün bulundu`;

        if (!items.length) {
            grid.innerHTML = `<div class="alert alert-warn" style="grid-column:1/-1;">Seçtiğiniz bütçe ve kriterlere uygun stokta ürün bulunamadı. Bütçe aralığını genişletmeyi deneyebilirsiniz.</div>`;
            return;
        }

        items.forEach(item => cachedProducts.set(item.productId, item));

        grid.innerHTML = items.map(item => `
            <article class="product-card">
                <div>
                    <div class="product-meta">
                        <span class="badge badge-cat">${escapeHtml(item.categoryName)}</span>
                        <span class="badge badge-score">%${item.matchScore} Uyum</span>
                    </div>
                    <h3 class="product-title">${escapeHtml(item.productName)}</h3>
                    <div class="product-price">${formatPrice(item.price)}</div>
                    <div style="margin:6px 0;">${stockBadgeHtml(item.stockQuantity)}</div>
                    <div class="reason-box">
                        <strong>Neden önerildi?</strong><br>
                        ${escapeHtml(item.recommendationReason)}
                    </div>
                    <ul class="feature-list" style="margin-top:10px;">
                        ${(item.features || []).slice(0, 4).map(f =>
                            `<li>${escapeHtml(f.featureName)}: ${escapeHtml(f.featureValue)}</li>`
                        ).join("")}
                    </ul>
                </div>
                <div class="btn-row">
                    <button class="btn btn-primary btn-sm" onclick="handleAddToCart(${item.productId})">Sepete Ekle</button>
                    <button class="btn btn-secondary btn-sm" onclick="quickOrder(${item.productId})">Hemen Sipariş Ver</button>
                </div>
            </article>
        `).join("");
    } catch (err) {
        msgBox.innerHTML = `<div class="alert alert-error">${escapeHtml(err.message)}</div>`;
    }
}

function handleAddToCart(productId) {
    const product = cachedProducts.get(productId);
    if (product) {
        addToCart(product, 1);
    }
}

function quickOrder(productId) {
    const product = cachedProducts.get(productId);
    if (product) {
        addToCart(product, 1);
        window.location.href = "/cart.html";
    }
}

document.addEventListener("DOMContentLoaded", () => {
    initHomePage();
    document.getElementById("recommend-form").addEventListener("submit", runRecommendation);

    document.getElementById("reset-btn").addEventListener("click", () => {
        document.getElementById("recommend-form").reset();
        document.getElementById("recommend-section").style.display = "none";
        document.getElementById("recommend-message").innerHTML = "";
    });
});
