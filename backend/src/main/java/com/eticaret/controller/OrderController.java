package com.eticaret.controller;

import com.eticaret.model.CreateOrderRequest;
import com.eticaret.model.OrderDetail;
import com.eticaret.model.OrderSummary;
import com.eticaret.repository.OrderRepository;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

@RestController
@RequestMapping("/api/orders")
public class OrderController {

    private final OrderRepository orderRepo;

    public OrderController(OrderRepository orderRepo) {
        this.orderRepo = orderRepo;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public OrderDetail placeOrder(@RequestBody CreateOrderRequest req) {
        if (req == null || req.items() == null || req.items().isEmpty()) {
            throw new IllegalArgumentException("Sepet boş olamaz.");
        }
        if (isBlank(req.fullName()) || isBlank(req.email()) || isBlank(req.address())) {
            throw new IllegalArgumentException("Ad Soyad, E-posta ve Adres alanları zorunludur.");
        }

        String createdOrderNo = orderRepo.createOrderViaProcedure(req);
        return orderRepo.findOrderDetailByNumber(createdOrderNo)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.INTERNAL_SERVER_ERROR, "Sipariş oluşturuldu ancak detay getirilemedi."));
    }

    @GetMapping
    public List<OrderSummary> recentOrders() {
        return orderRepo.findRecentOrders(15, true);
    }

    @GetMapping("/{orderNumber}")
    public OrderDetail verifyAndGetOrder(
            @PathVariable String orderNumber,
            @RequestParam String email) {

        if (isBlank(email)) {
            throw new IllegalArgumentException("Sipariş detayı için e-posta doğrulaması zorunludur.");
        }
        return orderRepo.findOrderDetailByNumberAndEmail(orderNumber, email)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND, "Sipariş bulunamadı veya e-posta adresi eşleşmiyor."));
    }

    private boolean isBlank(String value) {
        return value == null || value.isBlank();
    }
}
