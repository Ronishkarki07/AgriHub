package org.bic.agrihub.Service;

import lombok.RequiredArgsConstructor;
import org.bic.agrihub.Entity.Evidence;
import org.bic.agrihub.Entity.Farmer;
import org.bic.agrihub.Entity.VerificationStatus;
import org.bic.agrihub.Models.FarmerResponse;
import org.bic.agrihub.Models.VerificationRequest;
import org.bic.agrihub.Repository.EvidenceRepository;
import org.bic.agrihub.Repository.FarmerRepository;
import org.bic.agrihub.exception.RestException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.Arrays;

@Service
@RequiredArgsConstructor
public class SubmissionServiceImpl implements SubmissionService {
    private final FarmerRepository farmers;
    private final EvidenceRepository documents;
    private final DocumentService validator;

    @Override
    @Transactional
    public FarmerResponse submit(String email, VerificationRequest request) {
        Farmer farmer = farmers.findByEmail(email)
                .orElseThrow(() -> new RestException(HttpStatus.NOT_FOUND, "Record not found"));
        if (farmer.getDisplayName() == null || farmer.getStatus() == VerificationStatus.Pending) {
            throw new RestException(HttpStatus.CONFLICT, "Refresh the profile before continuing");
        }

        Evidence evidence = new Evidence();
        evidence.setKisan(validator.readImage(request.kisan()));
        evidence.setCitizenshipFront(validator.readImage(request.citizenshipFront()));
        evidence.setCitizenshipBack(validator.readImage(request.citizenshipBack()));
        if (Arrays.equals(evidence.getKisan(), evidence.getCitizenshipFront())
                || Arrays.equals(evidence.getKisan(), evidence.getCitizenshipBack())
                || Arrays.equals(evidence.getCitizenshipFront(), evidence.getCitizenshipBack())) {
            throw new RestException(HttpStatus.BAD_REQUEST, "Choose three different images");
        }

        // Preserve the previous submission until all three files pass validation.
        if (farmer.getSubmission() != null) {
            documents.deleteById(farmer.getSubmission());
        }
        documents.save(evidence);
        farmer.setSubmission(evidence.getId());
        farmer.setDocumentCount(3);
        farmer.setCard(request.card().strip());
        farmer.setSubmittedAt(Instant.now());
        farmer.setStatus(VerificationStatus.Pending);
        farmer.setReason(null);
        return FarmerResponse.from(farmers.save(farmer));
    }
}
