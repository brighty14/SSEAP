import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isCodeSent = false;
  bool get isCodeSent => _isCodeSent;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  Future<void> sendOTP(String phoneNumber) async {
    _isLoading = true;
    await _authService.sendOTP(
      phoneNumber,
      onCodeSent: () {
        _isLoading = false;
        _isCodeSent = true;
        notifyListeners();
      },
      onError: (error) {
        _isLoading = false;
        _errorMessage = error;
        notifyListeners();
      },
    );
  }

  Future<bool> verifyOTP(String smsCode) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final userCredential = await _authService.verifyOTP(smsCode);
      _isLoading = false;
      notifyListeners();
      return userCredential != null;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Invalid OTP or verification failed';
      notifyListeners();
      return false;
    }
  }

  void resetState() {
    _isCodeSent = false;
    _isLoading = false;
    _errorMessage = '';
    notifyListeners();
  }
}
