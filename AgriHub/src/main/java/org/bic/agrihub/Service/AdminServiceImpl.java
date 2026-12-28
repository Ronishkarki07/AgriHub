package org.bic.agrihub.Service;

import lombok.RequiredArgsConstructor;
import org.bic.agrihub.Entity.Admin;
import org.bic.agrihub.Repository.AdminRepository;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Locale;
import java.util.Optional;

@Service
@RequiredArgsConstructor
public class AdminServiceImpl implements AdminService {
    private final AdminRepository admins;
    private final PasswordEncoder encoder;

    @Override
    public Optional<Admin> findByEmail(String email) {
        return admins.findByEmail(email.strip().toLowerCase(Locale.ROOT));
    }

    @Override
    @Transactional
    public void createFirstAdmin(String email, String password) {
        if (admins.count() > 0) {
            throw new IllegalStateException("Admin setup has already been completed.");
        }
        if (email == null || !email.strip().matches("[^\\s@:]+@[^\\s@:]+\\.[^\\s@:]+") || email.strip().length() > 200) {
            throw new IllegalArgumentException("Enter a valid admin email.");
        }
        if (password == null || password.isBlank() || password.length() < 8) {
            throw new IllegalArgumentException("Enter an admin password with at least 8 characters.");
        }
        admins.save(new Admin(email, encoder.encode(password)));
    }
}
