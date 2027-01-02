package org.bic.agrihub.Service;

import lombok.RequiredArgsConstructor;
import org.bic.agrihub.Entity.AccountRole;
import org.bic.agrihub.Models.AccountIdentifier;
import org.bic.agrihub.Repository.CustomerRepository;
import org.bic.agrihub.Repository.FarmerRepository;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class MobileAccountLookup {
    private final FarmerRepository farmers;
    private final CustomerRepository customers;

    public UserDetails load(String identifier) {
        boolean email = identifier.contains("@");
        String value = email ? AccountIdentifier.normalizeEmail(identifier)
                : AccountIdentifier.normalizePhone(identifier);
        if (value == null) throw new UsernameNotFoundException("Invalid identifier");

        // Only the table that owns the credentials determines the granted role.
        var farmer = email ? farmers.findByEmail(value) : farmers.findByPhone(value);
        if (farmer.isPresent()) {
            var account = farmer.get();
            return principal(account.getEmail(), account.getPasswordHash(), AccountRole.FARMER);
        }
        var customer = (email ? customers.findByEmail(value) : customers.findByPhone(value))
                .orElseThrow(() -> new UsernameNotFoundException("Account not found"));
        return principal(customer.getEmail(), customer.getPasswordHash(), AccountRole.CONSUMER);
    }

    private UserDetails principal(String email, String hash, AccountRole role) {
        return User.withUsername(email).password(hash).roles(role.name()).build();
    }
}
