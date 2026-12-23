package com.eticaret.controller;

import com.eticaret.config.AdminGuard;
import com.eticaret.model.OrderSummary;
import com.eticaret.model.Product;
import com.eticaret.model.ProductWriteRequest;
import com.eticaret.repository.CatalogRepository;
import com.eticaret.repository.OrderRepository;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

// Tüm yönetim CRUD işlemleri AdminGuard ile yalnızca dev + localhost ortamında çalışır.
@RestController
@RequestMapping("/api/admin")
public class AdminController {

    private final AdminGuard adminGuard;
    private final CatalogRepository catalogRepo;
    private final OrderRepository orderRepo;

    public AdminController(AdminGuard adminGuard, CatalogRepository catalogRepo, OrderRepository orderRepo) {
        this.adminGuard = adminGuard;
        this.catalogRepo = catalogRepo;
        this.orderRepo = orderRepo;
    }

    @GetMapping("/status")
    public Map<String, Object> adminStatus(HttpServletRequest request) {
        boolean allowed = adminGuard.isAllowed(request);
        return Map.of(
                "enabled", allowed,
                "message", allowed
                        ? "Yönetim modu aktif."
                        : "Bu sayfaya yalnızca yönetim modunda erişilebilir."
        );
    }

    @PostMapping("/products")
    @ResponseStatus(HttpStatus.CREATED)
    public Product addProduct(@RequestBody ProductWriteRequest req, HttpServletRequest request) {
        adminGuard.requireAllowed(request);
        validateProductWrite(req);

        int newId = catalogRepo.insertProduct(req);
        return catalogRepo.findProductById(newId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Eklenen ürün okunamadı."));
    }

    @PutMapping("/products/{id}")
    public Product editProduct(@PathVariable int id, @RequestBody ProductWriteRequest req, HttpServletRequest request) {
        adminGuard.requireAllowed(request);
        validateProductWrite(req);

        int updated = catalogRepo.updateProduct(id, req);
        if (updated == 0) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Güncellenecek ürün bulunamadı.");
        }
        return catalogRepo.findProductById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Ürün bulunamadı."));
    }

    @DeleteMapping("/products/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void removeProduct(@PathVariable int id, HttpServletRequest request) {
        adminGuard.requireAllowed(request);
        int deleted = catalogRepo.deleteProduct(id);
        if (deleted == 0) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Silinecek ürün bulunamadı.");
        }
    }

    @GetMapping("/orders")
    public List<OrderSummary> listAllOrders(HttpServletRequest request) {
        adminGuard.requireAllowed(request);
        return orderRepo.findRecentOrders(50, false);
    }

    private void validateProductWrite(ProductWriteRequest req) {
        if (req == null) {
            throw new IllegalArgumentException("Ürün bilgileri boş olamaz.");
        }
        if (req.categoryId() == null || req.categoryId() <= 0) {
            throw new IllegalArgumentException("Geçerli bir kategori seçilmelidir.");
        }
        if (req.productName() == null || req.productName().isBlank()) {
            throw new IllegalArgumentException("Ürün adı zorunludur.");
        }
        if (req.brand() == null || req.brand().isBlank()) {
            throw new IllegalArgumentException("Marka alanı zorunludur.");
        }
        if (req.price() == null || req.price().compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("Fiyat 0'dan büyük olmalıdır.");
        }
        if (req.stockQuantity() == null || req.stockQuantity() < 0) {
            throw new IllegalArgumentException("Stok miktarı negatif olamaz.");
        }
    }
}
