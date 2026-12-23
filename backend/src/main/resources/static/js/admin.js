let adminProducts = [];

async function initAdminPage() {
    const statusBox = document.getElementById("admin-status-box");
    const workspace = document.getElementById("admin-workspace");

    try {
        const status = await apiFetch("/api/admin/status");
        if (!status.enabled) {
            statusBox.innerHTML = `<div class="alert alert-warn"><strong>Erişim Kapalı:</strong> ${escapeHtml(status.message)}</div>`;
            workspace.style.display = "none";
            return;
        }

        statusBox.innerHTML = "";
        workspace.style.display = "block";

        await loadCategories();
        await Promise.all([loadAdminProducts(), loadAdminOrders()]);
    } catch (err) {
        statusBox.innerHTML = `<div class="alert alert-error">${escapeHtml(err.message)}</div>`;
    }
}

async function loadCategories() {
    const categories = await apiFetch("/api/categories");
    const select = document.getElementById("admin-category");
    select.innerHTML = categories.map(c =>
        `<option value="${c.categoryId}">${escapeHtml(c.categoryName)}</option>`
    ).join("");
}

async function loadAdminProducts() {
    const wrap = document.getElementById("admin-products-table");
    adminProducts = await apiFetch("/api/products");

    wrap.innerHTML = `
        <div class="table-wrap">
            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Ürün Adı</th>
                        <th>Kategori</th>
                        <th>Marka</th>
                        <th class="text-right">Fiyat</th>
                        <th class="text-right">Stok</th>
                        <th class="text-right">İşlemler</th>
                    </tr>
                </thead>
                <tbody>
                    ${adminProducts.map(p => `
                        <tr>
                            <td>${p.productId}</td>
                            <td><strong>${escapeHtml(p.productName)}</strong></td>
                            <td>${escapeHtml(p.categoryName)}</td>
                            <td>${escapeHtml(p.brand)}</td>
                            <td class="text-right">${formatPrice(p.price)}</td>
                            <td class="text-right">${p.stockQuantity}</td>
                            <td class="text-right">
                                <button type="button" class="btn btn-secondary btn-sm" onclick="startEdit(${p.productId})">Düzenle</button>
                                <button type="button" class="btn btn-danger btn-sm" onclick="deleteProduct(${p.productId})">Sil</button>
                            </td>
                        </tr>
                    `).join("")}
                </tbody>
            </table>
        </div>
    `;
}

async function loadAdminOrders() {
    const wrap = document.getElementById("admin-orders-table");
    const orders = await apiFetch("/api/admin/orders");

    if (!orders.length) {
        wrap.innerHTML = `<p>Henüz sipariş bulunmuyor.</p>`;
        return;
    }

    wrap.innerHTML = `
        <div class="table-wrap">
            <table>
                <thead>
                    <tr>
                        <th>Sipariş No</th>
                        <th>Müşteri</th>
                        <th>E-posta</th>
                        <th>Tarih</th>
                        <th>Durum</th>
                        <th class="text-right">Toplam</th>
                    </tr>
                </thead>
                <tbody>
                    ${orders.map(o => `
                        <tr>
                            <td><strong>${escapeHtml(o.orderNumber)}</strong></td>
                            <td>${escapeHtml(o.customerName)}</td>
                            <td>${escapeHtml(o.customerEmail)}</td>
                            <td>${formatDate(o.orderDate)}</td>
                            <td><span class="badge badge-cat">${escapeHtml(o.status)}</span></td>
                            <td class="text-right"><strong>${formatPrice(o.totalAmount)}</strong></td>
                        </tr>
                    `).join("")}
                </tbody>
            </table>
        </div>
    `;
}

function startEdit(productId) {
    const p = adminProducts.find(item => item.productId === productId);
    if (!p) return;

    document.getElementById("edit-product-id").value = p.productId;
    document.getElementById("admin-category").value = p.categoryId;
    document.getElementById("admin-name").value = p.productName;
    document.getElementById("admin-brand").value = p.brand;
    document.getElementById("admin-price").value = p.price;
    document.getElementById("admin-stock").value = p.stockQuantity;
    document.getElementById("admin-featured").value = String(Boolean(p.featured));
    document.getElementById("admin-desc").value = p.description || "";

    document.getElementById("form-title").textContent = `Ürün Güncelle (#${p.productId})`;
    document.getElementById("save-product-btn").textContent = "Değişiklikleri Kaydet";
    document.getElementById("cancel-edit-btn").style.display = "inline-flex";
    window.scrollTo({ top: 0, behavior: "smooth" });
}

function resetProductForm() {
    document.getElementById("product-form").reset();
    document.getElementById("edit-product-id").value = "";
    document.getElementById("form-title").textContent = "Yeni Ürün Ekle";
    document.getElementById("save-product-btn").textContent = "Ürünü Kaydet";
    document.getElementById("cancel-edit-btn").style.display = "none";
}

async function saveProduct(event) {
    event.preventDefault();
    const msg = document.getElementById("admin-form-message");
    msg.innerHTML = "";

    const editId = document.getElementById("edit-product-id").value;
    const payload = {
        categoryId: Number(document.getElementById("admin-category").value),
        productName: document.getElementById("admin-name").value.trim(),
        brand: document.getElementById("admin-brand").value.trim(),
        price: Number(document.getElementById("admin-price").value),
        stockQuantity: Number(document.getElementById("admin-stock").value),
        featured: document.getElementById("admin-featured").value === "true",
        description: document.getElementById("admin-desc").value.trim()
    };

    try {
        if (editId) {
            await apiFetch(`/api/admin/products/${editId}`, {
                method: "PUT",
                body: JSON.stringify(payload)
            });
            msg.innerHTML = `<div class="alert alert-success">Ürün (#${editId}) güncellendi.</div>`;
        } else {
            await apiFetch("/api/admin/products", {
                method: "POST",
                body: JSON.stringify(payload)
            });
            msg.innerHTML = `<div class="alert alert-success">Yeni ürün eklendi.</div>`;
        }

        resetProductForm();
        await loadAdminProducts();
    } catch (err) {
        msg.innerHTML = `<div class="alert alert-error">${escapeHtml(err.message)}</div>`;
    }
}

async function deleteProduct(productId) {
    if (!confirm(`#${productId} numaralı ürünü silmek istediğinize emin misiniz?`)) {
        return;
    }
    const msg = document.getElementById("admin-form-message");
    msg.innerHTML = "";

    try {
        await apiFetch(`/api/admin/products/${productId}`, { method: "DELETE" });
        msg.innerHTML = `<div class="alert alert-success">Ürün (#${productId}) silindi.</div>`;
        await loadAdminProducts();
    } catch (err) {
        msg.innerHTML = `<div class="alert alert-error">${escapeHtml(err.message)}</div>`;
    }
}

document.addEventListener("DOMContentLoaded", () => {
    initAdminPage();
    document.getElementById("product-form").addEventListener("submit", saveProduct);
    document.getElementById("cancel-edit-btn").addEventListener("click", resetProductForm);
});
