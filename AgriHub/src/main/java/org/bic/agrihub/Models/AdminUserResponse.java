package org.bic.agrihub.Models;

import org.bic.agrihub.Entity.AccountRole;
import org.bic.agrihub.Entity.Farmer;

import java.time.Instant;

public record AdminUserResponse(
        String code,
        String displayName,
        String email,
        AccountRole role,
        Instant registeredAt,
        String farm,
        String district,
        Integer age
) {
    public static AdminUserResponse from(Farmer account) {
        return new AdminUserResponse(
                account.getCode(), account.getDisplayName(), account.getEmail(),
                account.getRole(), account.getRegisteredAt(), account.getFarm(),
                account.getDistrict(), account.getAge()
        );
    }
}
