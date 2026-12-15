import 'package:flutter/foundation.dart';
import 'package:zipo_user/features/profile/model/saved_place_item.dart';
import 'package:zipo_user/features/profile/repository/saved_places_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

export 'package:zipo_user/features/profile/model/saved_place_item.dart';

class SavedPlacesViewModel extends ViewModel {
  final SavedPlacesRepository _repository;

  SavedPlacesViewModel({SavedPlacesRepository? repository})
      : _repository = repository ?? SavedPlacesRepository();

  List<SavedPlaceItem> _savedPlaces = [];
  List<SavedPlaceItem> get savedPlaces => List.unmodifiable(_savedPlaces);

  List<SavedPlaceItem> _recentPlaces = [];
  List<SavedPlaceItem> get recentPlaces => List.unmodifiable(_recentPlaces);

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> fetchSavedPlaces({ValueChanged<String>? onError}) async {
    isLoading = true;
    _errorMessage = null;
    bool errorHandled = false;
    try {
      await _repository.getSavedPlaces(
        onSuccess: (data) {
          _savedPlaces = data.savedPlaces;
          _recentPlaces = data.recentPlaces;
          _errorMessage = null;
          notifyListeners();
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to load saved places.';
          _errorMessage = msg;
          notifyListeners();
          onError?.call(msg);
        },
      );
    } catch (_) {
      if (!errorHandled) {
        const fallback = 'Failed to load saved places.';
        _errorMessage = fallback;
        notifyListeners();
        onError?.call(fallback);
      }
    } finally {
      isLoading = false;
    }
  }

  Future<bool> addPlace({
    required String label,
    required String address,
    ValueChanged<String>? onError,
  }) async {
    final trimmedLabel = label.trim();
    final trimmedAddress = address.trim();
    if (trimmedLabel.isEmpty || trimmedAddress.isEmpty) return false;
    if (_isSaving) return false;

    _isSaving = true;
    notifyListeners();
    bool errorHandled = false;

    try {
      SavedPlaceItem? created;
      await _repository.addSavedPlace(
        label: trimmedLabel,
        address: trimmedAddress,
        onSuccess: (item) {
          created = item;
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to save place.';
          onError?.call(msg);
        },
      );
      if (created != null) {
        _savedPlaces = [..._savedPlaces, created!];
        notifyListeners();
        return true;
      }
      return false;
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to save place.');
      }
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
