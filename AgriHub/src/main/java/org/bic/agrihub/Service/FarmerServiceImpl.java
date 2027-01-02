package org.bic.agrihub.Service;

import lombok.RequiredArgsConstructor;
import org.bic.agrihub.Entity.AccountRole;
import org.bic.agrihub.Entity.Farmer;
import org.bic.agrihub.Entity.VerificationStatus;
import org.bic.agrihub.Models.FarmerProfileRequest;
import org.bic.agrihub.Models.FarmerRegistrationRequest;
import org.bic.agrihub.Models.FarmerResponse;
import org.bic.agrihub.Repository.FarmerRepository;
import org.bic.agrihub.exception.RestException;
import org.springframework.http.HttpStatus;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;

@Service
@RequiredArgsConstructor
public class FarmerServiceImpl implements FarmerService {
    private final FarmerRepository farmers;
    private final RegistrationPolicy registration;

    @Override
    @Transactional(isolation = Isolation.SERIALIZABLE)
    public void register(FarmerRegistrationRequest request) {
        if (request.role() != null && request.role() != AccountRole.FARMER) {
            throw new RestException(HttpStatus.BAD_REQUEST, "Choose the farmer role");
        }
        Farmer farmer = new Farmer();
        farmer.setDisplayName(request.displayName().strip());
        farmer.setPhone(request.phone());
        farmer.setAge(request.age());
        farmer.setRegisteredAt(Instant.now());
        farmer.setFarm(optionalText(request.farm()));
        farmer.setEmail(request.email());
        farmer.setPasswordHash(registration.validateAndHash(request.email(), request.phone(),
                request.password(), request.confirmPassword()));
        farmers.saveAndFlush(farmer);
    }

    @Override
    public FarmerResponse login(String email, AccountRole selectedRole) {
        if (selectedRole != AccountRole.FARMER) {
            throw new RestException(HttpStatus.FORBIDDEN, "Choose the farmer role");
        }
        return getProfile(email);
    }

    @Override
    public FarmerResponse getProfile(String email) {
        return FarmerResponse.from(findFarmer(email));
    }

    @Override
    @Transactional
    public FarmerResponse updateProfile(String email, FarmerProfileRequest request) {
        Farmer farmer = findFarmer(email);
        if (farmer.getStatus() == VerificationStatus.Pending || farmer.getStatus() == VerificationStatus.Approved) {
            throw new RestException(HttpStatus.CONFLICT, "Refresh the profile before continuing");
        }

        farmer.setDisplayName(request.displayName().strip());
        farmer.setDistrict(optionalText(request.district()));
        farmer.setFarm(optionalText(request.farm()));
        return FarmerResponse.from(farmers.save(farmer));
    }

    private String optionalText(String value) {
        return value == null || value.isBlank() ? null : value.strip();
    }

    private Farmer findFarmer(String email) {
        return farmers.findByEmail(email)
                .orElseThrow(() -> new RestException(HttpStatus.NOT_FOUND, "Record not found"));
    }
}
