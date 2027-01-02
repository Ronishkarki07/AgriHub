package org.bic.agrihub.Service;

import lombok.RequiredArgsConstructor;
import org.bic.agrihub.Entity.Farmer;
import org.bic.agrihub.Models.AdminUserResponse;
import org.bic.agrihub.Repository.CustomerRepository;
import org.bic.agrihub.Repository.EvidenceRepository;
import org.bic.agrihub.Repository.FarmerRepository;
import org.bic.agrihub.Repository.ProductRepository;
import org.bic.agrihub.exception.RestException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;

@Service
@RequiredArgsConstructor
public class AdminUserServiceImpl implements AdminUserService {
    private final FarmerRepository farmers;
    private final CustomerRepository customers;
    private final ProductRepository products;
    private final EvidenceRepository documents;

    @Override
    public List<AdminUserResponse> getUsers() {
        List<AdminUserResponse> users = new ArrayList<>();
        farmers.findAll().forEach(farmer -> users.add(AdminUserResponse.from(farmer)));
        customers.findAll().forEach(customer -> users.add(AdminUserResponse.from(customer)));
        return users;
    }

    @Override
    @Transactional
    public void deleteUser(String code) {
        var customer = customers.findById(code);
        if (customer.isPresent()) {
            customers.delete(customer.get());
            return;
        }
        Farmer user = farmers.findForDeletionByCode(code)
                .orElseThrow(() -> new RestException(HttpStatus.NOT_FOUND, "User not found"));
        products.deleteByFarmer(user);
        if (user.getSubmission() != null) {
            documents.deleteById(user.getSubmission());
        }
        farmers.delete(user);
    }
}
