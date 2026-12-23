package com.eticaret.controller;

import com.eticaret.model.Category;
import com.eticaret.model.Product;
import com.eticaret.model.UsagePurpose;
import com.eticaret.repository.CatalogRepository;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

import java.math.BigDecimal;
import java.util.List;

@RestController
@RequestMapping("/api")
public class CatalogController {

    private final CatalogRepository repo;

    public CatalogController(CatalogRepository repo) {
        this.repo = repo;
    }

    @GetMapping("/categories")
    public List<Category> listCategories() {
        return repo.findAllCategories();
    }

    @GetMapping("/purposes")
    public List<UsagePurpose> listPurposes() {
        return repo.findAllPurposes();
    }

    @GetMapping("/products")
    public List<Product> listProducts(
            @RequestParam(required = false) Integer categoryId,
            @RequestParam(required = false) BigDecimal minPrice,
            @RequestParam(required = false) BigDecimal maxPrice,
            @RequestParam(required = false) String search,
            @RequestParam(required = false) String sort,
            @RequestParam(required = false) Boolean featured) {
        return repo.findProducts(categoryId, minPrice, maxPrice, search, sort, featured);
    }

    @GetMapping("/products/{id}")
    public Product productDetail(@PathVariable int id) {
        return repo.findProductById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Ürün bulunamadı."));
    }
}
