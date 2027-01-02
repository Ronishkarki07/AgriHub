package org.bic.agrihub.Service;

import org.bic.agrihub.Entity.AccountRole;
import org.bic.agrihub.Models.CustomerRegistrationRequest;
import org.bic.agrihub.Models.CustomerResponse;

public interface CustomerService {
    void register(CustomerRegistrationRequest request);

    CustomerResponse login(String email, AccountRole selectedRole);

    CustomerResponse getProfile(String email);
}
