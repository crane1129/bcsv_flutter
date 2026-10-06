import 'dart:ui';
import 'package:flutter/material.dart';

class GlassTokens extends ThemeExtension<GlassTokens> {
  final bool enabled;
  final Color surface;
  final Color border;
  final double blurSigma;
  final Color accentStrong;
  final Color navInactive;

  const GlassTokens({
    required this.enabled,
    required this.surface,
    required this.border,
    required this.blurSigma,
    required this.accentStrong,
    required this.navInactive,
  });

  @override
  GlassTokens copyWith({
    bool? enabled,
    Color? surface,
    Color? border,
    double? blurSigma,
    Color? accentStrong,
    Color? navInactive,
  }) {
    return GlassTokens(
      enabled: enabled ?? this.enabled,
      surface: surface ?? this.surface,
      border: border ?? this.border,
      blurSigma: blurSigma ?? this.blurSigma,
      accentStrong: accentStrong ?? this.accentStrong,
      navInactive: navInactive ?? this.navInactive,
    );
  }

  @override
  GlassTokens lerp(ThemeExtension<GlassTokens>? other, double t) {
    if (other is! GlassTokens) return this;
    return GlassTokens(
      enabled: t < 0.5 ? enabled : other.enabled,
      surface: Color.lerp(surface, other.surface, t)!,
      border: Color.lerp(border, other.border, t)!,
      blurSigma: blurSigma + (other.blurSigma - blurSigma) * t,
      accentStrong: Color.lerp(accentStrong, other.accentStrong, t)!,
      navInactive: Color.lerp(navInactive, other.navInactive, t)!,
    );
  }
}
