package com.eticaret.controller;

import com.eticaret.model.RecommendationItem;
import com.eticaret.service.RecommendationService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.math.BigDecimal;
import java.util.List;

@RestController
@RequestMapping("/api/recommendations")
public class RecommendationController {

    private final RecommendationService service;

    public RecommendationController(RecommendationService service) {
        this.service = service;
    }

    @GetMapping
    public List<RecommendationItem> recommendProducts(
            @RequestParam(required = false) BigDecimal minBudget,
            @RequestParam(required = false) BigDecimal maxBudget,
            @RequestParam(required = false) Integer categoryId,
            @RequestParam(required = false) Integer purposeId) {

        if (minBudget != null && maxBudget != null && minBudget.compareTo(maxBudget) > 0) {
            throw new IllegalArgumentException("Minimum bütçe, maksimum bütçeden büyük olamaz.");
        }
        return service.recommend(minBudget, maxBudget, categoryId, purposeId);
    }
}
