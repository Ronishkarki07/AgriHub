package org.bic.agrihub.Service;

import org.bic.agrihub.Models.ProductRequest;
import org.bic.agrihub.Models.ProductResponse;
import org.bic.agrihub.Models.ProductUpdateRequest;

import java.util.List;

public interface ProductService {
    List<ProductResponse> list(String email);
    ProductResponse publish(String email, ProductRequest request);
    ProductResponse update(String email, Long id, ProductUpdateRequest request);
}
