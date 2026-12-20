import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

// A white card in light mode, a raised dark card in dark mode.
// Everyone uses this instead of building their own.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.elevation = 0,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double elevation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Card(
      elevation: elevation,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: isDark ? theme.colorScheme.surfaceContainerHigh : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark ? theme.colorScheme.outline : AppColors.border,
        ),
      ),
      child: onTap == null ? child : InkWell(onTap: onTap, child: child),
    );
  }
}
