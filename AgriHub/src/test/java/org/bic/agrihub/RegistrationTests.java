package org.bic.agrihub;

import org.bic.agrihub.Repository.FarmerRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.web.servlet.MockMvc;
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
            {"displayName":"  Sita  ","age":29,"email":"sita@example.org",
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
}
