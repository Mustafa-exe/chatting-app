import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/contacts_repository.dart';

final registeredContactsProvider = FutureProvider<List<UserModel>>((ref) async {
  final contactsRepository = ref.watch(contactsRepositoryProvider);
  final allUsers = await contactsRepository.getRegisteredContacts();
  
  // Filter out the current user
  final currentUser = FirebaseAuth.instance.currentUser;
  if (currentUser == null) return allUsers;
  
  return allUsers.where((user) => user.uid != currentUser.uid).toList();
});
