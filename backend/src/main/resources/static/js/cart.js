function renderCart() {
    const cart = getCart();
    const content = document.getElementById("cart-content");
    const checkoutCard = document.getElementById("checkout-card");

    if (!cart.length) {
        content.innerHTML = `
            <p>Sepetinizde henüz ürün bulunmuyor.</p>
            <div class="btn-row">
                <a class="btn btn-primary" href="/index.html">Ürün Önerisi Al</a>
                <a class="btn btn-secondary" href="/products.html">Tüm Ürünlere Göz At</a>
            </div>
        `;
        checkoutCard.style.display = "none";
        return;
    }

    let grandTotal = 0;
    const rows = cart.map(item => {
        const lineTotal = Number(item.price) * item.quantity;
        grandTotal += lineTotal;
        return `
            <tr>
                <td>
                    <strong>${escapeHtml(item.productName)}</strong><br>
                    <small style="color:#6b7280;">${escapeHtml(item.brand || "")}</small>
                </td>
                <td class="text-right">${formatPrice(item.price)}</td>
                <td>
                    <div style="display:flex; align-items:center; gap:6px;">
                        <button type="button" class="btn btn-secondary btn-sm" onclick="changeQty(${item.productId}, ${item.quantity - 1})">-</button>
                        <span>${item.quantity}</span>
                        <button type="button" class="btn btn-secondary btn-sm" onclick="changeQty(${item.productId}, ${item.quantity + 1})">+</button>
                    </div>
                </td>
                <td class="text-right"><strong>${formatPrice(lineTotal)}</strong></td>
                <td class="text-right">
                    <button type="button" class="btn btn-danger btn-sm" onclick="removeItem(${item.productId})">Kaldır</button>
                </td>
            </tr>
        `;
    }).join("");

    content.innerHTML = `
        <div class="table-wrap">
            <table>
                <thead>
                    <tr>
                        <th>Ürün</th>
                        <th class="text-right">Birim Fiyat</th>
                        <th>Adet</th>
                        <th class="text-right">Ara Toplam</th>
                        <th class="text-right">İşlem</th>
                    </tr>
                </thead>
                <tbody>${rows}</tbody>
                <tfoot>
                    <tr>
                        <th colspan="3" class="text-right">Tahmini Genel Toplam:</th>
                        <th class="text-right" style="font-size:1.1rem;">${formatPrice(grandTotal)}</th>
                        <th></th>
                    </tr>
                </tfoot>
            </table>
        </div>
    `;
    checkoutCard.style.display = "block";
}

function changeQty(productId, newQty) {
    updateCartQuantity(productId, newQty);
    renderCart();
}

function removeItem(productId) {
    removeFromCart(productId);
    renderCart();
}

async function submitOrder(event) {
    event.preventDefault();
    const cart = getCart();
    if (!cart.length) return;

    const errBox = document.getElementById("checkout-error");
    const btn = document.getElementById("submit-order-btn");
    errBox.innerHTML = "";
    btn.disabled = true;
    btn.textContent = "Sipariş oluşturuluyor...";

    const payload = {
        fullName: document.getElementById("full-name").value.trim(),
        email: document.getElementById("email").value.trim(),
        address: document.getElementById("address").value.trim(),
        items: cart.map(item => ({
            productId: item.productId,
            quantity: item.quantity
        }))
    };

    try {
        const order = await apiFetch("/api/orders", {
            method: "POST",
            body: JSON.stringify(payload)
        });

        clearCart();
        showOrderConfirmation(order);
    } catch (err) {
        errBox.innerHTML = `<div class="alert alert-error">${escapeHtml(err.message)}</div>`;
    } finally {
        btn.disabled = false;
        btn.textContent = "Siparişi Tamamla";
    }
}

function showOrderConfirmation(order) {
    document.getElementById("cart-workspace").style.display = "none";
    const box = document.getElementById("order-confirmation");
    box.style.display = "block";

    const rows = order.items.map(i => `
        <tr>
            <td>${escapeHtml(i.productName)}</td>
            <td class="text-right">${i.quantity}</td>
            <td class="text-right">${formatPrice(i.unitPrice)}</td>
            <td class="text-right"><strong>${formatPrice(i.lineTotal)}</strong></td>
        </tr>
    `).join("");

    box.innerHTML = `
        <section class="card">
            <div class="alert alert-success" style="margin-top:0;">
                <strong>Siparişiniz başarıyla oluşturuldu!</strong><br>
                Sipariş Numaranız: <strong style="font-size:1.15rem;">${escapeHtml(order.orderNumber)}</strong>
            </div>

            <div style="display:grid; grid-template-columns:repeat(auto-fit, minmax(220px, 1fr)); gap:12px; margin:16px 0;">
                <div><strong>Tarih:</strong> ${formatDate(order.orderDate)}</div>
                <div><strong>Durum:</strong> ${escapeHtml(order.status)}</div>
                <div><strong>Müşteri:</strong> ${escapeHtml(order.customerName)}</div>
                <div><strong>E-posta:</strong> ${escapeHtml(order.customerEmail)}</div>
                <div style="grid-column:1/-1;"><strong>Adres:</strong> ${escapeHtml(order.customerAddress)}</div>
            </div>

            <h3>Sipariş Özeti</h3>
            <div class="table-wrap">
                <table>
                    <thead>
                        <tr>
                            <th>Ürün</th>
                            <th class="text-right">Adet</th>
                            <th class="text-right">Birim Fiyat</th>
                            <th class="text-right">Ara Toplam</th>
                        </tr>
                    </thead>
                    <tbody>${rows}</tbody>
                    <tfoot>
                        <tr>
                            <th colspan="3" class="text-right">Genel Toplam:</th>
                            <th class="text-right" style="font-size:1.1rem;">${formatPrice(order.totalAmount)}</th>
                        </tr>
                    </tfoot>
                </table>
            </div>

            <div class="btn-row" style="margin-top:18px;">
                <a class="btn btn-primary" href="/orders.html?orderNumber=${encodeURIComponent(order.orderNumber)}">Sipariş Sorgulama Ekranına Git</a>
                <a class="btn btn-secondary" href="/index.html">Yeni Öneri Al</a>
            </div>
        </section>
    `;
}

document.addEventListener("DOMContentLoaded", () => {
    renderCart();
    document.getElementById("checkout-form").addEventListener("submit", submitOrder);
    document.getElementById("clear-cart-btn").addEventListener("click", () => {
        clearCart();
        renderCart();
    });
});
