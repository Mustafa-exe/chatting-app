import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/firebase_constants.dart';
import '../models/user_model.dart';

final userRepositoryProvider = Provider((ref) => UserRepository(
      firestore: FirebaseFirestore.instance,
    ));

class UserRepository {
  final FirebaseFirestore firestore;

  UserRepository({required this.firestore});

  Future<UserModel?> getUserById(String uid) async {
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

  Stream<UserModel?> getUserStream(String uid) {
    try {
      return firestore
          .collection(FirebaseConstants.usersCollection)
          .doc(uid)
          .snapshots()
          .map((doc) {
        if (doc.exists) {
          return UserModel.fromMap(doc.data()!);
        }
        return null;
      });
    } catch (e) {
      return Stream.value(null);
    }
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    try {
      await firestore
          .collection(FirebaseConstants.usersCollection)
          .doc(uid)
          .update(data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updatePhotoUrl(String uid, String photoUrl) async {
    try {
      await firestore
          .collection(FirebaseConstants.usersCollection)
          .doc(uid)
          .update({FirebaseConstants.photoUrl: photoUrl});
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateDisplayName(String uid, String displayName) async {
    try {
      await firestore
          .collection(FirebaseConstants.usersCollection)
          .doc(uid)
          .update({FirebaseConstants.displayName: displayName});
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateAbout(String uid, String about) async {
    try {
      await firestore
          .collection(FirebaseConstants.usersCollection)
          .doc(uid)
          .update({FirebaseConstants.about: about});
    } catch (e) {
      rethrow;
    }
  }
}
