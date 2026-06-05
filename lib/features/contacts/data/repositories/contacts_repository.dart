import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/firebase_constants.dart';
import '../models/user_model.dart';

final contactsRepositoryProvider = Provider((ref) => ContactsRepository(
      firestore: FirebaseFirestore.instance,
    ));

class ContactsRepository {
  final FirebaseFirestore firestore;

  ContactsRepository({required this.firestore});

  Future<List<UserModel>> getRegisteredContacts() async {
    try {
      // For email-based authentication, we'll show all registered users
      // In a production app, you might want to implement a friend system instead
      
      final querySnapshot = await firestore
          .collection(FirebaseConstants.usersCollection)
          .limit(100) // Limit to first 100 users
          .get();

      final List<UserModel> registeredUsers = [];
      
      for (var doc in querySnapshot.docs) {
        registeredUsers.add(UserModel.fromMap(doc.data()));
      }

      return registeredUsers;
    } catch (e) {
      return [];
    }
  }

  Future<void> refreshContacts() async {
    // For manual refresh if needed in the future
    try {
      await getRegisteredContacts();
    } catch (e) {
      // Silently fail
    }
  }
}
