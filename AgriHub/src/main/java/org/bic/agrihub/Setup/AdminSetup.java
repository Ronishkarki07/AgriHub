package org.bic.agrihub.Setup;

import lombok.RequiredArgsConstructor;
import org.bic.agrihub.Service.AdminService;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.context.annotation.Profile;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

@Component
@Profile("setup-admin")
@RequiredArgsConstructor
public class AdminSetup implements ApplicationRunner {
    private final AdminService admins;
    private final Environment environment;

    @Override
    public void run(ApplicationArguments args) {
        admins.createFirstAdmin(
                environment.getRequiredProperty("AGRIHUB_SETUP_EMAIL"),
                environment.getRequiredProperty("AGRIHUB_SETUP_PASSWORD"));
        System.out.println("The first admin account was created.");
    }
}
