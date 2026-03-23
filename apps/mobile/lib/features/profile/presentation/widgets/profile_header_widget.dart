import 'dart:io';

import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/features/profile/data/models/profile_model.dart';
import 'package:flutter/material.dart';

class ProfileHeaderWidget extends StatelessWidget {
  final ProfileModel profile;
  final bool isUploadingPicture;
  final File? localImageFile;
  final VoidCallback onCameraTap;

  const ProfileHeaderWidget({
    super.key,
    required this.profile,
    required this.isUploadingPicture,
    required this.onCameraTap,
    this.localImageFile,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Gold gradient background with curved bottom
        Container(
          width: double.infinity,
          height: 180,
          decoration: const BoxDecoration(
            gradient: AppColors.goldGradientVertical,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(32),
              bottomRight: Radius.circular(32),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Column(
              children: [
                const Text(
                  'PROFILE',
                  style: TextStyle(
                    color: AppColors.textColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.0,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Avatar card overlapping the gradient
        Positioned(
          left: 0,
          right: 0,
          top: 56,
          child: Center(
            child: Container(
              width: MediaQuery.of(context).size.width - 48,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              decoration: BoxDecoration(
                color: const Color(0xFF141414),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.goldMiddle.withValues(alpha: 0.15),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildAvatar(),
                  const SizedBox(height: 14),
                  Text(
                    (profile.fullName ?? 'PLAYER').toUpperCase(),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.whiteColor,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (profile.position != null) ...[
                        _buildBadge(
                          icon: Icons.sports_soccer,
                          text: profile.position!,
                        ),
                        const SizedBox(width: 10),
                      ],
                      if (profile.gender != null)
                        _buildBadge(
                          icon: profile.gender!.toUpperCase() == 'FEMALE'
                              ? Icons.person_2
                              : Icons.person,
                          text: profile.gender![0] +
                              profile.gender!.substring(1).toLowerCase(),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBadge({required IconData icon, required String text}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.goldMiddle.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.goldMiddle.withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.goldMiddle),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.goldMiddle,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return Stack(
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                AppColors.goldStart.withValues(alpha: 0.6),
                AppColors.goldMiddle.withValues(alpha: 0.6),
                AppColors.goldEnd.withValues(alpha: 0.6),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.all(3),
          child: Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF141414),
            ),
            padding: const EdgeInsets.all(2),
            child: ClipOval(
              child: _buildAvatarContent(),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: GestureDetector(
            onTap: onCameraTap,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: AppColors.goldGradientHorizontal,
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF141414),
                  width: 2.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.goldMiddle.withValues(alpha: 0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.camera_alt,
                size: 14,
                color: AppColors.textColor,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarContent() {
    if (localImageFile != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.file(localImageFile!, fit: BoxFit.cover),
          if (isUploadingPicture)
            Container(
              color: Colors.black.withValues(alpha: 0.4),
              child: const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor:
                      AlwaysStoppedAnimation<Color>(AppColors.goldMiddle),
                ),
              ),
            ),
        ],
      );
    }

    if (profile.profilePicture != null) {
      return Image.network(
        profile.profilePicture!,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            color: const Color(0xFF1A1A1A),
            child: const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor:
                    AlwaysStoppedAnimation<Color>(AppColors.goldMiddle),
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          debugPrint('Profile image load error: $error');
          return _buildDefaultAvatar();
        },
      );
    }

    return _buildDefaultAvatar();
  }

  Widget _buildDefaultAvatar() {
    final isFemale = profile.gender?.toUpperCase() == 'FEMALE';
    return Image.asset(
      isFemale
          ? 'assets/images/avatar_female.png'
          : 'assets/images/avatar_male.png',
      fit: BoxFit.cover,
    );
  }
}
