import 'package:flutter/material.dart';

class SigninController {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final FocusNode emailFocus = FocusNode();
  final FocusNode passwordFocus = FocusNode();

  void initListeners() {
    emailFocus.addListener(() => notifyListeners());
    passwordFocus.addListener(() => notifyListeners());
  }

  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
  }

  void notifyListeners() {}
}
