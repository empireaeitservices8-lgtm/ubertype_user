import 'package:flutter/material.dart';
import 'package:zipo_user/features/booking_flow/model/offer_model.dart';
import 'package:zipo_user/features/booking_flow/repository/offers_repository.dart';
import 'package:zipo_user/providers/view_model.dart';

export 'package:zipo_user/features/booking_flow/model/offer_model.dart';

class OffersViewModel extends ViewModel {
  final OffersRepository _repository;

  OffersViewModel({OffersRepository? repository})
      : _repository = repository ?? OffersRepository();

  final TextEditingController promoController = TextEditingController();

  String? _appliedCode;
  String? get appliedCode => _appliedCode;

  ValidateOfferResponse? _lastValidation;
  ValidateOfferResponse? get lastValidation => _lastValidation;

  List<PromoOfferItem> _offers = [];
  List<PromoOfferItem> get offers => List.unmodifiable(_offers);

  bool _isApplying = false;
  bool get isApplying => _isApplying;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> fetchOffers({ValueChanged<String>? onError}) async {
    isLoading = true;
    _errorMessage = null;
    bool errorHandled = false;
    try {
      await _repository.getOffers(
        onSuccess: (items) {
          _offers = items;
          _errorMessage = null;
          notifyListeners();
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Failed to load offers.';
          _errorMessage = msg;
          notifyListeners();
          onError?.call(msg);
        },
      );
    } catch (_) {
      if (!errorHandled) {
        const fallback = 'Failed to load offers.';
        _errorMessage = fallback;
        notifyListeners();
        onError?.call(fallback);
      }
    } finally {
      isLoading = false;
    }
  }

  Future<ValidateOfferResponse?> applyCode(
    String code, {
    String fare = '240.00',
    ValueChanged<String>? onError,
  }) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) {
      onError?.call('Please enter a promo code');
      return null;
    }
    if (_isApplying) return null;

    _isApplying = true;
    notifyListeners();
    bool errorHandled = false;

    try {
      ValidateOfferResponse? result;
      await _repository.validateOffer(
        code: normalized,
        fare: fare,
        onSuccess: (value) {
          result = value;
        },
        onError: (err) {
          errorHandled = true;
          final msg = err.message.trim().isNotEmpty
              ? err.message.trim()
              : 'Invalid promo code.';
          onError?.call(msg);
        },
      );

      if (result != null) {
        if (result!.valid) {
          _appliedCode = result!.offer?.code.isNotEmpty == true
              ? result!.offer!.code
              : normalized;
          _lastValidation = result;
          promoController.text = _appliedCode!;
          promoController.selection = TextSelection.fromPosition(
            TextPosition(offset: _appliedCode!.length),
          );
          notifyListeners();
          return result;
        } else {
          final msg = (result!.message?.trim().isNotEmpty ?? false)
              ? result!.message!.trim()
              : 'Promo code is not valid for this ride.';
          onError?.call(msg);
          return null;
        }
      }
      return null;
    } catch (_) {
      if (!errorHandled) {
        onError?.call('Failed to validate promo code.');
      }
      return null;
    } finally {
      _isApplying = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    promoController.dispose();
    super.dispose();
  }
}
