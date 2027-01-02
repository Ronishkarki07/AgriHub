package org.bic.agrihub.Entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import jakarta.persistence.Version;
import lombok.Getter;
import lombok.Setter;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "customer")
@Getter
@Setter
public class Customer {
    @Id
    private String code = "AH-C" + UUID.randomUUID();

    @Version
    private Long revision;

    @Column(unique = true, nullable = false)
    private String email;

    // Older customers may have registered before phone numbers were required.
    @Column(unique = true, length = 10)
    private String phone;

    private String passwordHash;
    private String displayName;
    private Integer age;
    private Instant registeredAt;
}
