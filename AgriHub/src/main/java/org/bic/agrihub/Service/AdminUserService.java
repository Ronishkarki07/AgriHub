package org.bic.agrihub.Service;

import org.bic.agrihub.Models.AdminUserResponse;

import java.util.List;

public interface AdminUserService {
    List<AdminUserResponse> getUsers();

    void deleteUser(String code);
}
