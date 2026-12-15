import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zipo_user/features/profile_SetupScreen/model/complete_profile_response.dart';
import 'package:zipo_user/features/profile_SetupScreen/repository/profile_setup_repository.dart';
import 'package:zipo_user/helpers/sp_helper.dart';
import 'package:zipo_user/providers/view_model.dart';
import 'package:zipo_user/services/fcm_service.dart';
import 'package:zipo_user/utils/sp_keys.dart' as sp_keys;

class ProfileSetupViewModel extends ViewModel {
  final ProfileSetupRepository _repository;

  ProfileSetupViewModel({ProfileSetupRepository? repository})
      : _repository = repository ?? ProfileSetupRepository();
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

  Future<CompleteProfileResponse?> completeProfile({
    String fcmToken = '',
    ValueChanged<String>? onError,
  }) async {
    if (isLoading) return null;
    isLoading = true;
    bool errorHandled = false;
    try {
      final resolvedFcmToken = fcmToken.trim().isNotEmpty
          ? fcmToken.trim()
          : await FcmService.instance.getToken();
      CompleteProfileResponse? result;
      await _repository.completeProfile(
        firstName: firstNameController.text.trim(),
        lastName: lastNameController.text.trim(),
        email: emailController.text.trim(),
        acceptedTerms: _agreedToTerms,
        fcmToken: resolvedFcmToken,
        onSuccess: (value) {
          result = value;
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim();
          onError?.call(
            msg.isNotEmpty
                ? msg
                : 'Failed to complete profile. Please try again.',
          );
        },
      );

      if (result != null) {
        await _persistAuthSession(result!);
      }
      return result;
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to complete profile. Please try again.');
      }
      return null;
    } finally {
      isLoading = false;
    }
  }

  Future<void> _persistAuthSession(CompleteProfileResponse response) async {
    final token = response.token;
    if (token != null && token.isNotEmpty) {
      await SpHelper.saveString(sp_keys.keyToken, token);
    }
    final user = response.user;
    if (user != null) {
      if (user.id > 0) {
        await SpHelper.saveString(sp_keys.keyUserId, user.id.toString());
      }
      if (user.phoneNumber.isNotEmpty) {
        await SpHelper.saveString(sp_keys.keyUseMobile, user.phoneNumber);
      }
      if (user.fullName != null && user.fullName!.isNotEmpty) {
        await SpHelper.saveString(sp_keys.keyUserName, user.fullName!);
      }
      if (user.email != null && user.email!.isNotEmpty) {
        await SpHelper.saveString(sp_keys.keyEmail, user.email!);
      }
    }
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    super.dispose();
  }
}
