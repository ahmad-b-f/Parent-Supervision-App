import '../constants/strings.dart';

class AppError implements Exception {
  const AppError(this.message);

  final String message;

  factory AppError.from(Object error) =>
      error is AppError ? error : const AppError(Strings.genericError);

  @override
  String toString() => message;
}
