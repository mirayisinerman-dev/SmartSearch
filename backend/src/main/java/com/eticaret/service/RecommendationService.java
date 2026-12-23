package com.eticaret.service;

import com.eticaret.model.RecommendationItem;
import com.eticaret.repository.CatalogRepository;
import com.eticaret.repository.CatalogRepository.RecommendationCandidate;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.text.NumberFormat;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;

// Kural tabanlı ve açıklanabilir ürün öneri puanlaması:
// Toplam Puan = %60 Kullanım Amacı Uygunluğu + %30 Bütçe Uyumu + %10 Stok Durumu
@Service
public class RecommendationService {

    private final CatalogRepository catalogRepository;
    private static final Locale TR_LOCALE = Locale.forLanguageTag("tr-TR");

    public RecommendationService(CatalogRepository catalogRepository) {
        this.catalogRepository = catalogRepository;
    }

    public List<RecommendationItem> recommend(
            BigDecimal minBudget,
            BigDecimal maxBudget,
            Integer categoryId,
            Integer purposeId) {

        List<RecommendationCandidate> candidates = catalogRepository.findRecommendationCandidates(
                minBudget, maxBudget, categoryId, purposeId);

        return candidates.stream()
                .map(c -> scoreCandidate(c, minBudget, maxBudget))
                .sorted(Comparator
                        .comparingInt(RecommendationItem::matchScore).reversed()
                        .thenComparing(RecommendationItem::price))
                .toList();
    }

    private RecommendationItem scoreCandidate(
            RecommendationCandidate c,
            BigDecimal minBudget,
            BigDecimal maxBudget) {

        double purposeScore = c.suitabilityScore() != null ? c.suitabilityScore() : 65.0;

        double budgetScore = 85.0;
        if (maxBudget != null && maxBudget.compareTo(BigDecimal.ZERO) > 0) {
            double ratio = c.price().doubleValue() / maxBudget.doubleValue();
            // Bütçe tavanına yakın fiyat/performans ürünlerine yüksek puan verirken alt seçenekleri de korur.
            budgetScore = Math.min(100.0, 80.0 + (20.0 * Math.min(1.0, ratio)));
        } else if (minBudget != null) {
            budgetScore = 90.0;
        }

        double stockScore;
        if (c.stockQuantity() >= 10) {
            stockScore = 100.0;
        } else if (c.stockQuantity() >= 3) {
            stockScore = 80.0;
        } else {
            stockScore = 60.0;
        }

        int finalScore = (int) Math.round(purposeScore * 0.60 + budgetScore * 0.30 + stockScore * 0.10);
        String reason = buildReasonText(c, minBudget, maxBudget);

        return new RecommendationItem(
                c.productId(),
                c.categoryId(),
                c.categoryName(),
                c.productName(),
                c.brand(),
                c.price(),
                c.stockQuantity(),
                c.description(),
                finalScore,
                reason,
                c.features()
        );
    }

    private String buildReasonText(RecommendationCandidate c, BigDecimal minBudget, BigDecimal maxBudget) {
        StringBuilder sb = new StringBuilder();

        if (c.purposeName() != null && c.recommendationNote() != null) {
            sb.append(c.purposeName()).append(" için uygun: ").append(c.recommendationNote());
        } else {
            sb.append(c.categoryName()).append(" kategorisinde öne çıkan seçenek.");
        }

        NumberFormat nf = NumberFormat.getNumberInstance(TR_LOCALE);
        nf.setMaximumFractionDigits(0);

        if (maxBudget != null && minBudget != null) {
            sb.append(" ").append(nf.format(minBudget)).append(" - ").append(nf.format(maxBudget))
                    .append(" TL bütçe aralığınızda.");
        } else if (maxBudget != null) {
            sb.append(" ").append(nf.format(maxBudget)).append(" TL bütçe sınırınıza uygun.");
        } else if (minBudget != null) {
            sb.append(" ").append(nf.format(minBudget)).append(" TL üzeri bütçe kriterinizi karşılıyor.");
        }

        sb.append(" Stokta ").append(c.stockQuantity()).append(" adet mevcut.");
        return sb.toString();
    }
}
