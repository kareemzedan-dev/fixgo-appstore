import 'package:url_launcher/url_launcher.dart';

class SupportContactLauncher {
  SupportContactLauncher._();

  /// Wraps [phone] in Unicode LTR isolates so "+" stays before the digits
  /// inside RTL (Arabic) text.
  static String ltr(String phone) => '\u2066$phone\u2069';

  static String _digits(String phone) {
    var digits = phone.replaceAll(RegExp(r'\D'), '');
    // "00" international prefix is equivalent to "+".
    if (digits.startsWith('00')) digits = digits.substring(2);
    return digits;
  }

  static bool _isInternational(String phone) {
    final trimmed = phone.trim();
    return trimmed.startsWith('+') || trimmed.startsWith('00');
  }

  /// Returns false if no app could handle the call.
  static Future<bool> call(String phone) async {
    final digits = _digits(phone);
    if (digits.isEmpty) return false;
    final number = _isInternational(phone) ? '+$digits' : digits;
    return _launch(Uri(scheme: 'tel', path: number));
  }

  /// wa.me requires the number without "+" and without spaces.
  static Future<bool> openWhatsApp(String phone) async {
    final digits = _digits(phone);
    if (digits.isEmpty) return false;
    return _launch(Uri.parse('https://wa.me/$digits'));
  }

  static Future<bool> _launch(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
