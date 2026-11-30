import 'package:flutter/material.dart';

import '../theme/app_space.dart';

class ContentWidth extends StatelessWidget {
  const ContentWidth({
    super.key,
    required this.child,
    this.padding = AppSpace.screenPad,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSize.maxContent),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
