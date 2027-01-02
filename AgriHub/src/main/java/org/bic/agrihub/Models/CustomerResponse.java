package org.bic.agrihub.Models;

import org.bic.agrihub.Entity.AccountRole;
import org.bic.agrihub.Entity.Customer;

public record CustomerResponse(
        String code, String email, String displayName, Integer age, AccountRole role, String status
) {
    public static CustomerResponse from(Customer customer) {
        return new CustomerResponse(customer.getCode(), customer.getEmail(), customer.getDisplayName(),
                customer.getAge(), AccountRole.CONSUMER, "Registered");
    }
}
