import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/models/friend_request_model.dart';
import '../../data/repositories/friend_request_repository.dart';
import '../../../contacts/data/models/user_model.dart';

final pendingRequestsProvider = StreamProvider<List<FriendRequestModel>>((ref) {
  final currentUser = FirebaseAuth.instance.currentUser;
  if (currentUser == null) return Stream.value([]);

  return ref
      .watch(friendRequestRepositoryProvider)
      .getPendingRequests(currentUser.uid);
});

final sentRequestsProvider = StreamProvider<List<FriendRequestModel>>((ref) {
  final currentUser = FirebaseAuth.instance.currentUser;
  if (currentUser == null) return Stream.value([]);

  return ref
      .watch(friendRequestRepositoryProvider)
      .getSentRequests(currentUser.uid);
});

final friendsListProvider = StreamProvider<List<UserModel>>((ref) {
  final currentUser = FirebaseAuth.instance.currentUser;
  if (currentUser == null) return Stream.value([]);

  return ref.watch(friendRequestRepositoryProvider).getFriends(currentUser.uid);
});

final friendRequestControllerProvider = Provider((ref) {
  return FriendRequestController(
    repository: ref.watch(friendRequestRepositoryProvider),
  );
});

class FriendRequestController {
  final FriendRequestRepository repository;

  FriendRequestController({required this.repository});

  Future<void> sendFriendRequest({
    required UserModel sender,
    required UserModel receiver,
  }) async {
    await repository.sendFriendRequest(
      sender: sender,
      receiver: receiver,
    );
  }

  Future<void> acceptRequest(String requestId) async {
    await repository.acceptFriendRequest(requestId);
  }

  Future<void> rejectRequest(String requestId) async {
    await repository.rejectFriendRequest(requestId);
  }

  Future<void> cancelRequest(String requestId) async {
    await repository.cancelFriendRequest(requestId);
  }

  Future<bool> areFriends(String userId1, String userId2) async {
    return await repository.areFriends(userId1, userId2);
  }

  Future<String?> getRequestStatus(String userId1, String userId2) async {
    return await repository.getRequestStatus(userId1, userId2);
  }
}
