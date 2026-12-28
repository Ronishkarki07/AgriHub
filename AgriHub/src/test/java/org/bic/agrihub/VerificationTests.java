package org.bic.agrihub;

import org.bic.agrihub.Entity.Farmer;
import org.bic.agrihub.Repository.FarmerRepository;
import org.bic.agrihub.Service.AdminService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.RequestPostProcessor;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.util.UUID;

import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.httpBasic;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
class VerificationTests {
    private static final String EMAIL = "sample@example.org";
    private static final String ADMIN_EMAIL = "review@example.org";
    private static final String ADMIN_TEST_PASSWORD = "Review#12";
    private final RequestPostProcessor farmer = httpBasic(EMAIL, "Test#123");
    private final RequestPostProcessor admin = httpBasic(ADMIN_EMAIL, ADMIN_TEST_PASSWORD);

    @Autowired
    private AdminService adminService;
    @Autowired
    private FarmerRepository farmers;
    private MockMvc mvc;

    @BeforeEach
    void setUp(@Autowired WebApplicationContext context) {
        mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    }

    @Test
    void onlyFarmerRoutesAcceptTheFlutterOrigin() throws Exception {
        mvc.perform(options("/api/farmer/me")
                        .header("Origin", "http://localhost:8095")
                        .header("Access-Control-Request-Method", "PUT"))
                .andExpect(status().isOk())
                .andExpect(header().string("Access-Control-Allow-Origin", "http://localhost:8095"));

        mvc.perform(options("/api/admin/requests")
                        .header("Origin", "http://localhost:8095")
                        .header("Access-Control-Request-Method", "GET"))
                .andExpect(header().doesNotExist("Access-Control-Allow-Origin"))
                .andExpect(status().isForbidden());
    }

    @Test
    @Transactional
    void farmerCanCorrectRejectedDocumentsAndReceiveApproval() throws Exception {
        adminService.createFirstAdmin(ADMIN_EMAIL, ADMIN_TEST_PASSWORD);
        createProfile();
        submitDocuments(200);
        submitDocuments(409);

        Farmer first = farmers.findByEmail(EMAIL).orElseThrow();
        UUID firstSubmission = first.getSubmission();
        String requestUrl = "/api/admin/requests/" + first.getCode();
        String documentUrl = "/api/admin/documents/" + firstSubmission + "/kisan";
        mvc.perform(get(documentUrl).with(farmer)).andExpect(status().isUnauthorized());
        mvc.perform(get(documentUrl).with(admin))
                .andExpect(status().isOk())
                .andExpect(content().bytes(photo("kisan", 0).getBytes()));
        mvc.perform(get("/api/admin/requests").with(admin))
                .andExpect(jsonPath("$[0].status").value("Pending"));

        review(requestUrl, firstSubmission, "Rejected", " ", 400);
        review(requestUrl, firstSubmission, "Rejected", "Retake photo", 200);
        mvc.perform(get("/api/farmer/me").with(farmer))
                .andExpect(jsonPath("$.status").value("Rejected"))
                .andExpect(jsonPath("$.reason").value("Retake photo"));

        submitDocuments(200);
        Farmer replacement = farmers.findByEmail(EMAIL).orElseThrow();
        mvc.perform(get(documentUrl).with(admin)).andExpect(status().isNotFound());

        // A decision made from the old review window must not approve the replacement.
        review(requestUrl, firstSubmission, "Approved", "", 409);
        review(requestUrl, replacement.getSubmission(), "Approved", "", 200);
        mvc.perform(get("/api/farmer/me").with(farmer))
                .andExpect(jsonPath("$.status").value("Approved"))
                .andExpect(jsonPath("$.reason").doesNotExist())
                .andExpect(jsonPath("$.passwordHash").doesNotExist());
    }

    private void createProfile() throws Exception {
        mvc.perform(post("/api/farmer/register")
                        .header("X-AgriHub-Client", "flutter")
                        .contentType("application/json")
                        .content("""
                                {"displayName":"Maya","age":26,"email":"sample@example.org",
                                 "password":"Test#123","confirmPassword":"Test#123"}
                                """))
                .andExpect(status().isOk());

        mvc.perform(put("/api/farmer/me").with(farmer)
                        .header("X-AgriHub-Client", "flutter")
                        .contentType("application/json")
                        .content("""
                                {"displayName":"Maya","district":"Kavre","farm":"Demo"}
                                """))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").exists());
    }

    private void submitDocuments(int expectedStatus) throws Exception {
        mvc.perform(multipart("/api/farmer/verification")
                        .file(photo("kisan", 0))
                        .file(photo("citizenship", 255))
                        .param("card", "K-1")
                        .with(farmer)
                        .header("X-AgriHub-Client", "flutter"))
                .andExpect(status().is(expectedStatus));
    }

    private void review(String url, UUID submission, String decision, String reason, int expectedStatus)
            throws Exception {
        String body = """
                {"submission":"%s","status":"%s","reason":"%s"}
                """.formatted(submission, decision, reason);
        mvc.perform(post(url).with(admin).with(csrf()).contentType("application/json").content(body))
                .andExpect(status().is(expectedStatus));
    }

    private MockMultipartFile photo(String name, int color) throws IOException {
        BufferedImage image = new BufferedImage(3, 3, BufferedImage.TYPE_INT_RGB);
        image.setRGB(0, 0, color);
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        ImageIO.write(image, "png", out);
        return new MockMultipartFile(name, name + ".png", "image/png", out.toByteArray());
    }
}
