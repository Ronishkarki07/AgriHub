package org.bic.agrihub.Cors;

import java.util.Locale;
import java.util.Optional;
import org.bic.agrihub.Entity.Farmer;
import org.bic.agrihub.Repository.FarmerRepository;
import org.bic.agrihub.Service.AdminService;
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
import org.springframework.security.core.userdetails.UserDetailsService;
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
    UserDetailsService adminUsers(AdminService admins) {
        return email -> {
            var admin = admins.findByEmail(email)
                    .orElseThrow(() -> new UsernameNotFoundException("Admin not found"));
            return User.withUsername(admin.getEmail())
                    .password(admin.getPasswordHash())
                    .disabled(!admin.isActive())
                    .roles("ADMIN")
                    .build();
        };
    }

    @Bean
    @Order(1)
    @ConditionalOnWebApplication
    SecurityFilterChain mobileSecurity(HttpSecurity http, FarmerRepository farmers,
                                       PasswordEncoder encoder) throws Exception {
        // Mobile credentials are checked only against farmer and consumer accounts.
        var mobileLogin = new DaoAuthenticationProvider(identifier -> {
            var account = identifier.contains("@")
                    ? farmers.findByEmail(identifier.strip().toLowerCase(Locale.ROOT))
                    : Optional.ofNullable(Farmer.normalizePhone(identifier)).flatMap(farmers::findByPhone);
            var farmer = account.orElseThrow(() -> new UsernameNotFoundException("User not found"));
            // Keep the email as the principal for profile, verification and product lookups.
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
                .requestMatchers(HttpMethod.POST, "/api/farmer/login").hasAnyRole("FARMER", "CONSUMER")
                .requestMatchers(HttpMethod.GET, "/api/farmer/me").hasAnyRole("FARMER", "CONSUMER")
                .anyRequest().hasRole("FARMER"));
        http.httpBasic(withDefaults());
        return http.build();
    }

    @Bean
    @ConditionalOnWebApplication
    SecurityFilterChain adminSecurity(HttpSecurity http) throws Exception {
        http.cors(withDefaults());
        http.authorizeHttpRequests(auth -> auth
                .requestMatchers("/error").permitAll()
                .requestMatchers(HttpMethod.GET, "/admin-assets/**").permitAll()
                .anyRequest().hasRole("ADMIN"));
        http.httpBasic(withDefaults());
        http.formLogin(login -> login
                .loginPage("/login")
                .failureUrl("/login?error")
                .defaultSuccessUrl("/admin.html", true)
                .permitAll());
        http.logout(logout -> logout.logoutSuccessUrl("/login?logout").permitAll());
        return http.build();
    }
}
