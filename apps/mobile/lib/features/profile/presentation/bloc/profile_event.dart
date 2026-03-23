import 'dart:io';
import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class LoadProfile extends ProfileEvent {
  const LoadProfile();
}

class UpdateProfile extends ProfileEvent {
  final Map<String, dynamic> fields;
  const UpdateProfile(this.fields);

  @override
  List<Object?> get props => [fields];
}

class UploadProfilePicture extends ProfileEvent {
  final File imageFile;
  const UploadProfilePicture(this.imageFile);

  @override
  List<Object?> get props => [imageFile];
}

class RemoveProfilePicture extends ProfileEvent {
  const RemoveProfilePicture();
}

class ToggleEditMode extends ProfileEvent {
  const ToggleEditMode();
}
