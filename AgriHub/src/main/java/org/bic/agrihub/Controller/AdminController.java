package org.bic.agrihub.Controller;

import lombok.RequiredArgsConstructor;
import org.bic.agrihub.Models.AdminUserResponse;
import org.bic.agrihub.Service.FarmerService;
import org.springframework.security.web.csrf.CsrfToken;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/admin")
@RequiredArgsConstructor
public class AdminController {
    private final FarmerService farmerService;

    @GetMapping("/users")
    public List<AdminUserResponse> users() {
        return farmerService.getUsers();
    }

    @GetMapping("/token")
    public String token(CsrfToken csrf) {
        return csrf.getToken();
    }
}
