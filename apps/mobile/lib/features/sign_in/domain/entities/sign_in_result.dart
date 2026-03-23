
class SignInResult {
  final String token;      
  final String? refreshToken;
  final Map<String, dynamic>? user; 

  const SignInResult({
    required this.token,
    this.refreshToken,
    this.user,
  });
}
