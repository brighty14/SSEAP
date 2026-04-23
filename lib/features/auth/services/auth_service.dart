import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart'; // For kIsWeb

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? _verificationId;
  ConfirmationResult? _confirmationResult;

  // Send OTP
  Future<void> sendOTP(String phoneNumber, {
    required Function() onCodeSent,
    required Function(String) onError,
  }) async {
    try {
      if (kIsWeb) {
        _confirmationResult = await _auth.signInWithPhoneNumber(phoneNumber);
        onCodeSent();
      } else {
        await _auth.verifyPhoneNumber(
          phoneNumber: phoneNumber,
          verificationCompleted: (PhoneAuthCredential credential) async {
            await _auth.signInWithCredential(credential);
          },
          verificationFailed: (FirebaseAuthException e) {
            onError(e.message ?? 'Verification failed');
          },
          codeSent: (String verificationId, int? resendToken) {
            _verificationId = verificationId;
            onCodeSent();
          },
          codeAutoRetrievalTimeout: (String verificationId) {
            _verificationId = verificationId;
          },
        );
      }
    } catch (e) {
      onError(e.toString());
    }
  }

  // Verify OTP
  Future<UserCredential?> verifyOTP(String smsCode) async {
    if (kIsWeb) {
      if (_confirmationResult == null) return null;
      return await _confirmationResult!.confirm(smsCode);
    } else {
      if (_verificationId == null) return null;
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: smsCode,
      );
      return await _auth.signInWithCredential(credential);
    }
  }

  // Current User
  User? get currentUser => _auth.currentUser;

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
