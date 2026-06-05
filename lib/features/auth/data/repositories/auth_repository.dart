import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/firebase_constants.dart';
import '../../../contacts/data/models/user_model.dart';

final authRepositoryProvider = Provider((ref) => AuthRepository(
      auth: FirebaseAuth.instance,
      firestore: FirebaseFirestore.instance,
      messaging: FirebaseMessaging.instance,
    ));

class AuthRepository {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final FirebaseMessaging messaging;

  AuthRepository({
    required this.auth,
    required this.firestore,
    required this.messaging,
  });

  Stream<User?> get authStateChanges => auth.authStateChanges();

  User? get currentUser => auth.currentUser;

  // Email/Password Authentication
  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> createUserDocument({
    required String uid,
    required String email,
    required String displayName,
    required String photoUrl,
    required String about,
  }) async {
    try {
      final fcmToken = await messaging.getToken() ?? '';
      
      final user = UserModel(
        uid: uid,
        phoneNumber: email, // Store email in phoneNumber field for compatibility
        displayName: displayName,
        photoUrl: photoUrl,
        about: about,
        lastSeen: DateTime.now(),
        isOnline: true,
        createdAt: DateTime.now(),
        fcmToken: fcmToken,
      );

      await firestore
          .collection(FirebaseConstants.usersCollection)
          .doc(uid)
          .set(user.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> checkUserExists(String uid) async {
    try {
      final doc = await firestore
          .collection(FirebaseConstants.usersCollection)
          .doc(uid)
          .get();
      return doc.exists;
    } catch (e) {
      return false;
    }
  }

  Future<UserModel?> getUserData(String uid) async {
    try {
      final doc = await firestore
          .collection(FirebaseConstants.usersCollection)
          .doc(uid)
          .get();
      
      if (doc.exists) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> updateFCMToken(String uid) async {
    try {
      final fcmToken = await messaging.getToken() ?? '';
      await firestore
          .collection(FirebaseConstants.usersCollection)
          .doc(uid)
          .update({FirebaseConstants.fcmToken: fcmToken});
    } catch (e) {
      // Silently fail if update fails
    }
  }

  Future<void> updateOnlineStatus(String uid, bool isOnline) async {
    try {
      await firestore
          .collection(FirebaseConstants.usersCollection)
          .doc(uid)
          .update({
        FirebaseConstants.isOnline: isOnline,
        FirebaseConstants.lastSeen: Timestamp.now(),
      });
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> signOut() async {
    try {
      final uid = currentUser?.uid;
      if (uid != null) {
        await updateOnlineStatus(uid, false);
      }
      await auth.signOut();
    } catch (e) {
      rethrow;
    }
  }
}
