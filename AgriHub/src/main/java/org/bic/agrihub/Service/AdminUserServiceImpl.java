package org.bic.agrihub.Service;

import lombok.RequiredArgsConstructor;
import org.bic.agrihub.Entity.Farmer;
import org.bic.agrihub.Models.AdminUserResponse;
import org.bic.agrihub.Repository.EvidenceRepository;
import org.bic.agrihub.Repository.FarmerRepository;
import org.bic.agrihub.Repository.ProductRepository;
import org.bic.agrihub.exception.RestException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class AdminUserServiceImpl implements AdminUserService {
    private final FarmerRepository users;
    private final ProductRepository products;
    private final EvidenceRepository documents;

    @Override
    public List<AdminUserResponse> getUsers() {
        return users.findAll().stream().map(AdminUserResponse::from).toList();
    }

    @Override
    @Transactional
    public void deleteUser(String code) {
        Farmer user = users.findForDeletionByCode(code)
                .orElseThrow(() -> new RestException(HttpStatus.NOT_FOUND, "User not found"));
        products.deleteByFarmer(user);
        if (user.getSubmission() != null) {
            documents.deleteById(user.getSubmission());
        }
        users.delete(user);
    }
}
