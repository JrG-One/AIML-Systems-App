import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../models/question_model.dart';

class QnaProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instanceFor(
    app: Firebase.app(),
    databaseId: 'aimlsystems-app-db',
  );
  final String _collectionPath = 'qna_questions';

  final List<Question> _questions = [];
  List<Question> get questions => _questions;

  final bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Fetches questions for a specific session or general chat.
  Stream<List<Question>> streamQuestions({String? sessionId, String? type, bool isAdmin = false, String? currentUserId}) {
    Query query = _firestore.collection(_collectionPath);

    if (type != null) {
      query = query.where('type', isEqualTo: type);
    }
    if (sessionId != null) {
      query = query.where('sessionId', isEqualTo: sessionId);
    }

    // For non-admins, show approved questions OR their own pending questions
    if (!isAdmin) {
      if (currentUserId != null) {
        query = query.where(
          Filter.or(
            Filter('isApproved', isEqualTo: true),
            Filter('userId', isEqualTo: currentUserId),
          ),
        );
      } else {
        query = query.where('isApproved', isEqualTo: true);
      }
    }

    // Sort by upvotes (desc) and then timestamp (desc)
    return query
        .orderBy('upvoteCount', descending: true)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Question.fromFirestore(doc)).toList();
    });
  }

  /// Submits a new question.
  Future<void> submitQuestion({
    required String type,
    String? sessionId,
    required String targetName,
    required String userId,
    required String userName,
    required String text,
  }) async {
    try {
      final docRef = _firestore.collection(_collectionPath).doc();
      final question = Question(
        id: docRef.id,
        type: type,
        sessionId: sessionId,
        targetName: targetName,
        userId: userId,
        userName: userName,
        text: text,
        timestamp: DateTime.now(),
        upvotes: [],
        upvoteCount: 0,
      );

      await docRef.set(question.toFirestore());
    } catch (e) {
      debugPrint('Error submitting question: $e');
      rethrow;
    }
  }

  /// Toggles an upvote for a question.
  Future<void> toggleUpvote(String questionId, String userId) async {
    try {
      final docRef = _firestore.collection(_collectionPath).doc(questionId);
      
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(docRef);
        if (!snapshot.exists) return;

        final question = Question.fromFirestore(snapshot);
        List<String> upvotes = List.from(question.upvotes);

        if (upvotes.contains(userId)) {
          upvotes.remove(userId);
        } else {
          upvotes.add(userId);
        }

        transaction.update(docRef, {
          'upvotes': upvotes,
          'upvoteCount': upvotes.length,
        });
      });
    } catch (e) {
      debugPrint('Error toggling upvote: $e');
      rethrow;
    }
  }

  /// Adds a comment/reply to a question.
  Future<void> addComment(String questionId, Comment comment) async {
    try {
      await _firestore.collection(_collectionPath).doc(questionId).update({
        'comments': FieldValue.arrayUnion([comment.toMap()]),
        'isAnswered': true,
      });
    } catch (e) {
      debugPrint('Error adding comment: $e');
      rethrow;
    }
  }

  /// Approves a question (Admin only).
  Future<void> approveQuestion(String questionId) async {
    try {
      await _firestore.collection(_collectionPath).doc(questionId).update({
        'isApproved': true,
      });
    } catch (e) {
      debugPrint('Error approving question: $e');
      rethrow;
    }
  }

  /// Deletes a question (Admin only).
  Future<void> deleteQuestion(String questionId) async {
    try {
      await _firestore.collection(_collectionPath).doc(questionId).delete();
    } catch (e) {
      debugPrint('Error deleting question: $e');
      rethrow;
    }
  }

  /// Updates a question's text (User only before approval).
  Future<void> updateQuestion(String questionId, String newText) async {
    try {
      await _firestore.collection(_collectionPath).doc(questionId).update({
        'text': newText,
      });
    } catch (e) {
      debugPrint('Error updating question: $e');
      rethrow;
    }
  }
}
