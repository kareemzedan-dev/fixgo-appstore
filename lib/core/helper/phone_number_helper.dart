class PhoneNumberHelper {
  PhoneNumberHelper._();

  /// Cleans formatting characters from phone string.
  static String clean(String text) {
    return text
        .replaceAll(' ', '')
        .replaceAll('-', '')
        .replaceAll('(', '')
        .replaceAll(')', '')
        .replaceAll('.', '');
  }

  /// Normalizes a phone number to standard E.164 format (+[countryCode][number]).
  /// Defaults to Oman (+968) if no international prefix is present.
  static String normalize(String rawPhone, {String defaultCountryCode = '+968'}) {
    String cleaned = clean(rawPhone.trim());
    if (cleaned.isEmpty) {
      throw const FormatException('Phone number is required');
    }

    if (cleaned.startsWith('00')) {
      cleaned = '+${cleaned.substring(2)}';
    }

    if (cleaned.startsWith('+')) {
      final digits = cleaned.substring(1).replaceAll(RegExp(r'\D'), '');
      cleaned = '+$digits';
    } else {
      final digits = cleaned.replaceAll(RegExp(r'\D'), '');
      if (digits.startsWith('968') && digits.length == 11) {
        cleaned = '+$digits';
      } else {
        cleaned = '$defaultCountryCode$digits';
      }
    }

    final e164Regex = RegExp(r'^\+[1-9]\d{6,14}$');
    if (!e164Regex.hasMatch(cleaned)) {
      throw const FormatException('Invalid phone number format');
    }

    return cleaned;
  }
}
