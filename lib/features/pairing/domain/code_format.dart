import '../../../core/constants/limits.dart';

class CodeFormat {
  static const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static const length = Limits.codeLength;
  static const qrScheme = 'safescreen';
  static const qrHost = 'pair';

  static String normalize(String input) => input.trim().toUpperCase();

  static bool isValid(String input) {
    final norm = normalize(input);
    if (norm.length != length) return false;
    for (var i = 0; i < norm.length; i++) {
      if (!alphabet.contains(norm[i])) return false;
    }
    return true;
  }

  static String filterInput(String input) {
    final upper = input.toUpperCase();
    final buf = StringBuffer();
    for (var i = 0; i < upper.length && buf.length < length; i++) {
      final ch = upper[i];
      if (alphabet.contains(ch)) {
        buf.write(ch);
      }
    }
    return buf.toString();
  }

  static String buildQrPayload(String code) {
    final norm = normalize(code);
    if (!isValid(norm)) {
      throw ArgumentError('Invalid pairing code: $code');
    }
    return '$qrScheme://$qrHost?code=$norm';
  }

  static String? parseQrPayload(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null) return null;
    if (uri.scheme != qrScheme || uri.host != qrHost) return null;
    if (uri.path.isNotEmpty && uri.path != '/') return null;
    final code = uri.queryParameters['code'];
    if (code == null) return null;
    final norm = normalize(code);
    return isValid(norm) ? norm : null;
  }
}
