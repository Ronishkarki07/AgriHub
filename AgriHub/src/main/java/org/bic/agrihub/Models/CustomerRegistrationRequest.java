package org.bic.agrihub.Models;

import jakarta.validation.constraints.*;
import org.bic.agrihub.Entity.AccountRole;

public record CustomerRegistrationRequest(
        @NotBlank @Size(max = 100) String displayName,
        @NotBlank @Email @Size(max = 200) @Pattern(regexp = "[^\\s@:]+@[^\\s@]+\\.[^\\s@]+") String email,
        @NotBlank String phone,
        @NotNull @Positive Integer age,
        @NotBlank String password,
        @NotBlank String confirmPassword,
        @NotNull AccountRole role
) {
    public CustomerRegistrationRequest {
        email = AccountIdentifier.normalizeEmail(email);
        phone = AccountIdentifier.normalizePhone(phone);
    }
}
