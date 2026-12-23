package com.eticaret.model;

import java.math.BigDecimal;

public record OrderItemDetail(
        int productId,
        String productName,
        int quantity,
        BigDecimal unitPrice,
        BigDecimal lineTotal
) {}
