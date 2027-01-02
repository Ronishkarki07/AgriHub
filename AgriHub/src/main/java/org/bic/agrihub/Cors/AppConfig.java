package org.bic.agrihub.Cors;

import org.bic.agrihub.Service.MobileAccountLookup;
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
    SecurityFilterChain mobileSecurity(HttpSecurity http, MobileAccountLookup accounts,
                                       PasswordEncoder encoder) throws Exception {
        var mobileLogin = new DaoAuthenticationProvider(accounts::load);
        mobileLogin.setPasswordEncoder(encoder);

        http.securityMatcher("/api/farmer/**", "/api/customer/**");
        http.authenticationManager(new ProviderManager(mobileLogin));
        http.sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS));
        http.cors(withDefaults());
        http.csrf(csrf -> csrf.ignoringRequestMatchers(request ->
                "flutter".equals(request.getHeader("X-AgriHub-Client"))));
        http.authorizeHttpRequests(auth -> auth
                .requestMatchers(HttpMethod.POST, "/api/farmer/register", "/api/customer/register").permitAll()
                .requestMatchers("/api/customer/**").hasRole("CONSUMER")
                .requestMatchers("/api/farmer/**").hasRole("FARMER")
                .anyRequest().denyAll());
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
