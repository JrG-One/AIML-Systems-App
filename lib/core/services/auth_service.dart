import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../models/user_model.dart';

/// Centralised authentication service wrapping Firebase Auth + Firestore.
///
/// Handles email/password and Google sign-in flows, and manages the
/// corresponding user document in the `users` collection.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instanceFor(
    app: Firebase.app(),
    databaseId: 'aimlsystems-app-db',
  );
  
  // Strict separation for AIMLSystems 2026 conference
  static const String tenantId = 'aimlsystems-1jtxl';
  static const String usersCollection = 'aimlsystems_users';
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  AuthService() {
    _auth.tenantId = tenantId;
  }

  /// Currently authenticated Firebase user (nullable).
  User? get currentUser => _auth.currentUser;

  /// Stream of auth-state changes.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── Email / Password ──────────────────────────────────────────────

  /// Register with email & password and create a Firestore user doc.
  Future<UserModel> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await credential.user?.updateDisplayName(name);

    final userModel = UserModel(
      uid: credential.user!.uid,
      email: email,
      name: name,
      role: email.toLowerCase() == 'admin@aimlsystems.org' ? 'admin' : 'attendee',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _firestore
        .collection(usersCollection)
        .doc(userModel.uid)
        .set(userModel.toFirestore());

    return userModel;
  }

  /// Sign in with existing email & password.
  Future<UserModel?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _fetchUserModel(credential.user!.uid);
  }

  // ── Google Sign-In ────────────────────────────────────────────────

  /// Authenticate via Google and create/update the Firestore user doc.
  Future<UserModel?> signInWithGoogle() async {
    try {
      User? user;
      String? emailToUse;
      String? nameToUse;
      String? photoToUse;

      if (kIsWeb) {
        // Native Firebase popup for Web (no external clientId needed if Firebase configured)
        final googleProvider = GoogleAuthProvider();
        final userCredential = await _auth.signInWithPopup(googleProvider);
        user = userCredential.user;
        emailToUse = user?.email;
        nameToUse = user?.displayName;
        photoToUse = user?.photoURL;
      } else {
        // GoogleSignIn plugin for Mobile
        await _googleSignIn.initialize();
        GoogleSignInAccount? googleUser;
        try {
          googleUser = await _googleSignIn.authenticate();
        } catch (e) {
          print('GoogleSignIn authenticate error: $e');
        }
        if (googleUser == null) return null;

        final googleAuth = googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          idToken: googleAuth.idToken,
        );

        final userCredential = await _auth.signInWithCredential(credential);
        user = userCredential.user;
        emailToUse = user?.email ?? googleUser.email;
        nameToUse = user?.displayName ?? googleUser.displayName;
        photoToUse = user?.photoURL ?? googleUser.photoUrl;
      }

      if (user == null) return null;

      // Check if user doc exists; if not, bootstrap it.
      final docSnap =
          await _firestore.collection(usersCollection).doc(user.uid).get();

      if (!docSnap.exists) {
        final userModel = UserModel(
          uid: user.uid,
          email: emailToUse ?? '',
          name: nameToUse ?? '',
          photoUrl: photoToUse,
          role: (emailToUse ?? '').toLowerCase() == 'admin@aimlsystems.org' ? 'admin' : 'attendee',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await _firestore
            .collection(usersCollection)
            .doc(user.uid)
            .set(userModel.toFirestore());
        return userModel;
      }

      return UserModel.fromFirestore(docSnap);
    } catch (e) {
      print('Google Auth Error: $e');
      return null;
    }
  }

  // ── Password Reset ────────────────────────────────────────────────

  /// Send a password-reset email.
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // ── Sign Out ──────────────────────────────────────────────────────

  /// Sign out from both Firebase and Google.
  Future<void> signOut() async {
    try {
      if (!kIsWeb) {
        await _googleSignIn.signOut();
      }
    } catch (_) {}
    await _auth.signOut();
  }

  // ── Helpers ───────────────────────────────────────────────────────

  /// Fetches the [UserModel] for the given UID from Firestore.
  Future<UserModel?> _fetchUserModel(String uid) async {
    final doc = await _firestore.collection(usersCollection).doc(uid).get();
    if (doc.exists) return UserModel.fromFirestore(doc);
    return null;
  }

  /// Public accessor – useful for refreshing profile data.
  Future<UserModel?> getUserModel(String uid) => _fetchUserModel(uid);

  /// Updates the [UserModel] in Firestore.
  Future<void> updateUserModel(UserModel user) async {
    await _firestore
        .collection(usersCollection)
        .doc(user.uid)
        .set(user.toFirestore(), SetOptions(merge: true));
  }
}
