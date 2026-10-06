import 'package:flutter/material.dart';

class AppTypography {
  AppTypography._();

  // ============================================================================
  // Font Family
  // ============================================================================

  static const String fontFamily = 'NotoSansKR';

  // ============================================================================
  // App Bar Text Styles
  // ============================================================================

  static TextStyle appBarLarge(BuildContext context) {
    return Theme.of(context).textTheme.headlineSmall!.copyWith(
          fontSize: 22.0,
          fontFamily: fontFamily,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.onSurface,
        );
  }

  static TextStyle appBarSmall(BuildContext context) {
    return Theme.of(context).textTheme.titleLarge!.copyWith(
          fontSize: 18.0,
          fontFamily: fontFamily,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.onSurface,
        );
  }

  // ============================================================================
  // Body Text Styles
  // ============================================================================

  static TextStyle body(BuildContext context, {double? fontSize}) {
    return Theme.of(context).textTheme.bodyMedium!.copyWith(
          fontSize: fontSize ?? 16.0,
          fontFamily: fontFamily,
          fontWeight: FontWeight.w400,
          color: Theme.of(context).colorScheme.onSurface,
        );
  }

  static TextStyle bodySmall(BuildContext context) {
    return Theme.of(context).textTheme.bodySmall!.copyWith(
          fontSize: 14.0,
          fontFamily: fontFamily,
          fontWeight: FontWeight.w400,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
        );
  }

  static TextStyle dialogBodySmall(BuildContext context) {
    return bodySmall(context);
  }

  // ============================================================================
  // Title Text Styles
  // ============================================================================

  static TextStyle mainTitle(BuildContext context) {
    return Theme.of(context).textTheme.displaySmall!.copyWith(
          fontSize: 28.0,
          fontFamily: fontFamily,
          fontWeight: FontWeight.w900,
          color: Theme.of(context).colorScheme.onSurface,
          letterSpacing: -0.5,
        );
  }

  static TextStyle title(BuildContext context) {
    return Theme.of(context).textTheme.headlineMedium!.copyWith(
          fontSize: 20.0,
          fontFamily: fontFamily,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.onSurface,
        );
  }

  static TextStyle subtitle(BuildContext context) {
    return Theme.of(context).textTheme.bodyMedium!.copyWith(
          fontSize: 14.0,
          fontFamily: fontFamily,
          fontWeight: FontWeight.w400,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
        );
  }

  // ============================================================================
  // Card Text Styles
  // ============================================================================

  static TextStyle cardTitle(BuildContext context) {
    return Theme.of(context).textTheme.titleLarge!.copyWith(
          fontSize: 18.0,
          fontFamily: fontFamily,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.onSurface,
        );
  }

  static TextStyle bodyCardTitle(BuildContext context) {
    return cardTitle(context);
  }

  // ============================================================================
  // List Text Styles
  // ============================================================================

  static TextStyle listTitle(BuildContext context, {bool dark = true}) {
    return Theme.of(context).textTheme.titleMedium!.copyWith(
          fontSize: 16.0,
          fontFamily: fontFamily,
          fontWeight: FontWeight.w700,
          color: dark
              ? Theme.of(context).colorScheme.onSurface
              : Theme.of(context).colorScheme.onPrimary,
        );
  }

  static TextStyle listTitleBlack(BuildContext context) {
    return Theme.of(context).textTheme.titleMedium!.copyWith(
          fontSize: 16.0,
          fontFamily: fontFamily,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
        );
  }

  static TextStyle listTitleWhite(BuildContext context) {
    return listTitle(context, dark: false);
  }

  static TextStyle listSubtitle(BuildContext context) {
    return Theme.of(context).textTheme.bodySmall!.copyWith(
          fontSize: 14.0,
          fontFamily: fontFamily,
          fontWeight: FontWeight.w400,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
        );
  }

  // ============================================================================
  // Button Text Styles
  // ============================================================================

  static TextStyle buttonLarge(BuildContext context) {
    return Theme.of(context).textTheme.labelLarge!.copyWith(
          fontSize: 16.0,
          fontFamily: fontFamily,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.onSurface,
        );
  }

  static TextStyle buttonRegular(BuildContext context) {
    return Theme.of(context).textTheme.labelSmall!.copyWith(
          fontSize: 14.0,
          fontFamily: fontFamily,
          fontWeight: FontWeight.w500,
          color: Theme.of(context).colorScheme.onSurface,
        );
  }

  // ============================================================================
  // Label Text Styles
  // ============================================================================

  static TextStyle label(BuildContext context) {
    return Theme.of(context).textTheme.labelLarge!.copyWith(
          fontSize: 14.0,
          fontFamily: fontFamily,
          fontWeight: FontWeight.w500,
          color: Theme.of(context).colorScheme.onSurface,
        );
  }

  // ============================================================================
  // Navigation / Drawer Text Styles (kept for migration compatibility)
  // ============================================================================

  static TextStyle drawerTitleMenu(BuildContext context) {
    return title(context);
  }

  static TextStyle drawerMenu(BuildContext context) {
    return body(context);
  }
}
