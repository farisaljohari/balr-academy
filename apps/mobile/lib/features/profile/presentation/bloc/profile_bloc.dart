import 'package:balr_mobile_app/features/profile/data/repositories/profile_repository.dart';
import 'package:balr_mobile_app/core/utils/error_helpers.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository _repository;

  ProfileBloc({ProfileRepository? repository})
      : _repository = repository ?? ProfileRepository(),
        super(const ProfileInitial()) {
    on<LoadProfile>(_onLoadProfile);
    on<UpdateProfile>(_onUpdateProfile);
    on<UploadProfilePicture>(_onUploadProfilePicture);
    on<RemoveProfilePicture>(_onRemoveProfilePicture);
    on<ToggleEditMode>(_onToggleEditMode);
  }

  Future<void> _onLoadProfile(
    LoadProfile event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileLoading());
    try {
      final profile = await _repository.getProfile();
      emit(ProfileLoaded(profile: profile));
    } catch (e) {
      emit(ProfileError(extractErrorMessage(e)));
    }
  }

  Future<void> _onUpdateProfile(
    UpdateProfile event,
    Emitter<ProfileState> emit,
  ) async {
    final currentState = state;
    if (currentState is! ProfileLoaded) return;

    emit(currentState.copyWith(isSaving: true));
    try {
      final updatedProfile = await _repository.updateProfile(event.fields);
      emit(ProfileLoaded(profile: updatedProfile, isEditMode: false));
    } catch (e) {
      emit(currentState.copyWith(isSaving: false));
    }
  }

  Future<void> _onUploadProfilePicture(
    UploadProfilePicture event,
    Emitter<ProfileState> emit,
  ) async {
    final currentState = state;
    if (currentState is! ProfileLoaded) return;

    // Show local image immediately for instant feedback
    emit(currentState.copyWith(
      isUploadingPicture: true,
      localImageFile: event.imageFile,
    ));
    try {
      final newUrl = await _repository.uploadProfilePicture(event.imageFile);
      emit(ProfileLoaded(
        profile: currentState.profile.copyWith(profilePicture: newUrl),
      ));
    } catch (e) {
      emit(currentState.copyWith(isUploadingPicture: false, clearLocalImage: true));
    }
  }

  Future<void> _onRemoveProfilePicture(
    RemoveProfilePicture event,
    Emitter<ProfileState> emit,
  ) async {
    final currentState = state;
    if (currentState is! ProfileLoaded) return;

    emit(currentState.copyWith(isUploadingPicture: true, clearLocalImage: true));
    try {
      await _repository.removeProfilePicture();
      emit(ProfileLoaded(
        profile: currentState.profile.copyWith(profilePicture: null, clearProfilePicture: true),
      ));
    } catch (e) {
      emit(currentState.copyWith(isUploadingPicture: false));
    }
  }

  void _onToggleEditMode(
    ToggleEditMode event,
    Emitter<ProfileState> emit,
  ) {
    final currentState = state;
    if (currentState is! ProfileLoaded) return;
    emit(currentState.copyWith(isEditMode: !currentState.isEditMode));
  }
}
