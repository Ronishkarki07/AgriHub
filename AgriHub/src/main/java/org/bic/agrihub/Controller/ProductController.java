package org.bic.agrihub.Controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.bic.agrihub.Models.ProductRequest;
import org.bic.agrihub.Models.ProductResponse;
import org.bic.agrihub.Models.ProductUpdateRequest;
import org.bic.agrihub.Service.ProductService;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import java.util.List;

@RestController
@RequestMapping("/api/farmer/products")
@RequiredArgsConstructor
public class ProductController {
    private final ProductService products;

    @GetMapping
    public List<ProductResponse> list(Principal user) {
        return products.list(user.getName());
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public ProductResponse publish(Principal user, @Valid @RequestBody ProductRequest request) {
        return products.publish(user.getName(), request);
    }

    @PutMapping("/{id}")
    public ProductResponse update(Principal user, @PathVariable Long id,
                                  @Valid @RequestBody ProductUpdateRequest request) {
        return products.update(user.getName(), id, request);
    }
}
