package org.bic.agrihub;

import org.bic.agrihub.Repository.CustomerRepository;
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

import static org.hamcrest.Matchers.matchesPattern;
import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.httpBasic;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.user;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@Transactional
class RegistrationTests {
    private static final String UUID_PATTERN = "[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}";
    private static final String VALID = """
            {"displayName":"  Sita  ","age":29,"email":"sita@example.org","phone":"9841234567",
             "password":"Garden#3","confirmPassword":"Garden#3"}
            """;
    private MockMvc mvc;
    @Autowired private FarmerRepository farmers;
    @Autowired private CustomerRepository customers;

    @BeforeEach
    void setUp(@Autowired WebApplicationContext context) {
        mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    }

    private void register(String json, int statusCode) throws Exception {
        registerAt("/api/farmer/register", json, statusCode);
    }

    private void registerAt(String path, String json, int statusCode) throws Exception {
        mvc.perform(post(path).header("X-AgriHub-Client", "flutter")
                .contentType("application/json").content(json)).andExpect(status().is(statusCode));
    }

    @Test
    void registrationAcceptsLocalFlutterPortsAndRejectsOtherWebsites() throws Exception {
        for (String account : new String[]{"farmer", "customer"}) {
            String path = "/api/" + account + "/register";
            String json = VALID.replace("}", ",\"role\":\"CONSUMER\"}");
            boolean farmer = account.equals("farmer");
            String origin = farmer ? "http://localhost:52134" : "http://127.0.0.1:50988";
            String body = farmer ? VALID : json.replace("sita@", "buyer@").replace("9841234567", "9800000001");
            mvc.perform(post(path).header("Origin", "http://localhost.example.org:52134")
                    .header("X-AgriHub-Client", "flutter").contentType("application/json").content(body))
                    .andExpect(status().isForbidden())
                    .andExpect(header().doesNotExist("Access-Control-Allow-Origin"));
            mvc.perform(post(path).header("Origin", origin).header("X-AgriHub-Client", "flutter")
                    .contentType("application/json").content(body))
                    .andExpect(status().isOk())
                    .andExpect(header().string("Access-Control-Allow-Origin", origin));
        }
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
                .andExpect(jsonPath("$.code").value(matchesPattern("AH-F" + UUID_PATTERN)))
                .andExpect(jsonPath("$.password").doesNotExist()).andExpect(jsonPath("$.confirmPassword").doesNotExist());
    }

    @Test
    void acceptsSixteenCharactersAndTrimsFarmName() throws Exception {
        register(VALID.replace("Garden#3", "Garden#312345678").replace("}", ",\"farm\":\" Hill Farm \"}"), 200);
        assertEquals("Hill Farm", farmers.findByEmail("sita@example.org").orElseThrow().getFarm());
    }

    @Test
    void consumerCannotSubmitFarmerDocuments() throws Exception {
        registerAt("/api/customer/register", VALID.replace("}", ",\"role\":\"CONSUMER\"}"), 200);
        var login = httpBasic("sita@example.org", "Garden#3");
        mvc.perform(get("/api/customer/me").with(login)).andExpect(jsonPath("$.role").value("CONSUMER"));
        mvc.perform(get("/api/farmer/me").with(login)).andExpect(status().isForbidden());
        mvc.perform(post("/api/farmer/verification").with(login).header("X-AgriHub-Client", "flutter"))
                .andExpect(status().isForbidden());
    }

    private ResultActions login(
            String identifier, String password, String role) throws Exception {
        String path = role.equals("CONSUMER") ? "/api/customer/login" : "/api/farmer/login";
        return mvc.perform(post(path).param("role", role)
                .header("X-AgriHub-Client", "flutter").with(httpBasic(identifier, password)));
    }

    @Test
    void consumerCanSignInWithPhoneOrEmailButCannotUseFarmerActions() throws Exception {
        registerAt("/api/customer/register", VALID.replace("9841234567", "+977 9841-234567").replace("}", ",\"role\":\"CONSUMER\"}"), 200);
        assertTrue(farmers.findByEmail("sita@example.org").isEmpty());
        var customer = customers.findByPhone("9841234567").orElseThrow();
        assertNotEquals("Garden#3", customer.getPasswordHash());
        for (String identifier : new String[]{"9841234567", "+9779841234567", "SITA@example.org"}) {
            login(identifier, "Garden#3", "CONSUMER").andExpect(status().isOk())
                    .andExpect(jsonPath("$.role").value("CONSUMER"))
                    .andExpect(jsonPath("$.code").value(matchesPattern("AH-C" + UUID_PATTERN)))
                    .andExpect(jsonPath("$.email").value("sita@example.org"))
                    .andExpect(jsonPath("$.passwordHash").doesNotExist());
        }
        login("9841234567", "Garden#3", "FARMER").andExpect(status().isForbidden());
        login("9841234567", "wrong", "CONSUMER").andExpect(status().isUnauthorized());
        mvc.perform(get("/api/farmer/products").with(httpBasic("9841234567", "Garden#3")))
                .andExpect(status().isForbidden());
    }

    @Test
    void customerRegistrationValidatesTheRoleAndProtectsSharedIdentifiers() throws Exception {
        String path = "/api/customer/register";
        String customer = VALID.replace("}", ",\"role\":\"CONSUMER\"}");
        registerAt(path, VALID, 400);
        registerAt(path, customer.replace("CONSUMER", "FARMER"), 400);
        registerAt(path, customer.replace("Garden#3", "weak"), 400);
        registerAt(path, customer.replaceFirst("Garden#3", "Garden#4"), 400);
        register(customer, 400);
        registerAt(path, customer, 200);
        register(VALID.replace("9841234567", "9800000000").replace("sita@", "SITA@"), 409);
        register(VALID.replace("sita@", "other@"), 409);
        assertEquals(0, farmers.count());
        assertEquals(1, customers.count());
    }

    @Test
    void selectedRoleMustMatchBothTheEndpointAndCredentials() throws Exception {
        registerAt("/api/customer/register", VALID.replace("}", ",\"role\":\"CONSUMER\"}"), 200);
        var buyer = httpBasic("sita@example.org", "Garden#3");
        mvc.perform(post("/api/customer/login").with(buyer).header("X-AgriHub-Client", "flutter")
                .param("role", "FARMER")).andExpect(status().isForbidden());
        mvc.perform(post("/api/customer/login").with(buyer).header("X-AgriHub-Client", "flutter"))
                .andExpect(status().isBadRequest());
        register(VALID.replace("9841234567", "9800000000").replace("sita@", "owner@"), 200);
        mvc.perform(get("/api/customer/me").with(httpBasic("owner@example.org", "Garden#3")))
                .andExpect(status().isForbidden());
        mvc.perform(get("/api/admin/users").with(user("admin").roles("ADMIN")))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[*].role", org.hamcrest.Matchers.containsInAnyOrder("CONSUMER", "FARMER")))
                .andExpect(jsonPath("$[*].passwordHash").doesNotExist());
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
            String path = role.equals("CONSUMER") ? "/api/customer/register" : "/api/farmer/register";
            String request = VALID.replace("}", ",\"role\":\"" + role + "\"}");
            registerAt(path, request.replace("\"phone\":\"9841234567\",", ""), 400);
            registerAt(path, request.replace("\"9841234567\"", "null"), 400);
            registerAt(path, request.replace("9841234567", ""), 400);
            registerAt(path, request.replace("9841234567", "   "), 400);
        }
        assertTrue(farmers.findByEmail("sita@example.org").isEmpty());
    }

    @Test
    void registrationChecksPhoneFormatAndUniquenessAcrossRoles() throws Exception {
        register(VALID.replace("9841234567", "1234"), 400);
        register(VALID, 200);
        login("+9779841234567", "Garden#3", "FARMER").andExpect(status().isOk());
        registerAt("/api/customer/register", VALID.replace("sita@", "second@").replace("9841234567", "+977 9841234567")
                .replace("}", ",\"role\":\"CONSUMER\"}"), 409);
    }
}
