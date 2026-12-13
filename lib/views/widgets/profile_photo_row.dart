import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'app_colors.dart';

class ProfilePhotoRow extends StatelessWidget {
  final String? photoPath;
  final Uint8List? photoBytes;
  final bool isLoading;
  final VoidCallback? onTap;

  const ProfilePhotoRow({
    super.key,
    this.photoPath,
    this.photoBytes,
    this.isLoading = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoBytes != null || photoPath != null;
    final title = isLoading && hasPhoto
        ? 'Profile photo added'
        : hasPhoto
        ? 'Change photo'
        : 'Add profile photo';
    final subtitle = hasPhoto && !isLoading
        ? 'Looks good. Tap to replace it.'
        : 'JPG or PNG. Shown to venue administrators with your requests.';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 84),
        child: Row(
          children: [
            _Avatar(
              photoPath: photoPath,
              photoBytes: photoBytes,
              showEdit: hasPhoto && !isLoading,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.rowTitle),
                  const SizedBox(height: 4),
                  Text(subtitle, style: AppText.caption),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String? photoPath;
  final Uint8List? photoBytes;
  final bool showEdit;

  const _Avatar({
    required this.photoPath,
    required this.photoBytes,
    required this.showEdit,
  });

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoBytes != null || photoPath != null;
    return SizedBox(
      width: 72,
      height: 72,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: hasPhoto
                ? ClipOval(
                    child: photoBytes != null
                        ? Image.memory(
                            photoBytes!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              color: AppColors.border,
                              child: const Icon(
                                Icons.person,
                                color: Colors.white,
                              ),
                            ),
                          )
                        : Image.file(
                            File(photoPath!),
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              color: AppColors.border,
                              child: const Icon(
                                Icons.person,
                                color: Colors.white,
                              ),
                            ),
                          ),
                  )
                : CustomPaint(
                    painter: _DashedCirclePainter(),
                    child: const Center(
                      child: Icon(
                        Icons.photo_camera_outlined,
                        size: 24,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
          ),
          Positioned(
            left: 48,
            top: 46,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: showEdit ? AppColors.button : AppColors.lime,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.scaffold, width: 3),
              ),
              child: Icon(
                showEdit ? Icons.edit_outlined : Icons.add,
                size: showEdit ? 14 : 16,
                color: showEdit ? Colors.white : AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 1.5;
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - strokeWidth / 2;
    canvas.drawCircle(
      center,
      size.width / 2,
      Paint()..color = AppColors.inputFill,
    );

    final paint = Paint()
      ..color = AppColors.dashedStroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final circumference = 2 * math.pi * radius;
    // Figma dash pattern: 5 on / 5 off, adjusted to close evenly.
    final count = (circumference / 10).round();
    final step = 2 * math.pi / count;
    final rect = Rect.fromCircle(center: center, radius: radius);
    for (var i = 0; i < count; i++) {
      canvas.drawArc(rect, i * step, step / 2, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
