package com.eticaret.model;

import java.util.List;

public record CreateOrderRequest(
        String fullName,
        String email,
        String address,
        List<OrderLineRequest> items
) {
    public record OrderLineRequest(int productId, int quantity) {}
}
