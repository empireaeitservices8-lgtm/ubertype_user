import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zipo_user/features/profile/model/account_profile_model.dart';
import 'package:zipo_user/features/profile/repository/profile_repository.dart';
import 'package:zipo_user/helpers/sp_helper.dart';
import 'package:zipo_user/providers/view_model.dart';
import 'package:zipo_user/utils/sp_keys.dart' as sp_keys;

class EditProfileViewModel extends ViewModel {
  final ProfileRepository _repository;

  EditProfileViewModel({ProfileRepository? repository})
      : _repository = repository ?? ProfileRepository();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController languageController =
      TextEditingController(text: 'English');

  final ImagePicker _picker = ImagePicker();
  final List<String> languages = const ['English', 'Hindi', 'Japanese'];

  File? _profileImage;
  File? get profileImage => _profileImage;

  String? _profilePhotoUrl;
  String? get profilePhotoUrl => _profilePhotoUrl;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  String get userInitial {
    final trimmed = fullNameController.text.trim();
    return trimmed.isEmpty ? 'U' : trimmed[0].toUpperCase();
  }

  Future<void> fetchProfile({ValueChanged<String>? onError}) async {
    isLoading = true;
    bool errorHandled = false;
    try {
      await _repository.getProfile(
        onSuccess: (profile) {
          _applyProfile(profile);
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to load profile.';
          onError?.call(msg);
        },
      );
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to load profile.');
      }
    } finally {
      isLoading = false;
    }
  }

  void _applyProfile(AccountProfileModel profile) {
    fullNameController.text = profile.fullName.isNotEmpty
        ? profile.fullName
        : '${profile.firstName} ${profile.lastName}'.trim();
    phoneController.text = profile.phoneNumber;
    emailController.text = profile.email;
    _profilePhotoUrl = profile.profilePhoto;
    notifyListeners();
  }

  Future<AccountProfileModel?> saveProfile({
    ValueChanged<String>? onError,
  }) async {
    if (_isSaving) return null;
    _isSaving = true;
    notifyListeners();
    bool errorHandled = false;

    final fullName = fullNameController.text.trim();
    final parts = fullName.split(RegExp(r'\s+'));
    final firstName = parts.isNotEmpty ? parts.first : '';
    final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';
    final email = emailController.text.trim();

    try {
      AccountProfileModel? updated;
      await _repository.updateProfile(
        firstName: firstName,
        lastName: lastName,
        email: email,
        onSuccess: (profile) {
          updated = profile;
          _applyProfile(profile);
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to update profile.';
          onError?.call(msg);
        },
      );

      if (updated != null) {
        if (updated!.fullName.isNotEmpty) {
          await SpHelper.saveString(sp_keys.keyUserName, updated!.fullName);
        }
        if (updated!.email.isNotEmpty) {
          await SpHelper.saveString(sp_keys.keyEmail, updated!.email);
        }
      }
      return updated;
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to update profile.');
      }
      return null;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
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
