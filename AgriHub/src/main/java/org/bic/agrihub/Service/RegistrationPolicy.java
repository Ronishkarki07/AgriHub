package org.bic.agrihub.Service;

import lombok.RequiredArgsConstructor;
import org.bic.agrihub.Repository.CustomerRepository;
import org.bic.agrihub.Repository.FarmerRepository;
import org.bic.agrihub.exception.RestException;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class RegistrationPolicy {
    private final FarmerRepository farmers;
    private final CustomerRepository customers;
    private final PasswordEncoder encoder;

    public String validateAndHash(String email, String phone, String password, String confirmation) {
        if (!isStrong(password)) {
            throw new RestException(HttpStatus.BAD_REQUEST,
                    "Use 8–16 characters with an uppercase letter, a number and a symbol.");
        }
        if (!password.equals(confirmation)) {
            throw new RestException(HttpStatus.BAD_REQUEST, "Passwords do not match.");
        }
        // Registration runs in a serializable transaction to enforce uniqueness across both tables.
        if (farmers.existsByEmailOrPhone(email, phone) || customers.existsByEmailOrPhone(email, phone)) {
            throw new RestException(HttpStatus.CONFLICT, "Email or phone number already registered");
        }
        return encoder.encode(password);
    }

    private boolean isStrong(String password) {
        int length = password.codePointCount(0, password.length());
        return length >= 8 && length <= 16
                && password.matches("(?s).*\\p{Lu}.*")
                && password.matches("(?s).*[0-9].*")
                && password.matches("(?s).*[\\p{P}\\p{S}].*");
    }
}
