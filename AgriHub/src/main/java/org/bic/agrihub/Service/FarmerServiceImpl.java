package org.bic.agrihub.Service;

import lombok.RequiredArgsConstructor;
import org.bic.agrihub.Entity.AccountRole;
import org.bic.agrihub.Entity.Farmer;
import org.bic.agrihub.Entity.VerificationStatus;
import org.bic.agrihub.Models.FarmerProfileRequest;
import org.bic.agrihub.Models.FarmerRegistrationRequest;
import org.bic.agrihub.Models.AdminUserResponse;
import org.bic.agrihub.Models.FarmerResponse;
import org.bic.agrihub.Repository.FarmerRepository;
import org.bic.agrihub.exception.RestException;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;
import java.util.Locale;

@Service
@RequiredArgsConstructor
public class FarmerServiceImpl implements FarmerService {
    private final FarmerRepository farmers;
    private final PasswordEncoder encoder;

    @Override
    public List<AdminUserResponse> getUsers() {
        return farmers.findAll().stream().map(AdminUserResponse::from).toList();
    }

    @Override
    public void register(FarmerRegistrationRequest request) {
        if (!request.hasStrongPassword()) {
            throw new RestException(HttpStatus.BAD_REQUEST,
                    "Use 8–16 characters with an uppercase letter, a number and a symbol.");
        }
        if (!request.password().equals(request.confirmPassword())) {
            throw new RestException(HttpStatus.BAD_REQUEST, "Passwords do not match.");
        }

        Farmer farmer = new Farmer();
        farmer.setRole(request.role() == null ? AccountRole.FARMER : request.role());
        farmer.setDisplayName(request.displayName().strip());
        farmer.setPhone(request.phone());
        farmer.setAge(request.age());
        farmer.setRegisteredAt(Instant.now());
        if (farmer.getRole() == AccountRole.FARMER) {
            farmer.setFarm(optionalText(request.farm()));
        }
        farmer.setEmail(request.email().toLowerCase(Locale.ROOT));
        farmer.setPasswordHash(encoder.encode(request.password()));
        farmers.saveAndFlush(farmer);
    }

    @Override
    public FarmerResponse login(String email, AccountRole selectedRole) {
        Farmer farmer = findFarmer(email);
        if (!farmer.canSignInAs(selectedRole)) {
            throw new RestException(HttpStatus.FORBIDDEN, "Select the role registered to this account");
        }
        return FarmerResponse.from(farmer);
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
