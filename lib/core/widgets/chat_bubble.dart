import 'package:flutter/material.dart';

import '../constants/strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_space.dart';
import '../theme/app_text.dart';

class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.text,
    required this.time,
    required this.own,
    this.seen = false,
    this.topGap = AppSpace.s4,
  });

  final String text;
  final String time;
  final bool own;
  final bool seen;
  final double topGap;

  static const _timeAlpha = 0.8;

  @override
  Widget build(BuildContext context) {
    final maxW = MediaQuery.sizeOf(context).width * AppSize.bubbleMaxFraction;
    const round = Radius.circular(AppRadius.list);
    const flat = Radius.circular(AppRadius.bubbleCorner);
    final radius = BorderRadius.only(
      topLeft: round,
      topRight: round,
      bottomLeft: own ? round : flat,
      bottomRight: own ? flat : round,
    );
    final textColor = own ? AppColors.surface : AppColors.ink;
    final timeColor = own
        ? AppColors.surface.withValues(alpha: _timeAlpha)
        : AppColors.muted;

    return Padding(
      padding: EdgeInsets.only(top: topGap),
      child: Align(
        alignment: own ? Alignment.centerRight : Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: own
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Container(
              constraints: BoxConstraints(maxWidth: maxW),
              padding: const EdgeInsets.symmetric(
                vertical: AppSpace.bubbleV,
                horizontal: AppSpace.s14,
              ),
              decoration: BoxDecoration(
                color: own ? AppColors.primary : AppColors.surface,
                borderRadius: radius,
                border: own
                    ? null
                    : Border.all(
                        color: AppColors.lineStrong,
                        width: AppSize.borderThin,
                      ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      text,
                      style: AppText.body.copyWith(color: textColor),
                    ),
                  ),
                  const SizedBox(height: AppSpace.s4),
                  Text(time, style: AppText.caption.copyWith(color: timeColor)),
                ],
              ),
            ),
            if (own && seen)
              const Padding(
                padding: EdgeInsets.only(top: AppSpace.s4),
                child: Text(Strings.seen, style: AppText.caption),
              ),
          ],
        ),
      ),
    );
  }
}
