package com.eticaret.model;

import java.math.BigDecimal;
import java.util.List;

public record Product(
        int productId,
        int categoryId,
        String categoryName,
        String productName,
        String brand,
        BigDecimal price,
        int stockQuantity,
        String description,
        String imageUrl,
        boolean featured,
        List<ProductFeature> features
) {}
