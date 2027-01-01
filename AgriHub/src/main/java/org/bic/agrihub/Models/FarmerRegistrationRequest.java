package org.bic.agrihub.Models;

import jakarta.validation.constraints.*;
import org.bic.agrihub.Entity.AccountRole;
import org.bic.agrihub.Entity.Farmer;

public record FarmerRegistrationRequest(
        @NotBlank @Size(max = 100) String displayName,
        @NotBlank @Email @Size(max = 200) @Pattern(regexp = "[^\\s@:]+@[^\\s@]+\\.[^\\s@]+") String email,
        @NotBlank String phone,
        @NotNull @Positive Integer age,
        @NotBlank String password,
        @NotBlank String confirmPassword,
        @Size(max = 100) String farm,
        AccountRole role
) {
    public FarmerRegistrationRequest {
        phone = Farmer.normalizePhone(phone);
    }

    public boolean hasStrongPassword() {
        int length = password.codePointCount(0, password.length());
        return length >= 8 && length <= 16
                && password.matches("(?s).*\\p{Lu}.*")
                && password.matches("(?s).*[0-9].*")
                && password.matches("(?s).*[\\p{P}\\p{S}].*");
    }
}
