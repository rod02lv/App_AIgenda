// lib/features/workspace/presentation/widgets/workspace_dash_widgets/space_actions_sheet.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_values.dart';
import '../../../../../core/constants/app_strings.dart';
import 'sheet_handle.dart';

class SpaceActionsSheet extends StatelessWidget {
  final String spaceName;
  final Color color;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const SpaceActionsSheet({
    super.key,
    required this.spaceName,
    required this.color,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppValues.radiusCard),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHandle(),
          const SizedBox(height: 16),
          Text(
            AppStrings.wsSpaceOptions,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 20),
          if (onEdit != null)
            _ActionButton(
              label: AppStrings.wsEditSpace,
              icon: Icons.edit_rounded,
              color: color,
              onTap: () {
                Navigator.pop(context);
                onEdit?.call();
              },
            ),
          if (onEdit != null && onDelete != null) const SizedBox(height: 12),
          if (onDelete != null)
            _ActionButton(
              label: AppStrings.wsDeleteSpace,
              icon: Icons.delete_outline_rounded,
              color: AppColors.error,
              onTap: () {
                Navigator.pop(context);
                onDelete?.call();
              },
            ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                AppStrings.wsCancelButton,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppValues.radiusMd),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

