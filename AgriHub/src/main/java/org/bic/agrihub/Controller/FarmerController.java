package org.bic.agrihub.Controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.bic.agrihub.Entity.AccountRole;
import org.bic.agrihub.Models.FarmerProfileRequest;
import org.bic.agrihub.Models.FarmerRegistrationRequest;
import org.bic.agrihub.Models.FarmerResponse;
import org.bic.agrihub.Models.VerificationRequest;
import org.bic.agrihub.Service.FarmerService;
import org.bic.agrihub.Service.SubmissionService;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;

@RestController
@RequestMapping("/api/farmer")
@RequiredArgsConstructor
public class FarmerController {
    private final FarmerService farmerService;
    private final SubmissionService submissionService;

    @PostMapping("/register")
    public void register(@Valid @RequestBody FarmerRegistrationRequest request) {
        farmerService.register(request);
    }

    @PostMapping("/login")
    public FarmerResponse login(Principal user, @RequestParam AccountRole role) {
        return farmerService.login(user.getName(), role);
    }

    @GetMapping("/me")
    public FarmerResponse getProfile(Principal user) {
        return farmerService.getProfile(user.getName());
    }

    @PutMapping("/me")
    public FarmerResponse updateProfile(Principal user, @Valid @RequestBody FarmerProfileRequest request) {
        return farmerService.updateProfile(user.getName(), request);
    }

    @PostMapping("/verification")
    public FarmerResponse submit(Principal user, @Valid @ModelAttribute VerificationRequest request) {
        return submissionService.submit(user.getName(), request);
    }
}
