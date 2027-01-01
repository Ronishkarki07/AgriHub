enum AccountRole {
  farmer('Farmer'),
  consumer('Consumer');

  const AccountRole(this.label);
  final String label;
}

class Registration {
  final String displayName;
  final int age;
  final String confirmPassword;
  final String? farm;
  final String phone;
  final AccountRole role;

  const Registration({
    required this.displayName,
    required this.age,
    required this.confirmPassword,
    required this.role,
    this.farm,
    required this.phone,
  });

  Map<String, dynamic> toJson(String email, String password) => {
    'displayName': displayName.trim(),
    'age': age,
    'phone': phone.trim(),
    'email': email.trim().toLowerCase(),
    'password': password,
    'confirmPassword': confirmPassword,
    'role': role.name.toUpperCase(),
    if (role == AccountRole.farmer && farm != null && farm!.trim().isNotEmpty)
      'farm': farm!.trim(),
  };
}

class RegistrationRules {
  static const passwordHint =
      'Use 8–16 characters with an uppercase letter, a number and a symbol.';

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) return 'Enter your full name.';
    if (value.trim().length > 100) return 'Use up to 100 characters.';
    return null;
  }

  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.length > 200 ||
        !RegExp(r'^[^\s@:]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter your phone number.';
    }
    final number = value.trim().replaceAll(RegExp(r'[ -]'), '');
    if (!RegExp(r'^(\+977)?9[0-9]{9}$').hasMatch(number)) {
      return 'Enter a 10-digit mobile number starting with 9.';
    }
    return null;
  }

  static String? login(String? value) {
    final input = value?.trim() ?? '';
    if (input.isEmpty) return 'Enter your email or phone number.';
    return input.contains('@') ? email(input) : phone(input);
  }

  static String? age(String? value) {
    final age = int.tryParse(value ?? '', radix: 10);
    if (age == null || age < 1 || age > 2147483647) {
      return 'Enter your age in whole years.';
    }
    return null;
  }

  static String? password(String? value) {
    final password = value ?? '';
    final length = password.runes.length;
    if (length < 8 || length > 16) return 'Use 8–16 characters.';
    if (!RegExp(r'\p{Lu}', unicode: true).hasMatch(password)) {
      return 'Add an uppercase letter.';
    }
    if (!RegExp('[0-9]').hasMatch(password)) return 'Add a number.';
    if (!RegExp(r'[\p{P}\p{S}]', unicode: true).hasMatch(password)) {
      return 'Add a symbol.';
    }
    return null;
  }
}
