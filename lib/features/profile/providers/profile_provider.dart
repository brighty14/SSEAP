import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile.dart';

class ProfileProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  UserProfile? _userProfile;
  UserProfile? get userProfile => _userProfile;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> fetchProfile() async {
    final user = _auth.currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final doc = await _db.collection('Users').doc(user.uid).get();
      if (doc.exists) {
        _userProfile = UserProfile.fromMap(doc.data()!, user.uid);
      } else {
        _userProfile = UserProfile(uid: user.uid, phone: user.phoneNumber ?? '');
      }
    } catch (e) {
      debugPrint("Error fetching profile: \$e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void updateLocalProfile(UserProfile updatedProfile) {
    _userProfile = updatedProfile;
    notifyListeners();
  }

  Future<bool> saveProfileToFirestore() async {
    if (_userProfile == null) return false;
    _isLoading = true;
    notifyListeners();

    try {
      await _db.collection('Users').doc(_userProfile!.uid).set(_userProfile!.toMap(), SetOptions(merge: true));
      return true;
    } catch (e) {
      debugPrint("Error saving profile: \$e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
