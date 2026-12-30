package org.bic.agrihub.Models;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.springframework.web.multipart.MultipartFile;

public record VerificationRequest(
        @NotBlank @Size(max = 80) String card,
        @NotNull MultipartFile kisan,
        @NotNull MultipartFile citizenshipFront,
        @NotNull MultipartFile citizenshipBack
) {}
