import 'package:flutter/material.dart';

class SignupController {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final FocusNode nameFocus = FocusNode();
  final FocusNode dobFocus = FocusNode();
  final TextEditingController confirmPasswordController = TextEditingController();

  final FocusNode emailFocus = FocusNode();
  final FocusNode passwordFocus = FocusNode();
  final FocusNode confirmPasswordFocus = FocusNode();

  bool agreedToTerms = false;
  int currentStep = 0;

  List<String> selectedPositions = [];

  void dispose() {
    nameController.dispose();
    dobController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    nameFocus.dispose();
    dobFocus.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
    confirmPasswordFocus.dispose();
  }

  bool validatePersonalInfo() {
    return nameController.text.trim().isNotEmpty &&
        dobController.text.trim().isNotEmpty;
  }

  bool validatePositions() {
    return selectedPositions.isNotEmpty;
  }

  bool validateEmailPassword() {
    return emailController.text.trim().isNotEmpty &&
        passwordController.text.trim().isNotEmpty;
  }
}
