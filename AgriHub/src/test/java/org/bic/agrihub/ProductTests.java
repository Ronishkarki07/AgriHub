package org.bic.agrihub;

import org.bic.agrihub.Entity.Customer;
import org.bic.agrihub.Repository.CustomerRepository;
import org.bic.agrihub.Entity.Farmer;
import org.bic.agrihub.Entity.VerificationStatus;
import org.bic.agrihub.Repository.FarmerRepository;
import org.bic.agrihub.Repository.ProductRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.EnumSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.httpBasic;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@Transactional
class ProductTests {
    private static final String URL = "/api/farmer/products";
    private static final String OWNER = "grower@example.org";
    private static final String LISTING = """
            {"name":" Tomatoes ","category":"Vegetables","unit":"kg","price":75.50,"stock":20}
            """;
    @Autowired private FarmerRepository farmers;
    @Autowired private CustomerRepository customers;
    @Autowired private ProductRepository products;
    @Autowired private PasswordEncoder encoder;
    private MockMvc mvc;

    @BeforeEach
    void setup(@Autowired WebApplicationContext context) {
        mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    }

    private Farmer account(String email, VerificationStatus status) {
        Farmer farmer = new Farmer();
        farmer.setEmail(email);
        farmer.setStatus(status);
        farmer.setPasswordHash(encoder.encode("Garden#3"));
        return farmers.saveAndFlush(farmer);
    }

    private MockHttpServletRequestBuilder asOwner(MockHttpServletRequestBuilder request, String json) {
        return request.with(httpBasic(OWNER, "Garden#3")).contentType("application/json")
                .header("X-AgriHub-Client", "flutter").content(json);
    }

    @ParameterizedTest
    @EnumSource(value = VerificationStatus.class, names = "Approved", mode = EnumSource.Mode.EXCLUDE)
    void onlyApprovedFarmersCanPublish(VerificationStatus status) throws Exception {
        account(OWNER, status);
        mvc.perform(asOwner(post(URL), LISTING)).andExpect(status().isForbidden());
        assertEquals(0, products.count());
    }

    @Test
    void rejectsAnonymousAndConsumerRequests() throws Exception {
        mvc.perform(post(URL).header("X-AgriHub-Client", "flutter").contentType("application/json")
                .content(LISTING)).andExpect(status().isUnauthorized());
        Customer customer = new Customer();
        customer.setEmail(OWNER);
        customer.setPasswordHash(encoder.encode("Garden#3"));
        customers.saveAndFlush(customer);
        mvc.perform(asOwner(post(URL), LISTING)).andExpect(status().isForbidden());
        assertEquals(0, products.count());
    }

    @Test
    void ownerCanPublishAndEditButCannotChangeAnotherFarmersListing() throws Exception {
        var farmer = account(OWNER, VerificationStatus.Approved);
        var other = account("other@example.org", VerificationStatus.Approved);
        mvc.perform(asOwner(post(URL), LISTING.replace("}", ",\"farmerCode\":\"" + other.getCode() + "\"}")))
                .andExpect(status().isCreated()).andExpect(jsonPath("$.name").value("Tomatoes"))
                .andExpect(jsonPath("$.farmer").doesNotExist());
        var product = products.findAll().get(0);
        assertEquals(farmer.getCode(), product.getFarmer().getCode());
        String path = URL + "/" + product.getId();
        String update = "{\"price\":65.25,\"stock\":0}";
        mvc.perform(get(URL).with(httpBasic(other.getEmail(), "Garden#3")))
                .andExpect(status().isOk()).andExpect(content().json("[]"));
        mvc.perform(put(path).with(httpBasic(other.getEmail(), "Garden#3"))
                .header("X-AgriHub-Client", "flutter").contentType("application/json").content(update))
                .andExpect(status().isNotFound());
        mvc.perform(asOwner(put(path), update)).andExpect(status().isOk());
        mvc.perform(get(URL).with(httpBasic(OWNER, "Garden#3"))).andExpect(status().isOk())
                .andExpect(jsonPath("$[0].price").value(65.25))
                .andExpect(jsonPath("$[0].stock").value(0));
        farmer.setStatus(VerificationStatus.Pending);
        farmers.saveAndFlush(farmer);
        mvc.perform(asOwner(put(path), update)).andExpect(status().isForbidden());
    }

    @Test
    void rejectsInvalidNamesPricesAndQuantities() throws Exception {
        account(OWNER, VerificationStatus.Approved);
        for (String json : new String[]{LISTING.replace("Tomatoes", " "), LISTING.replace("75.50", "0"),
                LISTING.replace("75.50", "2.345"), LISTING.replace("20", "-1"), LISTING.replace("20", "1.2")}) {
            mvc.perform(asOwner(post(URL), json)).andExpect(status().isBadRequest());
        }
        mvc.perform(asOwner(put(URL + "/1"), "{\"price\":42,\"stock\":-1}")).andExpect(status().isBadRequest());
        assertEquals(0, products.count());
    }
}
