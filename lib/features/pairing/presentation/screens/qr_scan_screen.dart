import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_snack.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../domain/code_format.dart';

class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen>
    with WidgetsBindingObserver {
  static const _settingsChannel = MethodChannel('safescreen/app_settings');
  static const _invalidSnackCooldown = Duration(seconds: 2);

  final MobileScannerController _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );

  bool _handled = false;
  DateTime? _lastInvalidAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_handled) {
      _controller.start().catchError((_) {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openAppSettings() async {
    try {
      await _settingsChannel.invokeMethod('openAppSettings');
    } catch (_) {
      if (mounted) {
        AppSnack.show(context, Strings.genericError);
      }
    }
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;

    var sawPayload = false;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null || raw.trim().isEmpty) continue;
      sawPayload = true;
      final code = CodeFormat.parseQrPayload(raw);
      if (code != null) {
        _handled = true;
        _controller.stop().catchError((_) {});
        context.pop(code);
        return;
      }
    }

    if (sawPayload && mounted) {
      final now = DateTime.now();
      if (_lastInvalidAt == null ||
          now.difference(_lastInvalidAt!) > _invalidSnackCooldown) {
        _lastInvalidAt = now;
        AppSnack.show(context, Strings.qrScanInvalid);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppSize.touch + AppSpace.s8,
        title: const Text(Strings.qrScanTitle),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: AppSpace.screenPad.copyWith(
                top: AppSpace.s8,
                bottom: AppSpace.s12,
              ),
              child: Text(
                Strings.qrScanHint,
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(color: AppColors.muted),
              ),
            ),
            Expanded(
              child: Padding(
                padding: AppSpace.screenPad.copyWith(bottom: AppSpace.s18),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.large),
                  child: MobileScanner(
                    controller: _controller,
                    onDetect: _onDetect,
                    errorBuilder: _buildError,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, MobileScannerException error) {
    if (error.errorCode == MobileScannerErrorCode.permissionDenied) {
      return Container(
        color: AppColors.background,
        alignment: Alignment.center,
        child: SingleChildScrollView(
          child: ContentWidth(
            child: AppCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.no_photography_outlined,
                    size: AppSize.iconEmpty,
                    color: AppColors.muted,
                  ),
                  const SizedBox(height: AppSpace.s16),
                  const Text(
                    Strings.qrPermissionTitle,
                    textAlign: TextAlign.center,
                    style: AppText.heading,
                  ),
                  const SizedBox(height: AppSpace.s8),
                  Text(
                    Strings.qrPermissionBody,
                    textAlign: TextAlign.center,
                    style: AppText.body.copyWith(color: AppColors.muted),
                  ),
                  const SizedBox(height: AppSpace.s24),
                  PrimaryButton(
                    label: Strings.qrOpenSettings,
                    onPressed: _openAppSettings,
                  ),
                  const SizedBox(height: AppSpace.s12),
                  SecondaryButton(
                    label: Strings.retry,
                    onPressed: () => _controller.start().catchError((_) {}),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      color: AppColors.background,
      child: ErrorView(
        message: Strings.qrCameraError,
        onRetry: () => _controller.start().catchError((_) {}),
      ),
    );
  }
}
