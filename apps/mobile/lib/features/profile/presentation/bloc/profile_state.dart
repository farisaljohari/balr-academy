import 'dart:io';

import 'package:balr_mobile_app/features/profile/data/models/profile_model.dart';
import 'package:equatable/equatable.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

class ProfileLoaded extends ProfileState {
  final ProfileModel profile;
  final bool isEditMode;
  final bool isSaving;
  final bool isUploadingPicture;
  final File? localImageFile;

  const ProfileLoaded({
    required this.profile,
    this.isEditMode = false,
    this.isSaving = false,
    this.isUploadingPicture = false,
    this.localImageFile,
  });

  ProfileLoaded copyWith({
    ProfileModel? profile,
    bool? isEditMode,
    bool? isSaving,
    bool? isUploadingPicture,
    File? localImageFile,
    bool clearLocalImage = false,
  }) {
    return ProfileLoaded(
      profile: profile ?? this.profile,
      isEditMode: isEditMode ?? this.isEditMode,
      isSaving: isSaving ?? this.isSaving,
      isUploadingPicture: isUploadingPicture ?? this.isUploadingPicture,
      localImageFile: clearLocalImage ? null : (localImageFile ?? this.localImageFile),
    );
  }

  @override
  List<Object?> get props => [profile, isEditMode, isSaving, isUploadingPicture, localImageFile];
}

class ProfileError extends ProfileState {
  final String message;
  const ProfileError(this.message);

  @override
  List<Object?> get props => [message];
}
