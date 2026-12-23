package com.eticaret.repository;

import com.eticaret.model.Category;
import com.eticaret.model.Product;
import com.eticaret.model.ProductFeature;
import com.eticaret.model.ProductWriteRequest;
import com.eticaret.model.UsagePurpose;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.sql.PreparedStatement;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@Repository
public class CatalogRepository {

    private final JdbcTemplate jdbc;

    public CatalogRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public List<Category> findAllCategories() {
        String sql = "SELECT CategoryID, CategoryName, Description FROM dbo.Categories ORDER BY CategoryName";
        return jdbc.query(sql, (rs, rowNum) -> new Category(
                rs.getInt("CategoryID"),
                rs.getString("CategoryName"),
                rs.getString("Description")
        ));
    }

    public List<UsagePurpose> findAllPurposes() {
        String sql = "SELECT PurposeID, PurposeName, Description FROM dbo.UsagePurposes ORDER BY PurposeID";
        return jdbc.query(sql, (rs, rowNum) -> new UsagePurpose(
                rs.getInt("PurposeID"),
                rs.getString("PurposeName"),
                rs.getString("Description")
        ));
    }

    public List<Product> findProducts(
            Integer categoryId,
            BigDecimal minPrice,
            BigDecimal maxPrice,
            String search,
            String sort,
            Boolean featured) {

        StringBuilder sql = new StringBuilder("""
                SELECT p.ProductID, p.CategoryID, c.CategoryName, p.ProductName, p.Brand,
                       p.Price, p.StockQuantity, p.Description, p.ImageUrl, p.IsFeatured
                FROM dbo.Products p
                INNER JOIN dbo.Categories c ON p.CategoryID = c.CategoryID
                WHERE 1 = 1
                """);

        List<Object> params = new ArrayList<>();

        if (categoryId != null) {
            sql.append(" AND p.CategoryID = ?");
            params.add(categoryId);
        }
        if (minPrice != null) {
            sql.append(" AND p.Price >= ?");
            params.add(minPrice);
        }
        if (maxPrice != null) {
            sql.append(" AND p.Price <= ?");
            params.add(maxPrice);
        }
        if (search != null && !search.isBlank()) {
            sql.append(" AND (p.ProductName LIKE ? OR p.Brand LIKE ? OR p.Description LIKE ?)");
            String like = "%" + search.trim() + "%";
            params.add(like);
            params.add(like);
            params.add(like);
        }
        if (Boolean.TRUE.equals(featured)) {
            sql.append(" AND p.IsFeatured = 1");
        }

        String orderBy = switch (sort == null ? "" : sort) {
            case "price_asc" -> " ORDER BY p.Price ASC";
            case "price_desc" -> " ORDER BY p.Price DESC";
            case "name_asc" -> " ORDER BY p.ProductName ASC";
            default -> " ORDER BY p.IsFeatured DESC, p.ProductID ASC";
        };
        sql.append(orderBy);

        Map<Integer, List<ProductFeature>> featuresByProduct = loadAllFeaturesMap();

        return jdbc.query(sql.toString(), (rs, rowNum) -> {
            int productId = rs.getInt("ProductID");
            return new Product(
                    productId,
                    rs.getInt("CategoryID"),
                    rs.getString("CategoryName"),
                    rs.getString("ProductName"),
                    rs.getString("Brand"),
                    rs.getBigDecimal("Price"),
                    rs.getInt("StockQuantity"),
                    rs.getString("Description"),
                    rs.getString("ImageUrl"),
                    rs.getBoolean("IsFeatured"),
                    featuresByProduct.getOrDefault(productId, List.of())
            );
        }, params.toArray());
    }

    public Optional<Product> findProductById(int productId) {
        String sql = """
                SELECT p.ProductID, p.CategoryID, c.CategoryName, p.ProductName, p.Brand,
                       p.Price, p.StockQuantity, p.Description, p.ImageUrl, p.IsFeatured
                FROM dbo.Products p
                INNER JOIN dbo.Categories c ON p.CategoryID = c.CategoryID
                WHERE p.ProductID = ?
                """;

        List<ProductFeature> features = findFeaturesByProductId(productId);
        List<Product> rows = jdbc.query(sql, (rs, rowNum) -> new Product(
                rs.getInt("ProductID"),
                rs.getInt("CategoryID"),
                rs.getString("CategoryName"),
                rs.getString("ProductName"),
                rs.getString("Brand"),
                rs.getBigDecimal("Price"),
                rs.getInt("StockQuantity"),
                rs.getString("Description"),
                rs.getString("ImageUrl"),
                rs.getBoolean("IsFeatured"),
                features
        ), productId);

        return rows.stream().findFirst();
    }

    public List<RecommendationCandidate> findRecommendationCandidates(
            BigDecimal minBudget,
            BigDecimal maxBudget,
            Integer categoryId,
            Integer purposeId) {

        StringBuilder sql = new StringBuilder("""
                SELECT p.ProductID, p.CategoryID, c.CategoryName, p.ProductName, p.Brand,
                       p.Price, p.StockQuantity, p.Description,
                       pup.SuitabilityScore, pup.RecommendationNote, up.PurposeName
                FROM dbo.Products p
                INNER JOIN dbo.Categories c ON p.CategoryID = c.CategoryID
                LEFT JOIN dbo.ProductUsagePurposes pup ON p.ProductID = pup.ProductID AND pup.PurposeID = ?
                LEFT JOIN dbo.UsagePurposes up ON pup.PurposeID = up.PurposeID
                WHERE p.StockQuantity > 0
                """);

        List<Object> params = new ArrayList<>();
        params.add(purposeId == null ? -1 : purposeId);

        if (purposeId != null) {
            sql.append(" AND pup.PurposeID IS NOT NULL");
        }
        if (categoryId != null) {
            sql.append(" AND p.CategoryID = ?");
            params.add(categoryId);
        }
        if (minBudget != null) {
            sql.append(" AND p.Price >= ?");
            params.add(minBudget);
        }
        if (maxBudget != null) {
            sql.append(" AND p.Price <= ?");
            params.add(maxBudget);
        }

        Map<Integer, List<ProductFeature>> featuresByProduct = loadAllFeaturesMap();

        return jdbc.query(sql.toString(), (rs, rowNum) -> {
            int productId = rs.getInt("ProductID");
            Integer score = rs.getObject("SuitabilityScore") != null ? rs.getInt("SuitabilityScore") : null;
            return new RecommendationCandidate(
                    productId,
                    rs.getInt("CategoryID"),
                    rs.getString("CategoryName"),
                    rs.getString("ProductName"),
                    rs.getString("Brand"),
                    rs.getBigDecimal("Price"),
                    rs.getInt("StockQuantity"),
                    rs.getString("Description"),
                    score,
                    rs.getString("RecommendationNote"),
                    rs.getString("PurposeName"),
                    featuresByProduct.getOrDefault(productId, List.of())
            );
        }, params.toArray());
    }

    public int insertProduct(ProductWriteRequest req) {
        String sql = """
                INSERT INTO dbo.Products (CategoryID, ProductName, Brand, Price, StockQuantity, Description, IsFeatured)
                VALUES (?, ?, ?, ?, ?, ?, ?)
                """;
        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbc.update(con -> {
            PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, req.categoryId());
            ps.setString(2, req.productName().trim());
            ps.setString(3, req.brand().trim());
            ps.setBigDecimal(4, req.price());
            ps.setInt(5, req.stockQuantity());
            ps.setString(6, req.description() == null ? "" : req.description().trim());
            ps.setBoolean(7, Boolean.TRUE.equals(req.featured()));
            return ps;
        }, keyHolder);

        Number key = keyHolder.getKey();
        return key != null ? key.intValue() : 0;
    }

    public int updateProduct(int productId, ProductWriteRequest req) {
        String sql = """
                UPDATE dbo.Products
                SET CategoryID = ?, ProductName = ?, Brand = ?, Price = ?,
                    StockQuantity = ?, Description = ?, IsFeatured = ?
                WHERE ProductID = ?
                """;
        return jdbc.update(sql,
                req.categoryId(),
                req.productName().trim(),
                req.brand().trim(),
                req.price(),
                req.stockQuantity(),
                req.description() == null ? "" : req.description().trim(),
                Boolean.TRUE.equals(req.featured()),
                productId);
    }

    public int deleteProduct(int productId) {
        return jdbc.update("DELETE FROM dbo.Products WHERE ProductID = ?", productId);
    }

    private List<ProductFeature> findFeaturesByProductId(int productId) {
        String sql = "SELECT FeatureName, FeatureValue FROM dbo.ProductFeatures WHERE ProductID = ? ORDER BY FeatureID";
        return jdbc.query(sql, (rs, rowNum) -> new ProductFeature(
                rs.getString("FeatureName"),
                rs.getString("FeatureValue")
        ), productId);
    }

    private Map<Integer, List<ProductFeature>> loadAllFeaturesMap() {
        String sql = "SELECT ProductID, FeatureName, FeatureValue FROM dbo.ProductFeatures ORDER BY ProductID, FeatureID";
        Map<Integer, List<ProductFeature>> map = new HashMap<>();
        jdbc.query(sql, rs -> {
            int pid = rs.getInt("ProductID");
            map.computeIfAbsent(pid, k -> new ArrayList<>())
                    .add(new ProductFeature(rs.getString("FeatureName"), rs.getString("FeatureValue")));
        });
        return map;
    }

    public record RecommendationCandidate(
            int productId,
            int categoryId,
            String categoryName,
            String productName,
            String brand,
            BigDecimal price,
            int stockQuantity,
            String description,
            Integer suitabilityScore,
            String recommendationNote,
            String purposeName,
            List<ProductFeature> features
    ) {}
}
