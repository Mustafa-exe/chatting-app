import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/friend_request_model.dart';
import '../../../contacts/data/models/user_model.dart';

final friendRequestRepositoryProvider = Provider((ref) => FriendRequestRepository(
      firestore: FirebaseFirestore.instance,
    ));

class FriendRequestRepository {
  final FirebaseFirestore firestore;

  FriendRequestRepository({required this.firestore});

  // Send friend request
  Future<void> sendFriendRequest({
    required UserModel sender,
    required UserModel receiver,
  }) async {
    try {
      // Check if request already exists
      final existing = await firestore
          .collection('friendRequests')
          .where('senderId', isEqualTo: sender.uid)
          .where('receiverId', isEqualTo: receiver.uid)
          .where('status', isEqualTo: 'pending')
          .get();

      if (existing.docs.isNotEmpty) {
        throw Exception('Friend request already sent');
      }

      // Check if reverse request exists (receiver already sent to sender)
      final reverse = await firestore
          .collection('friendRequests')
          .where('senderId', isEqualTo: receiver.uid)
          .where('receiverId', isEqualTo: sender.uid)
          .where('status', isEqualTo: 'pending')
          .get();

      if (reverse.docs.isNotEmpty) {
        throw Exception('This user already sent you a friend request');
      }

      // Check if already friends
      final alreadyFriends = await areFriends(sender.uid, receiver.uid);
      if (alreadyFriends) {
        throw Exception('Already friends');
      }

      final requestId = firestore.collection('friendRequests').doc().id;

      final request = FriendRequestModel(
        requestId: requestId,
        senderId: sender.uid,
        senderName: sender.displayName,
        senderPhoto: sender.photoUrl,
        senderEmail: sender.phoneNumber, // Contains email
        receiverId: receiver.uid,
        receiverName: receiver.displayName,
        receiverPhoto: receiver.photoUrl,
        receiverEmail: receiver.phoneNumber, // Contains email
        status: 'pending',
        createdAt: DateTime.now(),
      );

      await firestore
          .collection('friendRequests')
          .doc(requestId)
          .set(request.toMap());
    } catch (e) {
      rethrow;
    }
  }

  // Get pending requests received by user
  Stream<List<FriendRequestModel>> getPendingRequests(String userId) {
    try {
      return firestore
          .collection('friendRequests')
          .where('receiverId', isEqualTo: userId)
          .where('status', isEqualTo: 'pending')
          .snapshots()
          .map((snapshot) {
        final requests = snapshot.docs
            .map((doc) => FriendRequestModel.fromMap(doc.data()))
            .toList();
        // Sort in Dart — avoids requiring a composite Firestore index
        requests.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return requests;
      });
    } catch (e) {
      return Stream.value([]);
    }
  }

  // Get sent requests by user
  Stream<List<FriendRequestModel>> getSentRequests(String userId) {
    try {
      return firestore
          .collection('friendRequests')
          .where('senderId', isEqualTo: userId)
          .where('status', isEqualTo: 'pending')
          .snapshots()
          .map((snapshot) {
        final requests = snapshot.docs
            .map((doc) => FriendRequestModel.fromMap(doc.data()))
            .toList();
        // Sort in Dart — avoids requiring a composite Firestore index
        requests.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return requests;
      });
    } catch (e) {
      return Stream.value([]);
    }
  }

  // Accept friend request
  Future<void> acceptFriendRequest(String requestId) async {
    try {
      await firestore.collection('friendRequests').doc(requestId).update({
        'status': 'accepted',
        'respondedAt': Timestamp.now(),
      });
    } catch (e) {
      rethrow;
    }
  }

  // Reject friend request
  Future<void> rejectFriendRequest(String requestId) async {
    try {
      await firestore.collection('friendRequests').doc(requestId).update({
        'status': 'rejected',
        'respondedAt': Timestamp.now(),
      });
    } catch (e) {
      rethrow;
    }
  }

  // Cancel sent friend request
  Future<void> cancelFriendRequest(String requestId) async {
    try {
      await firestore.collection('friendRequests').doc(requestId).delete();
    } catch (e) {
      rethrow;
    }
  }

  // Get friends list (accepted requests)
  Stream<List<UserModel>> getFriends(String userId) {
    try {
      return firestore
          .collection('friendRequests')
          .where('status', isEqualTo: 'accepted')
          .snapshots()
          .asyncMap((snapshot) async {
        final friendIds = <String>{};

        for (var doc in snapshot.docs) {
          final request = FriendRequestModel.fromMap(doc.data());
          if (request.senderId == userId) {
            friendIds.add(request.receiverId);
          } else if (request.receiverId == userId) {
            friendIds.add(request.senderId);
          }
        }

        if (friendIds.isEmpty) return <UserModel>[];

        // Fetch user details for friends
        final friends = <UserModel>[];
        for (var friendId in friendIds) {
          final userDoc =
              await firestore.collection('users').doc(friendId).get();
          if (userDoc.exists) {
            friends.add(UserModel.fromMap(userDoc.data()!));
          }
        }

        return friends;
      });
    } catch (e) {
      return Stream.value([]);
    }
  }

  // Check if two users are friends
  Future<bool> areFriends(String userId1, String userId2) async {
    try {
      final query1 = await firestore
          .collection('friendRequests')
          .where('senderId', isEqualTo: userId1)
          .where('receiverId', isEqualTo: userId2)
          .where('status', isEqualTo: 'accepted')
          .get();

      if (query1.docs.isNotEmpty) return true;

      final query2 = await firestore
          .collection('friendRequests')
          .where('senderId', isEqualTo: userId2)
          .where('receiverId', isEqualTo: userId1)
          .where('status', isEqualTo: 'accepted')
          .get();

      return query2.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // Check request status between two users
  Future<String?> getRequestStatus(String userId1, String userId2) async {
    try {
      // Check if userId1 sent to userId2
      final query1 = await firestore
          .collection('friendRequests')
          .where('senderId', isEqualTo: userId1)
          .where('receiverId', isEqualTo: userId2)
          .where('status', isEqualTo: 'pending')
          .get();

      if (query1.docs.isNotEmpty) return 'sent';

      // Check if userId2 sent to userId1
      final query2 = await firestore
          .collection('friendRequests')
          .where('senderId', isEqualTo: userId2)
          .where('receiverId', isEqualTo: userId1)
          .where('status', isEqualTo: 'pending')
          .get();

      if (query2.docs.isNotEmpty) return 'received';

      // Check if friends
      final isFriends = await areFriends(userId1, userId2);
      if (isFriends) return 'friends';

      return null; // No relationship
    } catch (e) {
      return null;
    }
  }
}
