import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/document_model.dart';
import 'package:url_launcher/url_launcher.dart';

class DocumentProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<DocumentModel> _userDocuments = [];
  List<DocumentModel> get userDocuments => _userDocuments;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> fetchMyDocuments() async {
    final user = _auth.currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _db
          .collection('UserDocuments')
          .where('userId', isEqualTo: user.uid)
          .get();

      _userDocuments = snapshot.docs
          .map((doc) => DocumentModel.fromMap(doc.data(), doc.id))
          .toList();
      
      // Sort by uploadedAt descending
      _userDocuments.sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
    } catch (e) {
      debugPrint("Error fetching documents: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> openDocument(String url) async {
    try {
      Uri uri;
      if (url.startsWith('/')) {
        uri = Uri.file(url);
      } else if (url.length > 500) {
        // likely base64 string, url_launcher cannot handle pure base64 strings directly.
        debugPrint("Base64 string cannot be launched externally directly without temp file");
        return;
      } else {
        uri = Uri.parse(url);
      }
      
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        debugPrint("Could not launch URL");
      }
    } catch (e) {
      debugPrint("URL launch error: $e");
    }
  }
}
