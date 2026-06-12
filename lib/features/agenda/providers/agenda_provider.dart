import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/session_model.dart';
import '../../auth/providers/auth_provider.dart';

class AgendaProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<SessionModel> _sessions = [];
  bool _isLoading = false;
  String? _errorMessage;
  
  List<SessionModel> get sessions => _sessions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AgendaProvider() {
    fetchSessions();
  }

  Future<void> fetchSessions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Use Firestore default offline persistence to fetch even without network
      final snapshot = await _firestore
          .collection('sessions')
          .orderBy('start_time')
          .get(const GetOptions(source: Source.serverAndCache));
          
      _sessions = snapshot.docs
          .map((doc) => SessionModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      _errorMessage = 'Failed to load agenda: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(AuthProvider authProvider, String sessionId) async {
    final user = authProvider.user;
    if (user == null) return;
    
    final isFavorite = user.favoriteSessions.contains(sessionId);
    List<String> updatedFavorites = List.from(user.favoriteSessions);
    
    if (isFavorite) {
      updatedFavorites.remove(sessionId);
    } else {
      updatedFavorites.add(sessionId);
    }
    
    try {
      await authProvider.updateUser(user.copyWith(favoriteSessions: updatedFavorites));
    } catch (e) {
      debugPrint('Failed to toggle favorite: $e');
    }
  }
}
