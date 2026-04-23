import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/application_model.dart';
import 'dart:io';
import 'dart:convert';
import 'package:firebase_storage/firebase_storage.dart';

class ApplicationProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  List<ApplicationModel> _userApplications = [];
  List<ApplicationModel> get userApplications => _userApplications;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> fetchMyApplications() async {
    final user = _auth.currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _db
          .collection('Applications')
          .where('userId', isEqualTo: user.uid)
          .get();

      _userApplications = snapshot.docs
          .map((doc) => ApplicationModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      debugPrint("Error fetching applications: \$e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> applyForScheme(String schemeId, Map<String, File> documents, [Map<String, String> existingDocumentUrls = const {}]) async {
    final user = _auth.currentUser;
    if (user == null) return false;

    _isLoading = true;
    notifyListeners();

    try {
      Map<String, String> uploadedDocs = Map<String, String>.from(existingDocumentUrls);
      
      for (var entry in documents.entries) {
        String docName = entry.key;
        File file = entry.value;
        final bytes = await file.readAsBytes();
        
        // Firestore limit is 1MB. If larger than 800KB, use the local path instead of base64
        String urlToSave;
        if (bytes.length < 800000) {
          urlToSave = base64Encode(bytes);
        } else {
          urlToSave = file.path; 
        }
        
        uploadedDocs[docName] = urlToSave;
        
        // Also save to UserDocuments collection for the "Uploads" section
        await _db.collection('UserDocuments').add({
           'userId': user.uid,
           'schemeId': schemeId,
           'documentName': docName,
           'fileName': file.path.split(Platform.pathSeparator).last,
           'url': urlToSave,
           'uploadedAt': DateTime.now().toIso8601String(),
        });
      }

      final app = ApplicationModel(
        id: '', // Firestore auto-generates
        userId: user.uid,
        schemeId: schemeId,
        status: 'Applied',
        uploadedDocuments: uploadedDocs,
        appliedAt: DateTime.now(),
      );

      await _db.collection('Applications').add(app.toMap());
      await fetchMyApplications(); // refresh
      
      return true;
    } catch (e) {
      debugPrint("Error applying: \$e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> withdrawApplication(String applicationId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _db.collection('Applications').doc(applicationId).delete();
      _userApplications.removeWhere((app) => app.id == applicationId);
      return true;
    } catch (e) {
      debugPrint("Error withdrawing: \$e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
