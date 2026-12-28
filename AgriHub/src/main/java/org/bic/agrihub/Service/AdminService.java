package org.bic.agrihub.Service;

import org.bic.agrihub.Entity.Admin;

import java.util.Optional;

public interface AdminService {
    Optional<Admin> findByEmail(String email);

    void createFirstAdmin(String email, String password);
}
