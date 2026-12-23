async function loadRecentOrders() {
    const wrap = document.getElementById("recent-orders-wrap");
    try {
        const orders = await apiFetch("/api/orders");
        if (!orders.length) {
            wrap.innerHTML = `<p>Henüz sipariş kaydı bulunmuyor.</p>`;
            return;
        }

        wrap.innerHTML = `
            <div class="table-wrap">
                <table>
                    <thead>
                        <tr>
                            <th>Sipariş No</th>
                            <th>Tarih</th>
                            <th>Müşteri</th>
                            <th>E-posta</th>
                            <th>Durum</th>
                            <th class="text-right">Kalem</th>
                            <th class="text-right">Toplam</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${orders.map(o => `
                            <tr>
                                <td><strong>${escapeHtml(o.orderNumber)}</strong></td>
                                <td>${formatDate(o.orderDate)}</td>
                                <td>${escapeHtml(o.customerName)}</td>
                                <td>${escapeHtml(o.customerEmail)}</td>
                                <td><span class="badge badge-cat">${escapeHtml(o.status)}</span></td>
                                <td class="text-right">${o.itemCount}</td>
                                <td class="text-right"><strong>${formatPrice(o.totalAmount)}</strong></td>
                            </tr>
                        `).join("")}
                    </tbody>
                </table>
            </div>
        `;
    } catch (err) {
        wrap.innerHTML = `<div class="alert alert-error">${escapeHtml(err.message)}</div>`;
    }
}

async function lookupOrder(event) {
    event.preventDefault();
    const orderNumber = document.getElementById("order-number").value.trim();
    const email = document.getElementById("order-email").value.trim();
    const msg = document.getElementById("lookup-message");
    const detailBox = document.getElementById("order-detail-box");

    msg.innerHTML = "";
    detailBox.style.display = "none";

    try {
        const order = await apiFetch(
            `/api/orders/${encodeURIComponent(orderNumber)}?email=${encodeURIComponent(email)}`
        );

        const rows = order.items.map(i => `
            <tr>
                <td>${escapeHtml(i.productName)}</td>
                <td class="text-right">${i.quantity}</td>
                <td class="text-right">${formatPrice(i.unitPrice)}</td>
                <td class="text-right"><strong>${formatPrice(i.lineTotal)}</strong></td>
            </tr>
        `).join("");

        detailBox.style.display = "block";
        detailBox.innerHTML = `
            <h2 style="margin-top:0; color:#1e3a5f;">Sipariş Detayı: ${escapeHtml(order.orderNumber)}</h2>
            <div style="display:grid; grid-template-columns:repeat(auto-fit, minmax(220px, 1fr)); gap:10px; margin-bottom:14px;">
                <div><strong>Tarih:</strong> ${formatDate(order.orderDate)}</div>
                <div><strong>Durum:</strong> ${escapeHtml(order.status)}</div>
                <div><strong>Müşteri:</strong> ${escapeHtml(order.customerName)}</div>
                <div><strong>E-posta:</strong> ${escapeHtml(order.customerEmail)}</div>
                <div style="grid-column:1/-1;"><strong>Teslimat Adresi:</strong> ${escapeHtml(order.customerAddress)}</div>
            </div>
            <div class="table-wrap">
                <table>
                    <thead>
                        <tr>
                            <th>Ürün</th>
                            <th class="text-right">Adet</th>
                            <th class="text-right">Sipariş Birim Fiyatı</th>
                            <th class="text-right">Satır Toplamı</th>
                        </tr>
                    </thead>
                    <tbody>${rows}</tbody>
                    <tfoot>
                        <tr>
                            <th colspan="3" class="text-right">Genel Toplam:</th>
                            <th class="text-right" style="font-size:1.08rem;">${formatPrice(order.totalAmount)}</th>
                        </tr>
                    </tfoot>
                </table>
            </div>
        `;
    } catch (err) {
        msg.innerHTML = `<div class="alert alert-error">${escapeHtml(err.message)}</div>`;
    }
}

document.addEventListener("DOMContentLoaded", () => {
    loadRecentOrders();
    document.getElementById("lookup-form").addEventListener("submit", lookupOrder);

    const params = new URLSearchParams(window.location.search);
    if (params.get("orderNumber")) {
        document.getElementById("order-number").value = params.get("orderNumber");
    }
});
