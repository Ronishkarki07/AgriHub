package org.bic.agrihub.Service;

import org.bic.agrihub.Models.FarmerResponse;
import org.bic.agrihub.Models.ReviewDecisionRequest;

import java.util.List;
import java.util.UUID;

public interface ReviewService {
    List<FarmerResponse> getRequests();

    byte[] getDocument(UUID submission, String kind);

    FarmerResponse review(String code, ReviewDecisionRequest request);
}
