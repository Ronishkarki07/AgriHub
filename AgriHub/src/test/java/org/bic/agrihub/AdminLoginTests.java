package org.bic.agrihub;

import org.bic.agrihub.Repository.AdminRepository;
import org.bic.agrihub.Service.AdminService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;

import java.util.regex.Pattern;

import static org.hamcrest.Matchers.containsString;
import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.httpBasic;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.user;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@Transactional
class AdminLoginTests {
    private static final String EMAIL = "Reviewer@example.org";
    private static final String PASSWORD = "Review#42";
    @Autowired private AdminService adminService;
    @Autowired private AdminRepository admins;
    @Autowired private PasswordEncoder encoder;
    private MockMvc mvc;

    @BeforeEach
    void setup(@Autowired WebApplicationContext context) {
        mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
        adminService.createFirstAdmin(EMAIL, PASSWORD);
    }

    @Test
    void setupStoresOnlyAHashAndCannotReplaceAnExistingAdmin() {
        var admin = admins.findByEmail("reviewer@example.org").orElseThrow();
        assertNotEquals(PASSWORD, admin.getPasswordHash());
        assertTrue(encoder.matches(PASSWORD, admin.getPasswordHash()));
        assertTrue(admin.isActive());
        assertNotNull(admin.getCreatedAt());
        assertThrows(IllegalStateException.class,
                () -> adminService.createFirstAdmin("another@example.org", "Other#42"));
        assertEquals(1, admins.count());
    }

    @Test
    void signInReadsCurrentAccountStateAndRejectsTheOldUsername() throws Exception {
        mvc.perform(post("/login").with(csrf()).param("username", "admin").param("password", PASSWORD))
                .andExpect(redirectedUrl("/login?error"));
        mvc.perform(get("/api/farmer/me").with(httpBasic(EMAIL, PASSWORD)))
                .andExpect(status().isUnauthorized());
        mvc.perform(get("/api/admin/users").with(httpBasic("reviewer@example.org", PASSWORD)))
                .andExpect(status().isOk())
                .andExpect(content().json("[]"));

        var admin = adminService.findByEmail(EMAIL).orElseThrow();
        admin.setActive(false);
        admins.saveAndFlush(admin);
        mvc.perform(post("/login").with(csrf()).param("username", EMAIL).param("password", PASSWORD))
                .andExpect(redirectedUrl("/login?error"));
        mvc.perform(get("/api/admin/users").with(httpBasic(EMAIL, PASSWORD)))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void loginFormIssuesCsrfAndCreatesAnAdminSession() throws Exception {
        var session = new MockHttpSession();
        var page = mvc.perform(get("/login").session(session))
                .andExpect(status().isOk())
                .andExpect(content().string(containsString("AgriHub Admin Panel")))
                .andExpect(content().string(containsString("type=\"email\"")))
                .andReturn().getResponse().getContentAsString();
        var token = Pattern.compile("name=\"_csrf\" value=\"([^\"]+)\"").matcher(page);
        assertTrue(token.find());
        mvc.perform(get("/admin-assets/login.css")).andExpect(status().isOk());
        mvc.perform(get("/admin-assets/icons/logo20.svg")).andExpect(status().isOk());
        mvc.perform(post("/login").session(session)
                        .param("username", EMAIL).param("password", PASSWORD)
                        .param("_csrf", token.group(1)))
                .andExpect(redirectedUrl("/admin.html"));
        mvc.perform(get("/admin.html").session(session)).andExpect(status().isOk());
        mvc.perform(get("/api/admin/users").session(session)).andExpect(status().isOk());
        var logoutToken = mvc.perform(get("/api/admin/token").session(session))
                .andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
        mvc.perform(post("/logout").session(session).accept("application/json").param("_csrf", logoutToken))
                .andExpect(status().isNoContent());
        assertTrue(session.isInvalid());
    }

    @Test
    void userDirectoryAndLoginAreProtected() throws Exception {
        mvc.perform(get("/admin.html").accept("text/html")).andExpect(redirectedUrl("/login"));
        mvc.perform(get("/api/admin/users").with(user("farmer").roles("FARMER")))
                .andExpect(status().isForbidden());
        mvc.perform(post("/login").param("username", EMAIL).param("password", PASSWORD))
                .andExpect(status().isForbidden());
        mvc.perform(post("/login").with(csrf()).param("username", EMAIL).param("password", "wrong"))
                .andExpect(redirectedUrl("/login?error"));
        mvc.perform(post("/api/farmer/register").header("X-AgriHub-Client","flutter").contentType("application/json")
                .content("""
                        {"email":"farmer@example.org","displayName":"Farmer","age":28,"phone":"9841234567",
                         "password":"Garden#3","confirmPassword":"Garden#3"}
                        """)).andExpect(status().isOk());
        mvc.perform(post("/login").with(csrf()).param("username", "farmer@example.org").param("password", "Garden#3"))
                .andExpect(redirectedUrl("/login?error"));
        mvc.perform(get("/api/admin/users").with(httpBasic(EMAIL, PASSWORD)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[*].passwordHash").doesNotExist())
                .andExpect(jsonPath("$[*].registeredAt").isNotEmpty());
    }
}
