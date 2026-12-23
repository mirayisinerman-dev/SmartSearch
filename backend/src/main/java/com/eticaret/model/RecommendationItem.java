package com.eticaret.model;

import java.math.BigDecimal;
import java.util.List;

public record RecommendationItem(
        int productId,
        int categoryId,
        String categoryName,
        String productName,
        String brand,
        BigDecimal price,
        int stockQuantity,
        String description,
        int matchScore,
        String recommendationReason,
        List<ProductFeature> features
) {}
