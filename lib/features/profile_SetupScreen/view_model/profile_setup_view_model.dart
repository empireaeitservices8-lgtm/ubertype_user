import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zipo_user/providers/view_model.dart';

class ProfileSetupViewModel extends ViewModel {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  File? _profileImage;
  File? get profileImage => _profileImage;

  bool _agreedToTerms = true;
  bool get agreedToTerms => _agreedToTerms;

  String? _termsError;
  String? get termsError => _termsError;

  void toggleTerms() {
    _agreedToTerms = !_agreedToTerms;
    if (_agreedToTerms && _termsError != null) {
      _termsError = null;
    }
    notifyListeners();
  }

  Future<void> pickProfilePhoto() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) {
      _profileImage = File(picked.path);
      notifyListeners();
    }
  }

  String? validateFirstName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your first name';
    }
    return null;
  }

  String? validateLastName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your last name';
    }
    return null;
  }

  String? validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Please enter your email address';
    }
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  bool validateProfile() {
    final isFormValid = formKey.currentState?.validate() ?? false;
    if (!_agreedToTerms) {
      _termsError = 'Please agree to the Terms of Service and Privacy Policy';
      notifyListeners();
      return false;
    }
    if (_termsError != null) {
      _termsError = null;
      notifyListeners();
    }
    return isFormValid;
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    super.dispose();
  }
}
