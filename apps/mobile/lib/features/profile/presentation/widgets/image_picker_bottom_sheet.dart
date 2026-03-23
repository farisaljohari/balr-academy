import 'dart:io';
import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

enum _PhotoAction { camera, gallery, remove }

Future<File?> showImagePickerSheet(
  BuildContext context, {
  bool hasExistingPhoto = false,
  VoidCallback? onRemove,
}) async {
  final action = await showModalBottomSheet<_PhotoAction>(
    context: context,
    backgroundColor: const Color(0xFF1A1A1A),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'PROFILE PHOTO',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _buildOption(
              context,
              icon: Icons.camera_alt_outlined,
              label: 'Take Photo',
              action: _PhotoAction.camera,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Divider(color: Color(0xFF2A2A2A), height: 1),
            ),
            _buildOption(
              context,
              icon: Icons.photo_library_outlined,
              label: 'Choose from Gallery',
              action: _PhotoAction.gallery,
            ),
            if (hasExistingPhoto) ...[
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Divider(color: Color(0xFF2A2A2A), height: 1),
              ),
              _buildOption(
                context,
                icon: Icons.delete_outline,
                label: 'Remove Photo',
                action: _PhotoAction.remove,
                isDestructive: true,
              ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      );
    },
  );

  if (action == null) return null;

  if (action == _PhotoAction.remove) {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Remove Photo',
          style: TextStyle(color: AppColors.whiteColor),
        ),
        content: Text(
          'Are you sure you want to remove your profile photo?',
          style: TextStyle(color: AppColors.whiteColor.withValues(alpha: 0.6)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppColors.whiteColor.withValues(alpha: 0.5)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Remove',
              style: TextStyle(color: AppColors.errorColor),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      onRemove?.call();
    }
    return null;
  }

  final source = action == _PhotoAction.camera
      ? ImageSource.camera
      : ImageSource.gallery;

  final picker = ImagePicker();
  final pickedFile = await picker.pickImage(
    source: source,
    maxWidth: 800,
    maxHeight: 800,
    imageQuality: 85,
  );

  if (pickedFile == null) return null;
  return File(pickedFile.path);
}

Widget _buildOption(
  BuildContext context, {
  required IconData icon,
  required String label,
  required _PhotoAction action,
  bool isDestructive = false,
}) {
  final color = isDestructive ? AppColors.errorColor : AppColors.goldMiddle;
  return ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    leading: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 20),
    ),
    title: Text(
      label,
      style: TextStyle(
        color: isDestructive ? AppColors.errorColor : Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
    ),
    onTap: () => Navigator.pop(context, action),
  );
}
