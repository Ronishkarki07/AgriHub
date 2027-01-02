package org.bic.agrihub.Repository;

import org.bic.agrihub.Entity.Farmer;
import org.bic.agrihub.Entity.Product;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface ProductRepository extends JpaRepository<Product, Long> {
    List<Product> findByFarmerOrderByIdDesc(Farmer farmer);
    Optional<Product> findByIdAndFarmer(Long id, Farmer farmer);
    void deleteByFarmer(Farmer farmer);
}
