package org.bic.agrihub.Service;

import lombok.RequiredArgsConstructor;
import org.bic.agrihub.Entity.AccountRole;
import org.bic.agrihub.Entity.Customer;
import org.bic.agrihub.Models.CustomerRegistrationRequest;
import org.bic.agrihub.Models.CustomerResponse;
import org.bic.agrihub.Repository.CustomerRepository;
import org.bic.agrihub.exception.RestException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;

@Service
@RequiredArgsConstructor
public class CustomerServiceImpl implements CustomerService {
    private final CustomerRepository customers;
    private final RegistrationPolicy registration;

    @Override
    @Transactional(isolation = Isolation.SERIALIZABLE)
    public void register(CustomerRegistrationRequest request) {
        if (request.role() != AccountRole.CONSUMER) {
            throw new RestException(HttpStatus.BAD_REQUEST, "Choose the consumer role");
        }
        Customer customer = new Customer();
        customer.setEmail(request.email());
        customer.setPhone(request.phone());
        customer.setDisplayName(request.displayName().strip());
        customer.setAge(request.age());
        customer.setRegisteredAt(Instant.now());
        customer.setPasswordHash(registration.validateAndHash(request.email(), request.phone(),
                request.password(), request.confirmPassword()));
        customers.saveAndFlush(customer);
    }

    @Override
    public CustomerResponse login(String email, AccountRole selectedRole) {
        if (selectedRole != AccountRole.CONSUMER) {
            throw new RestException(HttpStatus.FORBIDDEN, "Choose the consumer role");
        }
        return getProfile(email);
    }

    @Override
    public CustomerResponse getProfile(String email) {
        return customers.findByEmail(email).map(CustomerResponse::from)
                .orElseThrow(() -> new RestException(HttpStatus.NOT_FOUND, "Customer not found"));
    }
}
