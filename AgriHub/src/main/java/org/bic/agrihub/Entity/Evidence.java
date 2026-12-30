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

    // Keep existing single-image submissions in their original column.
    @Column(name = "citizenship", length = 5 * 1024 * 1024)
    private byte[] citizenshipFront;

    @Column(length = 5 * 1024 * 1024)
    private byte[] citizenshipBack;

    public boolean isComplete() {
        return kisan != null && kisan.length > 0
                && citizenshipFront != null && citizenshipFront.length > 0
                && citizenshipBack != null && citizenshipBack.length > 0;
    }
}
