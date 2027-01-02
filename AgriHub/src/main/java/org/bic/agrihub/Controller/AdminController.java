package org.bic.agrihub.Controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.bic.agrihub.Models.AdminUserResponse;
import org.bic.agrihub.Models.FarmerResponse;
import org.bic.agrihub.Models.ReviewDecisionRequest;
import org.bic.agrihub.Service.AdminUserService;
import org.bic.agrihub.Service.ReviewService;
import org.springframework.http.CacheControl;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.web.csrf.CsrfToken;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/admin")
@RequiredArgsConstructor
public class AdminController {
    private final ReviewService reviewService;
    private final AdminUserService userService;

    @GetMapping("/users")
    public List<AdminUserResponse> users() {
        return userService.getUsers();
    }

    @DeleteMapping("/users/{code}")
    public ResponseEntity<Void> deleteUser(@PathVariable String code) {
        userService.deleteUser(code);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/token")
    public String token(CsrfToken csrf) {
        return csrf.getToken();
    }

    @GetMapping("/requests")
    public List<FarmerResponse> getRequests() {
        return reviewService.getRequests();
    }

    @GetMapping("/documents/{id}/{kind:kisan|citizenship|citizenshipFront|citizenshipBack}")
    public ResponseEntity<byte[]> document(@PathVariable UUID id, @PathVariable String kind) {
        byte[] image = reviewService.getDocument(id, kind);
        MediaType type = image[0] == (byte) 0x89 ? MediaType.IMAGE_PNG : MediaType.IMAGE_JPEG;
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).contentType(type).body(image);
    }

    @PostMapping("/requests/{code}")
    public FarmerResponse review(@PathVariable String code, @Valid @RequestBody ReviewDecisionRequest request) {
        return reviewService.review(code, request);
    }
}
