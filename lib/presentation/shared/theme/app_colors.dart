import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ============================================================================
  // Primitives — never reference directly from screen code; use semantic tokens
  // ============================================================================

  static const Color navy900 = Color(0xFF0C1B21);
  static const Color navy800 = Color(0xFF16232A);
  static const Color navy750 = Color(0xFF1C2B33);
  static const Color navy700 = Color(0xFF232F34);
  static const Color navy650 = Color(0xFF1E2D35);
  static const Color umber900 = Color(0xFF241D14);
  static const Color gold500 = Color(0xFFC79A5D);
  static const Color gold400 = Color(0xFFD9AF78);
  static const Color gold600 = Color(0xFFB8874A);
  static const Color gold700 = Color(0xFF6B4E22);
  static const Color gold100 = Color(0xFFF3E4CE);
  static const Color paper50 = Color(0xFFF7F5F0);
  static const Color ivory50 = Color(0xFFF5F1E8);
  static const Color slate600 = Color(0xFF54636B);
  static const Color slate300 = Color(0xFFB7C7CE);
  static const Color sepiaParchment = Color(0xFFF4ECD8);
  static const Color sepiaInk = Color(0xFF4B3832);

  // ============================================================================
  // Semantic Colors
  // ============================================================================

  static const Color success = Colors.green;
  static const Color error = Color(0xFFB3261E);
  static const Color errorDark = Color(0xFFF2B8B5);
  static const Color warning = Colors.orange;
  static const Color badgeRed = Color(0xFFC94F4F);

  // ============================================================================
  // Offline Indicator Colors
  // ============================================================================

  static const Color offlineIndicator = Colors.orange;
  static const Color onlineIndicator = Colors.green;

  // ============================================================================
  // Theme-Aware Helpers (convenience accessors)
  // ============================================================================

  static Color activeIcon(BuildContext context) {
    return Theme.of(context).colorScheme.primary;
  }

  static Color activeIconAdmin(BuildContext context) {
    return Theme.of(context).colorScheme.secondary;
  }

  static Color surface(BuildContext context) {
    return Theme.of(context).colorScheme.surface;
  }

  static Color primary(BuildContext context) {
    return Theme.of(context).colorScheme.primary;
  }

  static Color onSurface(BuildContext context) {
    return Theme.of(context).colorScheme.onSurface;
  }

  static Color onPrimary(BuildContext context) {
    return Theme.of(context).colorScheme.onPrimary;
  }

  static Color onSurfaceMuted(BuildContext context) {
    return Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);
  }

  static Color onSurfaceDim(BuildContext context) {
    return Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8);
  }

  static Color onSurfaceSubtle(BuildContext context) {
    return Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.9);
  }

  // ============================================================================
  // Legacy aliases — preserved for backward compatibility during migration.
  // Screen code should migrate to Theme.of(context).colorScheme.* or
  // GlassTokens instead of referencing these directly.
  // ============================================================================

  static const Color navBackButton = Color(0xFFFF9C02);
  static const Color mainTheme = navy900;
  static const Color mainAppBar = navy700;
  static const Color cardIcon = gold500;
  static const Color inactiveIcon = slate300;
  static const Color opinionCard = slate600;
}
