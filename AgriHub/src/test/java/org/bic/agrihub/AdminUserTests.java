package org.bic.agrihub;

import org.bic.agrihub.Entity.*;
import org.bic.agrihub.Models.ProductRequest;
import org.bic.agrihub.Repository.EvidenceRepository;
import org.bic.agrihub.Repository.FarmerRepository;
import org.bic.agrihub.Repository.ProductRepository;
import org.bic.agrihub.Service.ProductService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;

import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.*;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@Transactional
class AdminUserTests {
    private static final String URL = "/api/admin/users/{code}";
    @Autowired private FarmerRepository users;
    @Autowired private EvidenceRepository documents;
    @Autowired private ProductRepository products;
    @Autowired private ProductService listings;
    private MockMvc mvc;

    @BeforeEach
    void setup(@Autowired WebApplicationContext context) {
        mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    }

    private Farmer account(String email, AccountRole role) {
        Farmer user = new Farmer();
        user.setEmail(email);
        user.setRole(role);
        if (role == AccountRole.FARMER) {
            user.setSubmission(documents.save(new Evidence()).getId());
            user.setStatus(VerificationStatus.Approved);
        }
        return users.saveAndFlush(user);
    }

    @Test
    void onlyAnAdminWithCsrfCanDeleteAConsumer() throws Exception {
        String code = account("buyer@example.org", AccountRole.CONSUMER).getCode();
        mvc.perform(delete(URL, code).with(user("admin").roles("ADMIN")))
                .andExpect(status().isForbidden());
        for (AccountRole role : AccountRole.values()) {
            mvc.perform(delete(URL, code).with(user("mobile").roles(role.name())).with(csrf()))
                    .andExpect(status().isForbidden());
        }
        assertTrue(users.existsById(code));
        mvc.perform(delete(URL, code).with(user("admin").roles("ADMIN")).with(csrf()))
                .andExpect(status().isNoContent());
        assertFalse(users.existsById(code));
    }

    @Test
    void removesOnlyTheSelectedFarmersDocumentsAndProducts() throws Exception {
        Farmer owner = account("owner@example.org", AccountRole.FARMER);
        Farmer other = account("neighbor@example.org", AccountRole.FARMER);
        var tomato = new ProductRequest("Tomato", "Vegetables", "kg", BigDecimal.TEN, 5);
        var removed = listings.publish(owner.getEmail(), tomato);
        var kept = listings.publish(other.getEmail(), tomato);

        mvc.perform(delete(URL, owner.getCode()).with(user("admin").roles("ADMIN")).with(csrf()))
                .andExpect(status().isNoContent());
        users.flush();
        assertFalse(users.existsById(owner.getCode()));
        assertFalse(products.existsById(removed.id()));
        assertFalse(documents.existsById(owner.getSubmission()));
        assertTrue(users.existsById(other.getCode()));
        assertTrue(products.existsById(kept.id()));
        assertTrue(documents.existsById(other.getSubmission()));
    }

    @Test
    void missingUserReturnsNotFound() throws Exception {
        mvc.perform(delete(URL, "missing").with(user("admin").roles("ADMIN")).with(csrf()))
                .andExpect(status().isNotFound());
    }
}
