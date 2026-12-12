import 'package:flutter/painting.dart';

import 'app_colors.dart';

class AppText {
  static const double minScale = 0.9;
  static const double maxScale = 1.3;

  static const _sora = 'Sora';
  static const _manrope = 'Manrope';

  static const display = TextStyle(
    fontFamily: _sora,
    fontSize: 38,
    fontWeight: FontWeight.w700,
    height: 1.15,
    color: AppColors.ink,
  );
  static const title = TextStyle(
    fontFamily: _sora,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.25,
    color: AppColors.ink,
  );
  static const titleSmall = TextStyle(
    fontFamily: _sora,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.25,
    color: AppColors.ink,
  );
  static const heading = TextStyle(
    fontFamily: _sora,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: AppColors.ink,
  );
  static const button = TextStyle(
    fontFamily: _sora,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );
  static const bodyL = TextStyle(
    fontFamily: _manrope,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.ink,
  );
  static const body = TextStyle(
    fontFamily: _manrope,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: AppColors.ink,
  );
  static const bodyBold = TextStyle(
    fontFamily: _manrope,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.45,
    color: AppColors.ink,
  );
  static const label = TextStyle(
    fontFamily: _manrope,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    height: 1.4,
    color: AppColors.ink,
  );
  static const caption = TextStyle(
    fontFamily: _manrope,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.muted,
  );
  static const captionBold = TextStyle(
    fontFamily: _manrope,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.muted,
  );
  static const tiny = TextStyle(
    fontFamily: _manrope,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: AppColors.muted,
  );
  static const badge = TextStyle(
    fontFamily: _manrope,
    fontSize: 10,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: AppColors.surface,
  );
  static const pairingCode = TextStyle(
    fontFamily: _sora,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    letterSpacing: 6,
    height: 1.2,
    color: AppColors.ink,
  );
  static const stepperValue = TextStyle(
    fontFamily: _sora,
    fontSize: 26,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: AppColors.ink,
  );
}
