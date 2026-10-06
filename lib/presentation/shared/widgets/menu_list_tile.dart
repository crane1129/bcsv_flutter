import 'package:flutter/material.dart';
import 'package:bcsv_flutter_project/presentation/shared/widgets/badge_count.dart';

class MenuListTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Color? iconColor;
  final bool enabled;
  final int? badge;
  final bool useIconContainer;
  final String? tag;

  const MenuListTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.iconColor,
    this.enabled = true,
    this.badge,
    this.useIconContainer = false,
    this.tag,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveIconColor = !enabled
        ? Colors.grey
        : iconColor ?? theme.colorScheme.primary;

    final iconWidget = useIconContainer
        ? Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: effectiveIconColor, size: 22),
          )
        : Icon(icon, color: effectiveIconColor);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: theme.colorScheme.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outline),
      ),
      child: ListTile(
        contentPadding: useIconContainer
            ? const EdgeInsets.symmetric(horizontal: 12, vertical: 4)
            : null,
        leading: iconWidget,
        title: (badge != null && badge! > 0) || tag != null
            ? Row(
                children: [
                  Flexible(
                    child: Text(
                      title,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: enabled ? null : Colors.grey,
                        fontWeight: useIconContainer ? FontWeight.w600 : null,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (badge != null && badge! > 0)
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: BadgeCount(count: badge!),
                    ),
                  if (tag != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: theme.colorScheme.outline,
                          ),
                        ),
                        child: Text(
                          tag!,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.5),
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                ],
              )
            : Text(
                title,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: enabled ? null : Colors.grey,
                  fontWeight: useIconContainer ? FontWeight.w600 : null,
                ),
              ),
        subtitle: subtitle != null
            ? Text(
                subtitle!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                ),
              )
            : null,
        trailing: Icon(
          Icons.chevron_right,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
        ),
        onTap: enabled ? onTap : null,
      ),
    );
  }
}
