package org.bic.agrihub.Entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import lombok.Getter;
import lombok.Setter;

import java.util.UUID;

@Entity
@Getter
@Setter
public class Evidence {
    @Id
    private UUID id = UUID.randomUUID();

    @Column(length = 5 * 1024 * 1024)
    private byte[] kisan;

    @Column(length = 5 * 1024 * 1024)
    private byte[] citizenship;
}
