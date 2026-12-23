package com.eticaret.model;

import java.math.BigDecimal;

public record ProductWriteRequest(
        Integer categoryId,
        String productName,
        String brand,
        BigDecimal price,
        Integer stockQuantity,
        String description,
        Boolean featured
) {}
