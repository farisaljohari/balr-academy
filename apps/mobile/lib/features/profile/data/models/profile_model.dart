class ProfileModel {
  final String uuid;
  final String email;
  final String? fullName;
  final String? dateOfBirth;
  final String? position;
  final String? gender;
  final String? country;
  final String? profilePicture;
  final bool isUserVerified;

  const ProfileModel({
    required this.uuid,
    required this.email,
    this.fullName,
    this.dateOfBirth,
    this.position,
    this.gender,
    this.country,
    this.profilePicture,
    this.isUserVerified = false,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      uuid: json['uuid'] ?? '',
      email: json['email'] ?? '',
      fullName: json['fullName'],
      dateOfBirth: json['dateOfBirth'],
      position: json['position'],
      gender: json['gender'],
      country: json['country'],
      profilePicture: json['profilePicture'],
      isUserVerified: json['isUserVerified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'email': email,
      'fullName': fullName,
      'dateOfBirth': dateOfBirth,
      'position': position,
      'gender': gender,
      'country': country,
      'profilePicture': profilePicture,
      'isUserVerified': isUserVerified,
    };
  }

  ProfileModel copyWith({
    String? uuid,
    String? email,
    String? fullName,
    String? dateOfBirth,
    String? position,
    String? gender,
    String? country,
    String? profilePicture,
    bool clearProfilePicture = false,
    bool? isUserVerified,
  }) {
    return ProfileModel(
      uuid: uuid ?? this.uuid,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      position: position ?? this.position,
      gender: gender ?? this.gender,
      country: country ?? this.country,
      profilePicture: clearProfilePicture ? null : (profilePicture ?? this.profilePicture),
      isUserVerified: isUserVerified ?? this.isUserVerified,
    );
  }
}
