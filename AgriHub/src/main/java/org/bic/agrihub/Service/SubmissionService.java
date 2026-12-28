package org.bic.agrihub.Service;

import org.bic.agrihub.Models.FarmerResponse;
import org.bic.agrihub.Models.VerificationRequest;

public interface SubmissionService {
    FarmerResponse submit(String email, VerificationRequest request);
}
