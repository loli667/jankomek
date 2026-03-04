class AuthValidators {
  AuthValidators._();

  static final RegExp _emailPattern = RegExp(
    r'^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$',
    caseSensitive: false,
  );
  static final RegExp _hasUppercase = RegExp(r'[A-Z]');
  static final RegExp _hasLowercase = RegExp(r'[a-z]');
  static final RegExp _hasDigit = RegExp(r'\d');
  static final RegExp _hasSpecial = RegExp(r'[^A-Za-z0-9]');
  static final RegExp _phoneAllowed = RegExp(r'^\+?[0-9()\-\s]{10,20}$');

  static String normalizeEmail(String value) => value.trim().toLowerCase();

  static String normalizeFullName(String value) => value
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .join(' ');

  static String? normalizePhone(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    final digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      return null;
    }

    return trimmed.startsWith('+') ? '+$digits' : digits;
  }

  static String? validateEmail(String? value) {
    final email = normalizeEmail(value ?? '');
    if (email.isEmpty) {
      return 'Электрондық поштаны енгізіңіз';
    }
    if (!_emailPattern.hasMatch(email)) {
      return 'Электрондық пошта форматы дұрыс емес';
    }
    return null;
  }

  static String? validateLoginPassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Құпиясөзді енгізіңіз';
    }
    if (password.length > 128) {
      return 'Құпиясөз тым ұзын';
    }
    return null;
  }

  static String? validateStrongPassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Құпиясөзді енгізіңіз';
    }
    if (password != password.trim()) {
      return 'Құпиясөз бос орынмен басталмауы және аяқталмауы керек';
    }
    if (password.length < 8) {
      return 'Құпиясөз кемінде 8 таңбадан тұруы керек';
    }
    if (password.length > 128) {
      return 'Құпиясөз тым ұзын';
    }
    if (!_hasUppercase.hasMatch(password)) {
      return 'Құпиясөзде кемінде бір бас әріп болуы керек';
    }
    if (!_hasLowercase.hasMatch(password)) {
      return 'Құпиясөзде кемінде бір кіші әріп болуы керек';
    }
    if (!_hasDigit.hasMatch(password)) {
      return 'Құпиясөзде кемінде бір сан болуы керек';
    }
    if (!_hasSpecial.hasMatch(password)) {
      return 'Құпиясөзде кемінде бір арнайы таңба болуы керек';
    }
    return null;
  }

  static String? validateFullName(String? value) {
    final name = normalizeFullName(value ?? '');
    if (name.isEmpty) {
      return 'Аты-жөніңізді енгізіңіз';
    }
    if (name.length < 2) {
      return 'Аты-жөні тым қысқа';
    }
    if (name.length > 100) {
      return 'Аты-жөні тым ұзын';
    }
    return null;
  }

  static String? validateAge(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) {
      return null;
    }

    final age = int.tryParse(raw);
    if (age == null) {
      return 'Жасты санмен енгізіңіз';
    }
    if (age < 12 || age > 120) {
      return 'Жас 12 мен 120 аралығында болуы керек';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) {
      return null;
    }
    if (!_phoneAllowed.hasMatch(raw)) {
      return 'Телефон нөмірі дұрыс емес';
    }

    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10 || digits.length > 15) {
      return 'Телефон нөмірінде 10-15 сан болуы керек';
    }
    return null;
  }
}
