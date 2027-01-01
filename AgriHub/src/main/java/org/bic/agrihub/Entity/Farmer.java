package org.bic.agrihub.Entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Version;
import lombok.Getter;
import lombok.Setter;

import java.time.Instant;
import java.util.Locale;
import java.util.UUID;

@Entity
@Getter
@Setter
public class Farmer {
    @Id
    private String code = "AH-" + UUID.randomUUID().toString().substring(0, 12).toUpperCase(Locale.ROOT);

    @Version
    private Long revision;

    @Column(unique = true, nullable = false)
    private String email;

    @Column(unique = true, length = 10)
    private String phone;

    private String passwordHash;
    private String displayName;
    private Integer age;
    private Instant registeredAt;

    @Enumerated(EnumType.STRING)
    private AccountRole role;

    // Older profiles were created before consumer registration was available.
    public AccountRole getRole() {
        return role == null ? AccountRole.FARMER : role;
    }

    public boolean canSignInAs(AccountRole selectedRole) {
        return getRole() == selectedRole;
    }

    // Use the same ten-digit number for registration and phone sign-in.
    public static String normalizePhone(String input) {
        if (input == null || input.isBlank()) return null;
        String number = input.strip().replace(" ", "").replace("-", "");
        if (number.startsWith("+977")) {
            number = number.substring(4);
        }
        return number.matches("9[0-9]{9}") ? number : null;
    }

    private String district;
    private String farm;

    // Older submissions had only one citizenship image.
    private UUID submission;
    private Integer documentCount;
    private String card;
    @Enumerated(EnumType.STRING)
    @Column(columnDefinition = "varchar(255)")
    private VerificationStatus status = VerificationStatus.Unsubmitted;
    private Instant submittedAt;

    @Column(length = 500)
    private String reason;
}
