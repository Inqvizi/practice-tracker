import 'package:flutter/material.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';

/// Skill chip pill widget displaying an acquired technical skill.
/// Supports an optional [onDeleted] callback or interactive filter selection.
class SkillChip extends StatelessWidget {
  final String label;
  final VoidCallback? onDeleted;
  final VoidCallback? onTap;
  final bool selected;

  const SkillChip({
    super.key,
    required this.label,
    this.onDeleted,
    this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bgColor = selected ? palette.primary : palette.chipBackground;
    final fgColor =
        selected ? Theme.of(context).colorScheme.onPrimary : palette.chipText;

    final pill = Container(
      padding: EdgeInsets.only(
        left: AppSpacing.sm + 2,
        right: onDeleted != null ? 4 : AppSpacing.sm + 2,
        top: 4,
        bottom: 4,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              color: fgColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
          if (onDeleted != null) ...[
            const SizedBox(width: 2),
            InkWell(
              onTap: onDeleted,
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.all(2.0),
                child: Icon(
                  Icons.close_rounded,
                  size: 14,
                  color: fgColor,
                ),
              ),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) return pill;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      child: pill,
    );
  }
}
