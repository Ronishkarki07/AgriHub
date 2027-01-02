package org.bic.agrihub.Repository;

import jakarta.persistence.LockModeType;
import org.bic.agrihub.Entity.Farmer;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;

import java.util.List;
import java.util.Optional;

public interface FarmerRepository extends JpaRepository<Farmer, String> {
    Optional<Farmer> findByEmail(String email);

    Optional<Farmer> findByPhone(String phone);

    boolean existsByEmailOrPhone(String email, String phone);

    // Keep the verification status stable until the listing transaction finishes.
    @Lock(LockModeType.PESSIMISTIC_READ)
    Optional<Farmer> findForListingByEmail(String email);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    Optional<Farmer> findForDeletionByCode(String code);

    List<Farmer> findBySubmissionIsNotNullOrderBySubmittedAtAsc();
}
