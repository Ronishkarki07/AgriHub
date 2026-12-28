package org.bic.agrihub.Service;

import lombok.RequiredArgsConstructor;
import org.bic.agrihub.Entity.Evidence;
import org.bic.agrihub.Entity.Farmer;
import org.bic.agrihub.Entity.VerificationStatus;
import org.bic.agrihub.Models.FarmerResponse;
import org.bic.agrihub.Models.ReviewDecisionRequest;
import org.bic.agrihub.Repository.EvidenceRepository;
import org.bic.agrihub.Repository.FarmerRepository;
import org.bic.agrihub.exception.RestException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class ReviewServiceImpl implements ReviewService {
    private final FarmerRepository farmers;
    private final EvidenceRepository documents;

    @Override
    public List<FarmerResponse> getRequests() {
        List<FarmerResponse> requests = new ArrayList<>();
        for (Farmer farmer : farmers.findBySubmissionIsNotNullOrderBySubmittedAtAsc()) {
            requests.add(FarmerResponse.from(farmer));
        }
        return requests;
    }

    @Override
    public byte[] getDocument(UUID submission, String kind) {
        Evidence evidence = documents.findById(submission)
                .orElseThrow(() -> new RestException(HttpStatus.NOT_FOUND, "Record not found"));
        return "kisan".equals(kind) ? evidence.getKisan() : evidence.getCitizenship();
    }

    @Override
    @Transactional
    public FarmerResponse review(String code, ReviewDecisionRequest request) {
        Farmer farmer = farmers.findById(code)
                .orElseThrow(() -> new RestException(HttpStatus.NOT_FOUND, "Record not found"));

        // The administrator may still have an older submission open.
        if (farmer.getStatus() != VerificationStatus.Pending || !request.submission().equals(farmer.getSubmission())) {
            throw new RestException(HttpStatus.CONFLICT, "Refresh the profile before continuing");
        }

        if (request.status() == VerificationStatus.Rejected) {
            if (request.reason() == null || request.reason().isBlank()) {
                throw new RestException(HttpStatus.BAD_REQUEST, "Provide a reason for rejection");
            }
            farmer.setReason(request.reason().strip());
        } else if (request.status() != VerificationStatus.Approved) {
            throw new RestException(HttpStatus.BAD_REQUEST, "Choose Approved or Rejected");
        }
        farmer.setStatus(request.status());
        return FarmerResponse.from(farmers.save(farmer));
    }
}
