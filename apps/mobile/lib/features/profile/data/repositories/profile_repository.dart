import 'dart:io';

import 'package:balr_mobile_app/features/profile/data/datasources/profile_remote_ds.dart';
import 'package:balr_mobile_app/features/profile/data/models/profile_model.dart';

class ProfileRepository {
  final ProfileRemoteDataSource _dataSource;

  ProfileRepository({ProfileRemoteDataSource? dataSource})
      : _dataSource = dataSource ?? ProfileRemoteDataSource();

  Future<ProfileModel> getProfile() => _dataSource.getProfile();

  Future<ProfileModel> updateProfile(Map<String, dynamic> fields) =>
      _dataSource.updateProfile(fields);

  Future<String> uploadProfilePicture(File imageFile) =>
      _dataSource.uploadProfilePicture(imageFile);

  Future<void> removeProfilePicture() =>
      _dataSource.removeProfilePicture();

  Future<void> sendDeleteAccountOtp(String password) =>
      _dataSource.sendDeleteAccountOtp(password);

  Future<void> deleteAccount(String password, String otpCode) =>
      _dataSource.deleteAccount(password, otpCode);

  Future<Map<String, dynamic>> submitRating({
    required int rating,
    String? review,
  }) =>
      _dataSource.submitRating(rating: rating, review: review);

  Future<Map<String, dynamic>?> getUserRating() =>
      _dataSource.getUserRating();
}
