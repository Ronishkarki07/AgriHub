package org.bic.agrihub.Controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.bic.agrihub.Models.FarmerProfileRequest;
import org.bic.agrihub.Models.FarmerRegistrationRequest;
import org.bic.agrihub.Models.FarmerResponse;
import org.bic.agrihub.Service.FarmerService;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;

@RestController
@RequestMapping("/api/farmer")
@RequiredArgsConstructor
public class FarmerController {
    private final FarmerService farmerService;

    @PostMapping("/register")
    public void register(@Valid @RequestBody FarmerRegistrationRequest request) {
        farmerService.register(request);
    }

    @GetMapping("/me")
    public FarmerResponse getProfile(Principal user) {
        return farmerService.getProfile(user.getName());
    }

    @PutMapping("/me")
    public FarmerResponse updateProfile(Principal user, @Valid @RequestBody FarmerProfileRequest request) {
        return farmerService.updateProfile(user.getName(), request);
    }
}
