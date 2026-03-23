class SignupData {
  final String email;
  final String password;
  final String fullName;
  /// ISO-8601 "YYYY-MM-DD"
  final String dateOfBirth;
  /// one position code like "ST"
  final String position;
  /// "MALE" or "FEMALE"
  final String? gender;
  /// ISO 3166-1 alpha-2 code (e.g. "SA")
  final String? country;
  final bool policyAgreement;
  final String otpCode;

  const SignupData({
    required this.email,
    required this.password,
    required this.fullName,
    required this.dateOfBirth,
    required this.position,
    this.gender,
    this.country,
    required this.policyAgreement,
    required this.otpCode,
  });

  Map<String, dynamic> toJson() => {
    "email": email,
    "password": password,
    "fullName": fullName,
    "dateOfBirth": dateOfBirth,
    "position": position,
    if (gender != null) "gender": gender,
    if (country != null) "country": country,
    "policyAgreement": policyAgreement,
    "otpCode": otpCode,
  };
}
