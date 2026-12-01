import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../data/models/link.dart';
import '../../data/models/pairing_code.dart';
import '../../domain/code_format.dart';
import '../providers/pairing_providers.dart';

class ParentPairingScreen extends ConsumerStatefulWidget {
  const ParentPairingScreen({super.key});

  @override
  ConsumerState<ParentPairingScreen> createState() =>
      _ParentPairingScreenState();
}

class _ParentPairingScreenState extends ConsumerState<ParentPairingScreen> {
  Timer? _timer;
  late final Set<String> _knownLinkIds;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    final existing = ref.read(linksProvider).asData?.value ?? const [];
    _knownLinkIds = existing.map((e) => e.id).toSet();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(createCodeControllerProvider.notifier).generate();
      }
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatRemaining(Duration d) {
    final secs = d.inSeconds < 0 ? 0 : d.inSeconds;
    final mm = (secs ~/ 60).toString().padLeft(2, '0');
    final ss = (secs % 60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<List<Link>>>(linksProvider, (_, next) {
      if (_navigated) return;
      final links = next.asData?.value;
      if (links == null) return;
      for (final link in links) {
        if (!_knownLinkIds.contains(link.id)) {
          _knownLinkIds.add(link.id);
          _navigated = true;
          context.go(Routes.linkedPath(link.childName));
          return;
        }
      }
    });

    final state = ref.watch(createCodeControllerProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppSize.touch + AppSpace.s8,
        title: const Text(Strings.pairParentTitle),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ContentWidth(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.s16),
              child: _buildBody(state),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(CreateCodeState state) {
    if (state.isLoading && state.code == null) {
      return const Column(
        children: [
          LoadingSkeleton(height: AppSize.qrSize + AppSpace.s32 * 2),
          SizedBox(height: AppSpace.s16),
          LoadingSkeleton(height: AppSize.buttonH, radius: AppRadius.button),
        ],
      );
    }

    if (state.error != null && state.code == null) {
      return ErrorView(
        message: state.error!,
        onRetry: () =>
            ref.read(createCodeControllerProvider.notifier).generate(),
      );
    }

    final code = state.code;
    if (code == null) {
      return const SizedBox.shrink();
    }

    final remaining = code.expiresAt.difference(DateTime.now());
    if (remaining <= Duration.zero) {
      return _buildExpired(state.isLoading);
    }

    return _buildActive(code, remaining, state.isLoading);
  }

  Widget _buildExpired(bool isLoading) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            children: [
              const Icon(
                Icons.timer_off_outlined,
                size: AppSize.iconEmpty,
                color: AppColors.danger,
              ),
              const SizedBox(height: AppSpace.s16),
              const Text(
                Strings.pairExpiredTitle,
                textAlign: TextAlign.center,
                style: AppText.heading,
              ),
              const SizedBox(height: AppSpace.s8),
              Text(
                Strings.pairExpiredBody,
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(color: AppColors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s24),
        PrimaryButton(
          label: Strings.pairGenerateNew,
          loading: isLoading,
          onPressed: () =>
              ref.read(createCodeControllerProvider.notifier).generate(),
        ),
      ],
    );
  }

  Widget _buildActive(PairingCode code, Duration remaining, bool isLoading) {
    final payload = CodeFormat.buildQrPayload(code.code);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          Strings.pairParentSubtitle,
          textAlign: TextAlign.center,
          style: AppText.body.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: AppSpace.s18),
        AppCard(
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(code.code, style: AppText.pairingCode),
              ),
              const SizedBox(height: AppSpace.s18),
              QrImageView(
                data: payload,
                version: QrVersions.auto,
                size: AppSize.qrSize,
                backgroundColor: AppColors.surface,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: AppColors.ink,
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: AppSpace.s16),
              Text(
                Strings.pairExpiresIn(_formatRemaining(remaining)),
                style: AppText.captionBold.copyWith(
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s24),
        if (isLoading)
          const PrimaryButton(
            label: Strings.pairGenerateNew,
            loading: true,
            onPressed: null,
          )
        else
          SecondaryButton(
            label: Strings.pairGenerateNew,
            onPressed: () =>
                ref.read(createCodeControllerProvider.notifier).generate(),
          ),
      ],
    );
  }
}
