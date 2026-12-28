package org.bic.agrihub.Repository;

import org.bic.agrihub.Entity.Farmer;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface FarmerRepository extends JpaRepository<Farmer, String> {
    Optional<Farmer> findByEmail(String email);

    List<Farmer> findBySubmissionIsNotNullOrderBySubmittedAtAsc();
}
