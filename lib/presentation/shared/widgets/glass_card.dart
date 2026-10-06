import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:bcsv_flutter_project/presentation/shared/theme/glass_tokens.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  const GlassCard({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.padding,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTokens>();
    final scheme = Theme.of(context).colorScheme;

    final container = Container(
      padding: padding,
      margin: margin,
      decoration: BoxDecoration(
        color: glass != null && glass.enabled ? glass.surface : scheme.surface,
        borderRadius: borderRadius,
        border: Border.all(
          color: glass != null && glass.enabled ? glass.border : scheme.outline,
        ),
      ),
      child: child,
    );

    if (glass == null || !glass.enabled) {
      return container;
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: glass.blurSigma,
          sigmaY: glass.blurSigma,
        ),
        child: container,
      ),
    );
  }
}
