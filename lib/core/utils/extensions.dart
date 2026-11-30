extension StringX on String {
  bool get isBlank => trim().isEmpty;

  String get initial => isBlank ? '' : trim().substring(0, 1).toUpperCase();
}
