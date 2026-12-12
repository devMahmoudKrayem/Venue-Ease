import 'package:flutter/material.dart';

import 'app_colors.dart';

enum ProfilePhotoAction { takePhoto, chooseFromLibrary, remove }

/// Shows the "Profile photo" options sheet. Returns the chosen action or null.
Future<ProfilePhotoAction?> showProfilePhotoSheet(BuildContext context) {
  return showModalBottomSheet<ProfilePhotoAction>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.sheet,
    barrierColor: AppColors.dim,
    showDragHandle: false,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
    ),
    builder: (_) => const _ProfilePhotoSheet(),
  );
}

class _ProfilePhotoSheet extends StatelessWidget {
  const _ProfilePhotoSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text('Profile photo', style: AppText.sheetTitle),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.sheetGroup,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  _option(
                    context,
                    Icons.photo_camera_outlined,
                    'Take photo',
                    ProfilePhotoAction.takePhoto,
                    divider: true,
                  ),
                  _option(
                    context,
                    Icons.grid_view_outlined,
                    'Choose from library',
                    ProfilePhotoAction.chooseFromLibrary,
                    divider: true,
                  ),
                  _option(
                    context,
                    Icons.delete_outline,
                    'Remove photo',
                    ProfilePhotoAction.remove,
                    destructive: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.cancelFill,
                  foregroundColor: AppColors.ink,
                  shape: const StadiumBorder(),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Cancel',
                  style: AppText.button.copyWith(color: AppColors.ink),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _option(
    BuildContext context,
    IconData icon,
    String label,
    ProfilePhotoAction action, {
    bool destructive = false,
    bool divider = false,
  }) {
    final color = destructive ? AppColors.error : AppColors.ink;
    return InkWell(
      onTap: () => Navigator.of(context).pop(action),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: divider
              ? const Border(bottom: BorderSide(color: AppColors.divider))
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: destructive ? AppColors.errorSoft : AppColors.inputFill,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(width: 14),
            Text(label, style: AppText.sheetOption.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
