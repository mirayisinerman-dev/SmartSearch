package com.eticaret.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

public record OrderDetail(
        int orderId,
        String orderNumber,
        LocalDateTime orderDate,
        String status,
        String customerName,
        String customerEmail,
        String customerAddress,
        BigDecimal totalAmount,
        List<OrderItemDetail> items
) {}
