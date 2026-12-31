package org.bic.agrihub.Models;

import jakarta.validation.constraints.*;

import java.math.BigDecimal;

public record ProductRequest(
        @NotBlank @Size(max = 100) String name,
        @NotNull @Pattern(regexp = "Vegetables|Fruits|Grains|Pulses|Dairy|Spices|Other") String category,
        @NotNull @Pattern(regexp = "kg|litre|piece|dozen|bunch") String unit,
        @NotNull @Positive @Digits(integer = 8, fraction = 2) BigDecimal price,
        @NotNull @Positive @Max(999999) Integer stock
) {}
