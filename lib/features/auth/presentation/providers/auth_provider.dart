import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/auth_repository.dart';
import '../../../contacts/data/models/user_model.dart';

final authStateProvider = StreamProvider<User?>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.authStateChanges;
});

final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  final authRepository = ref.watch(authRepositoryProvider);
  final user = authRepository.currentUser;
  
  if (user == null) return null;
  
  return await authRepository.getUserData(user.uid);
});

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AsyncValue<User?>>((ref) {
  return AuthNotifier(ref.watch(authRepositoryProvider));
});

class AuthNotifier extends StateNotifier<AsyncValue<User?>> {
  final AuthRepository _authRepository;

  AuthNotifier(this._authRepository) : super(const AsyncValue.loading()) {
    _authRepository.authStateChanges.listen((user) {
      state = AsyncValue.data(user);
    });
  }

  Future<void> signUpWithEmail(String email, String password) async {
    try {
      state = const AsyncValue.loading();
      await _authRepository.signUpWithEmail(
        email: email,
        password: password,
      );
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  Future<void> signInWithEmail(String email, String password) async {
    try {
      state = const AsyncValue.loading();
      await _authRepository.signInWithEmail(
        email: email,
        password: password,
      );
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _authRepository.sendPasswordResetEmail(email);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> createUserProfile({
    required String uid,
    required String email,
    required String displayName,
    required String photoUrl,
    required String about,
  }) async {
    try {
      await _authRepository.createUserDocument(
        uid: uid,
        email: email,
        displayName: displayName,
        photoUrl: photoUrl,
        about: about,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> checkUserExists(String uid) async {
    return await _authRepository.checkUserExists(uid);
  }

  Future<void> updateOnlineStatus(bool isOnline) async {
    final user = _authRepository.currentUser;
    if (user != null) {
      await _authRepository.updateOnlineStatus(user.uid, isOnline);
    }
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
    state = const AsyncValue.data(null);
  }
}

// Legacy controller for backwards compatibility
final authControllerProvider = Provider((ref) {
  return AuthController(
    authRepository: ref.watch(authRepositoryProvider),
  );
});

class AuthController {
  final AuthRepository authRepository;

  AuthController({required this.authRepository});

  Future<void> createUserProfile({
    required String uid,
    required String email,
    required String displayName,
    required String photoUrl,
    required String about,
  }) async {
    try {
      await authRepository.createUserDocument(
        uid: uid,
        email: email,
        displayName: displayName,
        photoUrl: photoUrl,
        about: about,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> checkUserExists(String uid) async {
    return await authRepository.checkUserExists(uid);
  }

  Future<void> updateOnlineStatus(bool isOnline) async {
    final user = authRepository.currentUser;
    if (user != null) {
      await authRepository.updateOnlineStatus(user.uid, isOnline);
    }
  }

  Future<void> signOut() async {
    await authRepository.signOut();
  }
}

