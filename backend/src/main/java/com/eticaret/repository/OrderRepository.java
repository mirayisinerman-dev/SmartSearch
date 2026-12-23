package com.eticaret.repository;

import com.eticaret.model.CreateOrderRequest;
import com.eticaret.model.OrderDetail;
import com.eticaret.model.OrderItemDetail;
import com.eticaret.model.OrderSummary;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.sql.CallableStatement;
import java.sql.Types;
import java.util.List;
import java.util.Locale;
import java.util.Optional;

@Repository
public class OrderRepository {

    private final JdbcTemplate jdbc;
    private final ObjectMapper objectMapper;

    public OrderRepository(JdbcTemplate jdbc, ObjectMapper objectMapper) {
        this.jdbc = jdbc;
        this.objectMapper = objectMapper;
    }

    // Transaction yönetimi yalnızca sp_CreateOrder içindedir; Java tarafında ikinci transaction açılmaz.
    public String createOrderViaProcedure(CreateOrderRequest request) {
        String itemsJson;
        try {
            itemsJson = objectMapper.writeValueAsString(request.items());
        } catch (JsonProcessingException e) {
            throw new IllegalArgumentException("Sipariş kalemleri işlenemedi.");
        }

        return jdbc.execute(
                "{call dbo.sp_CreateOrder(?, ?, ?, ?, ?, ?, ?)}",
                (CallableStatement cs) -> {
                    cs.setString(1, request.fullName());
                    cs.setString(2, request.email());
                    cs.setString(3, request.address());
                    cs.setString(4, itemsJson);
                    cs.registerOutParameter(5, Types.VARCHAR);
                    cs.registerOutParameter(6, Types.INTEGER);
                    cs.registerOutParameter(7, Types.DECIMAL);
                    cs.execute();
                    return cs.getString(5);
                }
        );
    }

    public List<OrderSummary> findRecentOrders(int limit, boolean maskEmail) {
        String sql = """
                SELECT TOP (?)
                    o.OrderID, o.OrderNumber, o.OrderDate, o.Status,
                    c.FullName, c.Email, o.TotalAmount,
                    COUNT(oi.OrderItemID) AS ItemCount
                FROM dbo.Orders o
                INNER JOIN dbo.Customers c ON o.CustomerID = c.CustomerID
                INNER JOIN dbo.OrderItems oi ON o.OrderID = oi.OrderID
                GROUP BY o.OrderID, o.OrderNumber, o.OrderDate, o.Status, c.FullName, c.Email, o.TotalAmount
                ORDER BY o.OrderDate DESC, o.OrderID DESC
                """;

        return jdbc.query(sql, (rs, rowNum) -> {
            String rawEmail = rs.getString("Email");
            return new OrderSummary(
                    rs.getInt("OrderID"),
                    rs.getString("OrderNumber"),
                    rs.getTimestamp("OrderDate").toLocalDateTime(),
                    rs.getString("Status"),
                    rs.getString("FullName"),
                    maskEmail ? maskEmailAddress(rawEmail) : rawEmail,
                    rs.getBigDecimal("TotalAmount"),
                    rs.getInt("ItemCount")
            );
        }, limit);
    }

    public Optional<OrderDetail> findOrderDetailByNumber(String orderNumber) {
        return queryOrderDetail(orderNumber, null);
    }

    public Optional<OrderDetail> findOrderDetailByNumberAndEmail(String orderNumber, String email) {
        String normalizedEmail = email == null ? "" : email.trim().toLowerCase(Locale.ROOT);
        return queryOrderDetail(orderNumber, normalizedEmail);
    }

    private Optional<OrderDetail> queryOrderDetail(String orderNumber, String normalizedEmail) {
        StringBuilder headerSql = new StringBuilder("""
                SELECT o.OrderID, o.OrderNumber, o.OrderDate, o.Status,
                       c.FullName, c.Email, c.Address, o.TotalAmount
                FROM dbo.Orders o
                INNER JOIN dbo.Customers c ON o.CustomerID = c.CustomerID
                WHERE o.OrderNumber = ?
                """);

        Object[] params;
        if (normalizedEmail != null) {
            headerSql.append(" AND c.Email = ?");
            params = new Object[]{orderNumber.trim(), normalizedEmail};
        } else {
            params = new Object[]{orderNumber.trim()};
        }

        List<OrderDetail> headers = jdbc.query(headerSql.toString(), (rs, rowNum) -> new OrderDetail(
                rs.getInt("OrderID"),
                rs.getString("OrderNumber"),
                rs.getTimestamp("OrderDate").toLocalDateTime(),
                rs.getString("Status"),
                rs.getString("FullName"),
                rs.getString("Email"),
                rs.getString("Address"),
                rs.getBigDecimal("TotalAmount"),
                List.of()
        ), params);

        if (headers.isEmpty()) {
            return Optional.empty();
        }

        OrderDetail h = headers.getFirst();

        // Sipariş satırları geçmişteki UnitPrice değerini kullanır; güncel ürün fiyatından yeniden hesaplanmaz.
        String itemsSql = """
                SELECT oi.ProductID, p.ProductName, oi.Quantity, oi.UnitPrice,
                       (CAST(oi.Quantity AS DECIMAL(12,2)) * oi.UnitPrice) AS LineTotal
                FROM dbo.OrderItems oi
                INNER JOIN dbo.Products p ON oi.ProductID = p.ProductID
                WHERE oi.OrderID = ?
                ORDER BY oi.OrderItemID
                """;

        List<OrderItemDetail> items = jdbc.query(itemsSql, (rs, rowNum) -> new OrderItemDetail(
                rs.getInt("ProductID"),
                rs.getString("ProductName"),
                rs.getInt("Quantity"),
                rs.getBigDecimal("UnitPrice"),
                rs.getBigDecimal("LineTotal")
        ), h.orderId());

        return Optional.of(new OrderDetail(
                h.orderId(),
                h.orderNumber(),
                h.orderDate(),
                h.status(),
                h.customerName(),
                h.customerEmail(),
                h.customerAddress(),
                h.totalAmount(),
                items
        ));
    }

    private String maskEmailAddress(String email) {
        if (email == null || !email.contains("@")) {
            return "***";
        }
        String[] parts = email.split("@", 2);
        String name = parts[0];
        String visible = name.length() <= 2 ? name.substring(0, 1) : name.substring(0, 2);
        return visible + "***@" + parts[1];
    }
}
