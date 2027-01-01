package org.bic.agrihub;

import org.bic.agrihub.Repository.FarmerRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;

import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.httpBasic;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@Transactional
class RegistrationTests {
    private static final String VALID = """
            {"displayName":"  Sita  ","age":29,"email":"sita@example.org","phone":"9841234567",
             "password":"Garden#3","confirmPassword":"Garden#3"}
            """;
    private MockMvc mvc;
    @Autowired private FarmerRepository farmers;

    @BeforeEach
    void setUp(@Autowired WebApplicationContext context) {
        mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    }

    private void register(String json, int statusCode) throws Exception {
        mvc.perform(post("/api/farmer/register").header("X-AgriHub-Client", "flutter")
                .contentType("application/json").content(json)).andExpect(status().is(statusCode));
    }

    @Test
    void rejectsMissingFieldsAndWeakPasswords() throws Exception {
        register(VALID.replace("}", ",\"role\":\"ADMIN\"}"), 400);
        for (String weak : new String[]{"Aa!1234", "Abcdefghijklmn#12", "garden#3", "Garden34", "Garden 3", "Garden##"}) {
            register(VALID.replace("Garden#3", weak), 400);
        }
        register(VALID.replace("  Sita  ", " "), 400);
        register(VALID.replace("sita@example.org", "bad-address"), 400);
        for (String invalid : new String[]{"null", "0", "-5", "25.1"}) {
            register(VALID.replace("29", invalid), 400);
        }
        register(VALID.replace("confirmPassword", "other"), 400);
        register(VALID.replaceFirst("Garden#3", "Garden#4"), 400);
        assertTrue(farmers.findByEmail("sita@example.org").isEmpty());
    }

    @Test
    void farmerCanRegisterWithoutFarmAndSignIn() throws Exception {
        register(VALID, 200);
        assertNotEquals("Garden#3", farmers.findByEmail("sita@example.org").orElseThrow().getPasswordHash());
        mvc.perform(get("/api/farmer/me").with(httpBasic("sita@example.org", "Garden#3")))
                .andExpect(status().isOk()).andExpect(jsonPath("$.displayName").value("Sita"))
                .andExpect(jsonPath("$.age").value(29)).andExpect(jsonPath("$.farm").doesNotExist())
                .andExpect(jsonPath("$.role").value("FARMER"))
                .andExpect(jsonPath("$.password").doesNotExist()).andExpect(jsonPath("$.confirmPassword").doesNotExist());
    }

    @Test
    void acceptsSixteenCharactersAndTrimsFarmName() throws Exception {
        register(VALID.replace("Garden#3", "Garden#312345678").replace("}", ",\"farm\":\" Hill Farm \"}"), 200);
        assertEquals("Hill Farm", farmers.findByEmail("sita@example.org").orElseThrow().getFarm());
    }

    @Test
    void consumerCannotSubmitFarmerDocuments() throws Exception {
        register(VALID.replace("}", ",\"role\":\"CONSUMER\"}"), 200);
        var login = httpBasic("sita@example.org", "Garden#3");
        mvc.perform(get("/api/farmer/me").with(login)).andExpect(jsonPath("$.role").value("CONSUMER"));
        mvc.perform(post("/api/farmer/verification").with(login).header("X-AgriHub-Client", "flutter"))
                .andExpect(status().isForbidden());
    }

    private ResultActions login(
            String identifier, String password, String role) throws Exception {
        return mvc.perform(post("/api/farmer/login").param("role", role)
                .header("X-AgriHub-Client", "flutter").with(httpBasic(identifier, password)));
    }

    @Test
    void consumerCanSignInWithPhoneOrEmailButCannotUseFarmerActions() throws Exception {
        register(VALID.replace("9841234567", "+977 9841-234567").replace("}", ",\"role\":\"CONSUMER\"}"), 200);
        for (String identifier : new String[]{"9841234567", "+9779841234567", "SITA@example.org"}) {
            login(identifier, "Garden#3", "CONSUMER").andExpect(status().isOk())
                    .andExpect(jsonPath("$.role").value("CONSUMER"))
                    .andExpect(jsonPath("$.email").value("sita@example.org"))
                    .andExpect(jsonPath("$.passwordHash").doesNotExist());
        }
        login("9841234567", "Garden#3", "FARMER").andExpect(status().isForbidden());
        login("9841234567", "wrong", "CONSUMER").andExpect(status().isUnauthorized());
        mvc.perform(get("/api/farmer/products").with(httpBasic("9841234567", "Garden#3")))
                .andExpect(status().isForbidden());
    }

    @Test
    void loginRequiresValidCredentialsAndAnExistingRole() throws Exception {
        register(VALID, 200);
        // Accounts created before phone registration still support email login.
        var legacy = farmers.findByEmail("sita@example.org").orElseThrow();
        legacy.setPhone(null);
        farmers.saveAndFlush(legacy);
        login("sita@example.org", "Garden#3", "FARMER").andExpect(status().isOk());
        login("sita@example.org", "Garden#3", "CONSUMER").andExpect(status().isForbidden());
        login("sita@example.org", "Garden#3", "ADMIN").andExpect(status().isBadRequest());
        login("9841234567", "Garden#3", "FARMER").andExpect(status().isUnauthorized());
        mvc.perform(post("/api/farmer/login").param("role", "CONSUMER")
                .header("X-AgriHub-Client", "flutter")).andExpect(status().isUnauthorized());
    }

    @Test
    void bothRolesRequireAPhoneNumberAtRegistration() throws Exception {
        for (String role : new String[]{"FARMER", "CONSUMER"}) {
            String request = VALID.replace("}", ",\"role\":\"" + role + "\"}");
            register(request.replace("\"phone\":\"9841234567\",", ""), 400);
            register(request.replace("\"9841234567\"", "null"), 400);
            register(request.replace("9841234567", ""), 400);
            register(request.replace("9841234567", "   "), 400);
        }
        assertTrue(farmers.findByEmail("sita@example.org").isEmpty());
    }

    @Test
    void registrationChecksPhoneFormatAndUniquenessAcrossRoles() throws Exception {
        register(VALID.replace("9841234567", "1234"), 400);
        register(VALID, 200);
        login("+9779841234567", "Garden#3", "FARMER").andExpect(status().isOk());
        register(VALID.replace("sita@", "second@").replace("9841234567", "+977 9841234567")
                .replace("}", ",\"role\":\"CONSUMER\"}"), 409);
    }
}
