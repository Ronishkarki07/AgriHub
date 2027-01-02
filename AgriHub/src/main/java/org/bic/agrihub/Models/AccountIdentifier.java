package org.bic.agrihub.Models;

import java.util.Locale;

public final class AccountIdentifier {
    private AccountIdentifier() {}

    public static String normalizeEmail(String email) {
        return email == null ? null : email.strip().toLowerCase(Locale.ROOT);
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
}
