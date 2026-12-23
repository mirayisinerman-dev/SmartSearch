package com.eticaret.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

public record OrderSummary(
        int orderId,
        String orderNumber,
        LocalDateTime orderDate,
        String status,
        String customerName,
        String customerEmail,
        BigDecimal totalAmount,
        int itemCount
) {}
