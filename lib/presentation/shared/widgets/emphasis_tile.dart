import 'package:flutter/material.dart';
import 'package:bcsv_flutter_project/presentation/shared/theme/app_spacing.dart';

/// Solid emphasis background tile for home screen quick actions.
///
/// Uses colorScheme.secondary (emphasis) background with
/// colorScheme.primary (accent) icon and colorScheme.onSecondary text.
class EmphasisTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double height;

  const EmphasisTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.height = 104,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: scheme.secondary,
          borderRadius: BorderRadius.circular(AppSpacing.cardBorderRadiusLarge),
          boxShadow: [
            BoxShadow(
              color: scheme.secondary.withValues(alpha: 0.35),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.14),
          ),
        ),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: scheme.primary, size: 24),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: scheme.onSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
