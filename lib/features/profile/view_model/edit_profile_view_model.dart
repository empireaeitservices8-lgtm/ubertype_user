import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zipo_user/providers/view_model.dart';

class EditProfileViewModel extends ViewModel {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController fullNameController =
      TextEditingController(text: 'Alex Morgan');
  final TextEditingController phoneController =
      TextEditingController(text: '+91 98765 43210');
  final TextEditingController emailController =
      TextEditingController(text: 'alex.morgan@email.com');
  final TextEditingController languageController =
      TextEditingController(text: 'English');

  final ImagePicker _picker = ImagePicker();
  final List<String> languages = const ['English', 'Hindi', 'Japanese'];

  File? _profileImage;
  File? get profileImage => _profileImage;

  String get userInitial {
    final trimmed = fullNameController.text.trim();
    return trimmed.isEmpty ? 'A' : trimmed[0].toUpperCase();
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

  void setLanguage(String language) {
    languageController.text = language;
    notifyListeners();
  }

  void onNameChanged(String _) {
    notifyListeners();
  }

  String? validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your full name';
    }
    return null;
  }

  String? validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Please enter your email address';
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(email)) return 'Please enter a valid email address';
    return null;
  }

  bool validateForm() {
    return formKey.currentState?.validate() ?? false;
  }

  @override
  void dispose() {
    fullNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    languageController.dispose();
    super.dispose();
  }
}
