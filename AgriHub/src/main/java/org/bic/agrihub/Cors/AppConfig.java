package org.bic.agrihub.Cors;

import org.bic.agrihub.Repository.FarmerRepository;
import org.springframework.boot.autoconfigure.condition.ConditionalOnWebApplication;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.annotation.Order;
import org.springframework.http.HttpMethod;
import org.springframework.security.authentication.ProviderManager;
import org.springframework.security.authentication.dao.DaoAuthenticationProvider;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;

import static org.springframework.security.config.Customizer.withDefaults;

@Configuration
public class AppConfig {
    @Bean
    PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    @Order(1)
    @ConditionalOnWebApplication
    SecurityFilterChain mobileSecurity(HttpSecurity http, FarmerRepository farmers,
                                       PasswordEncoder encoder) throws Exception {
        // Mobile credentials are checked only against farmer and consumer accounts.
        var mobileLogin = new DaoAuthenticationProvider(email -> {
            var farmer = farmers.findByEmail(email)
                    .orElseThrow(() -> new UsernameNotFoundException("User not found"));
            return User.withUsername(farmer.getEmail())
                    .password(farmer.getPasswordHash())
                    .roles(farmer.getRole().name())
                    .build();
        });
        mobileLogin.setPasswordEncoder(encoder);

        http.securityMatcher("/api/farmer/**");
        http.authenticationManager(new ProviderManager(mobileLogin));
        http.sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS));
        http.cors(withDefaults());
        http.csrf(csrf -> csrf.ignoringRequestMatchers(request ->
                "flutter".equals(request.getHeader("X-AgriHub-Client"))));
        http.authorizeHttpRequests(auth -> auth
                .requestMatchers(HttpMethod.POST, "/api/farmer/register").permitAll()
                .requestMatchers(HttpMethod.GET, "/api/farmer/me").hasAnyRole("FARMER", "CONSUMER")
                .anyRequest().hasRole("FARMER"));
        http.httpBasic(withDefaults());
        return http.build();
    }
}
