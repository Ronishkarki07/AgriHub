package org.bic.agrihub.Models;

import org.bic.agrihub.Entity.AccountRole;
import org.bic.agrihub.Entity.Farmer;
import org.bic.agrihub.Entity.VerificationStatus;

import java.time.Instant;
import java.util.UUID;

// Only expose profile and review fields. Passwords and document bytes stay private.
public record FarmerResponse(
        String code,
        String email,
        String displayName,
        Integer age,
        AccountRole role,
        String district,
        String farm,
        UUID submission,
        int documentCount,
        String card,
        Instant submittedAt,
        VerificationStatus status,
        String reason
) {
    public static FarmerResponse from(Farmer farmer) {
        int count = farmer.getSubmission() == null ? 0 : 2;
        if (farmer.getDocumentCount() != null) count = farmer.getDocumentCount();
        return new FarmerResponse(
                farmer.getCode(), farmer.getEmail(), farmer.getDisplayName(),
                farmer.getAge(), AccountRole.FARMER, farmer.getDistrict(), farmer.getFarm(), farmer.getSubmission(),
                count, farmer.getCard(), farmer.getSubmittedAt(), farmer.getStatus(), farmer.getReason()
        );
    }
}
