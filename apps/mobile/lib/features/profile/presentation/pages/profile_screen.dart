import 'package:balr_mobile_app/core/constants/app_colors.dart';
import 'package:balr_mobile_app/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:balr_mobile_app/features/profile/presentation/bloc/profile_event.dart';
import 'package:balr_mobile_app/features/profile/presentation/bloc/profile_state.dart';
import 'package:balr_mobile_app/features/profile/presentation/widgets/image_picker_bottom_sheet.dart';
import 'package:balr_mobile_app/features/profile/presentation/widgets/profile_account_section_widget.dart';
import 'package:balr_mobile_app/features/profile/presentation/widgets/profile_app_section_widget.dart';
import 'package:balr_mobile_app/features/profile/presentation/widgets/profile_header_widget.dart';
import 'package:balr_mobile_app/features/profile/presentation/widgets/profile_info_section_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileBloc()..add(const LoadProfile()),
      child: const _ProfileScreenContent(),
    );
  }
}

class _ProfileScreenContent extends StatelessWidget {
  const _ProfileScreenContent();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: SafeArea(
        child: BlocConsumer<ProfileBloc, ProfileState>(
          listener: (context, state) {},
          builder: (context, state) {
            if (state is ProfileLoading || state is ProfileInitial) {
              return _buildShimmer();
            }
            if (state is ProfileError) {
              return _buildError(context, state.message);
            }
            if (state is ProfileLoaded) {
              return _buildLoaded(context, state);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildLoaded(BuildContext context, ProfileLoaded state) {
    final bloc = context.read<ProfileBloc>();

    return SingleChildScrollView(
      child: Column(
        children: [
          // Header with overlapping card — needs extra bottom space
          SizedBox(
            height: 310,
            child: ProfileHeaderWidget(
              profile: state.profile,
              isUploadingPicture: state.isUploadingPicture,
              localImageFile: state.localImageFile,
              onCameraTap: () async {
                final file = await showImagePickerSheet(
                  context,
                  hasExistingPhoto: state.profile.profilePicture != null,
                  onRemove: () => bloc.add(const RemoveProfilePicture()),
                );
                if (file != null) {
                  bloc.add(UploadProfilePicture(file));
                }
              },
            ),
          ),

          // Sections
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 8),
                ProfileInfoSectionWidget(
                  profile: state.profile,
                  isEditMode: state.isEditMode,
                  isSaving: state.isSaving,
                  onToggleEdit: () => bloc.add(const ToggleEditMode()),
                  onSave: (fields) => bloc.add(UpdateProfile(fields)),
                ),
                const SizedBox(height: 24),
                ProfileAccountSectionWidget(profile: state.profile),
                const SizedBox(height: 24),
                const ProfileAppSectionWidget(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmer() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Header shimmer
          Shimmer.fromColors(
            baseColor: const Color(0xFF1A1A1A),
            highlightColor: AppColors.whiteColor.withValues(alpha: 0.05),
            period: const Duration(milliseconds: 1200),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  height: 180,
                  decoration: const BoxDecoration(
                    color: Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(32),
                      bottomRight: Radius.circular(32),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    width: double.infinity,
                    height: 140,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1A),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: List.generate(3, (index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Shimmer.fromColors(
                    baseColor: const Color(0xFF1A1A1A),
                    highlightColor:
                        AppColors.whiteColor.withValues(alpha: 0.05),
                    period: const Duration(milliseconds: 1200),
                    child: Container(
                      width: double.infinity,
                      height: 100,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A1A),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.whiteColor.withValues(alpha: 0.06),
              ),
              child: Icon(
                Icons.error_outline,
                color: AppColors.whiteColor.withValues(alpha: 0.4),
                size: 36,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Failed to load profile',
              style: TextStyle(
                color: AppColors.whiteColor,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(
                  color: AppColors.whiteColor.withValues(alpha: 0.5),
                  fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 48,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradientVertical,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.goldMiddle.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    context.read<ProfileBloc>().add(const LoadProfile());
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      'RETRY',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textColor,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
