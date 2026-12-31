package org.bic.agrihub.Models;

import org.bic.agrihub.Entity.Product;

import java.math.BigDecimal;

public record ProductResponse(Long id, String name, String category, String unit,
                              BigDecimal price, Integer stock) {
    public static ProductResponse from(Product product) {
        return new ProductResponse(product.getId(), product.getName(), product.getCategory(),
                product.getUnit(), product.getPrice(), product.getStock());
    }
}
