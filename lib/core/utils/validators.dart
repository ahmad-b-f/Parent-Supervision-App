import '../../features/auth/domain/user_role.dart';
import '../constants/strings.dart';

class Validators {
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static String? email(String? val) {
    final v = val?.trim() ?? '';
    if (v.isEmpty) return Strings.valEmailRequired;
    if (!_emailRegex.hasMatch(v)) return Strings.valEmailInvalid;
    return null;
  }

  static String? password(String? val) {
    final v = val ?? '';
    if (v.isEmpty) return Strings.valPasswordRequired;
    if (v.length < 8) return Strings.valPasswordTooShort;
    return null;
  }

  static String? fullName(String? val) {
    final v = val?.trim() ?? '';
    if (v.isEmpty) return Strings.valNameRequired;
    if (v.length < 2 || v.length > 60) return Strings.valNameLength;
    return null;
  }

  static String? role(UserRole? r) {
    if (r == null) return Strings.valRoleRequired;
    return null;
  }
}
