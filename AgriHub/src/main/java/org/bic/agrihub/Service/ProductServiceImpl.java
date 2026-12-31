package org.bic.agrihub.Service;

import lombok.RequiredArgsConstructor;
import org.bic.agrihub.Entity.AccountRole;
import org.bic.agrihub.Entity.Farmer;
import org.bic.agrihub.Entity.Product;
import org.bic.agrihub.Entity.VerificationStatus;
import org.bic.agrihub.Models.ProductRequest;
import org.bic.agrihub.Models.ProductResponse;
import org.bic.agrihub.Models.ProductUpdateRequest;
import org.bic.agrihub.Repository.FarmerRepository;
import org.bic.agrihub.Repository.ProductRepository;
import org.bic.agrihub.exception.RestException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional
public class ProductServiceImpl implements ProductService {
    private final ProductRepository products;
    private final FarmerRepository farmers;

    @Override
    public List<ProductResponse> list(String email) {
        Farmer farmer = verifiedFarmer(email);
        return products.findByFarmerOrderByIdDesc(farmer).stream()
                .map(ProductResponse::from).toList();
    }

    @Override
    public ProductResponse publish(String email, ProductRequest request) {
        Product product = new Product();
        product.setFarmer(verifiedFarmer(email));
        product.setName(request.name().strip());
        product.setCategory(request.category());
        product.setUnit(request.unit());
        product.setPrice(request.price());
        product.setStock(request.stock());
        return ProductResponse.from(products.save(product));
    }

    @Override
    public ProductResponse update(String email, Long id, ProductUpdateRequest request) {
        Farmer farmer = verifiedFarmer(email);
        Product product = products.findByIdAndFarmer(id, farmer)
                .orElseThrow(() -> new RestException(HttpStatus.NOT_FOUND, "Product not found"));
        product.setPrice(request.price());
        product.setStock(request.stock());
        return ProductResponse.from(products.save(product));
    }

    private Farmer verifiedFarmer(String email) {
        Farmer farmer = farmers.findForListingByEmail(email)
                .orElseThrow(() -> new RestException(HttpStatus.FORBIDDEN, "Farmer account required"));
        if (farmer.getRole() != AccountRole.FARMER || farmer.getStatus() != VerificationStatus.Approved) {
            throw new RestException(HttpStatus.FORBIDDEN, "Farmer verification is required");
        }
        return farmer;
    }
}
