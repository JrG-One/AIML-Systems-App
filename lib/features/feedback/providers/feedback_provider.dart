import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FeedbackProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  Future<bool> submitFeedback({
    required String uid,
    required double rating,
    required String comments,
  }) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      await _firestore.collection('feedback').add({
        'uid': uid,
        'rating': rating,
        'comments': comments,
        'created_at': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint('Failed to submit feedback: $e');
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
