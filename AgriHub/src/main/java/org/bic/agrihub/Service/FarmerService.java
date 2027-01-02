package org.bic.agrihub.Service;

import org.bic.agrihub.Entity.AccountRole;
import org.bic.agrihub.Models.FarmerProfileRequest;
import org.bic.agrihub.Models.FarmerRegistrationRequest;
import org.bic.agrihub.Models.FarmerResponse;

public interface FarmerService {
    void register(FarmerRegistrationRequest request);

    FarmerResponse login(String email, AccountRole selectedRole);

    FarmerResponse getProfile(String email);

    FarmerResponse updateProfile(String email, FarmerProfileRequest request);
}
