package org.bic.agrihub.Models;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record FarmerProfileRequest(
        @NotBlank @Size(max = 100) String displayName,
        @Size(max = 100) String district,
        @Size(max = 100) String farm
) {}
