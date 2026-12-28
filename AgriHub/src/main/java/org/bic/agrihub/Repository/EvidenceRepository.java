package org.bic.agrihub.Repository;

import org.bic.agrihub.Entity.Evidence;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface EvidenceRepository extends JpaRepository<Evidence, UUID> {
}
