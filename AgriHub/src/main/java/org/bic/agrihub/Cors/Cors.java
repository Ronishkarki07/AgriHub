package org.bic.agrihub.Cors;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;

import java.util.List;

@Configuration
public class Cors {
    @Bean
    UrlBasedCorsConfigurationSource corsConfigurationSource(
            @Value("${agrihub.farmer-origin:http://localhost:8095}") String farmerOrigin) {
        CorsConfiguration rules = new CorsConfiguration();
        rules.setAllowedOrigins(List.of(farmerOrigin));
        rules.setAllowedMethods(List.of("GET", "POST", "PUT"));
        rules.setAllowedHeaders(List.of("Authorization", "Content-Type", "X-AgriHub-Client"));

        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/api/farmer/**", rules);
        // The admin panel is served by Spring Boot and only uses same-origin requests.
        source.registerCorsConfiguration("/api/admin/**", new CorsConfiguration());
        return source;
    }
}
