package org.bic.agrihub.Models;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.bic.agrihub.Entity.VerificationStatus;

import java.util.UUID;

public record ReviewDecisionRequest(
        @NotNull UUID submission,
        @NotNull VerificationStatus status,
        @Size(max = 500) String reason
) {}
