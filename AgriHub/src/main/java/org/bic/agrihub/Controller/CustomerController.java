package org.bic.agrihub.Controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.bic.agrihub.Entity.AccountRole;
import org.bic.agrihub.Models.CustomerRegistrationRequest;
import org.bic.agrihub.Models.CustomerResponse;
import org.bic.agrihub.Service.CustomerService;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;

@RestController
@RequestMapping("/api/customer")
@RequiredArgsConstructor
public class CustomerController {
    private final CustomerService customers;

    @PostMapping("/register")
    public void register(@Valid @RequestBody CustomerRegistrationRequest request) {
        customers.register(request);
    }

    @PostMapping("/login")
    public CustomerResponse login(Principal user, @RequestParam AccountRole role) {
        return customers.login(user.getName(), role);
    }

    @GetMapping("/me")
    public CustomerResponse getProfile(Principal user) {
        return customers.getProfile(user.getName());
    }
}
