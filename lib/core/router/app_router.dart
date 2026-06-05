import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/email_login_screen.dart';
import '../../features/auth/presentation/screens/profile_setup_screen.dart';
import '../../features/chat/presentation/screens/chat_list_screen.dart';
import '../../features/chat/presentation/screens/chat_screen.dart';
import '../../features/contacts/presentation/screens/new_chat_screen.dart';
import '../../features/media/presentation/screens/image_viewer_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/friends/presentation/screens/friend_requests_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  // Read authControllerProvider synchronously here (outside the async redirect)
  // so Riverpod doesn't complain about ref usage after a dependency change.
  final authController = ref.read(authControllerProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) async {
      final user = authState.value;
      final isAuthRoute = state.matchedLocation.startsWith('/login') ||
                          state.matchedLocation.startsWith('/profile-setup');

      if (user == null) {
        return isAuthRoute ? null : '/login';
      }

      // Check if user has completed profile setup
      final userExists = await authController.checkUserExists(user.uid);

      if (!userExists && state.matchedLocation != '/profile-setup') {
        return '/profile-setup';
      }

      if (state.matchedLocation == '/login' && userExists) {
        return '/chats';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const EmailLoginScreen(),
      ),
      GoRoute(
        path: '/profile-setup',
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: '/chats',
        builder: (context, state) => const ChatListScreen(),
      ),
      GoRoute(
        path: '/chats/:chatId',
        builder: (context, state) {
          final chatId = state.pathParameters['chatId']!;
          return ChatScreen(chatId: chatId);
        },
      ),
      GoRoute(
        path: '/new-chat',
        builder: (context, state) => const NewChatScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/friend-requests',
        builder: (context, state) => const FriendRequestsScreen(),
      ),
      GoRoute(
        path: '/image-viewer',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return ImageViewerScreen(
            imageUrl: extra?['imageUrl'] ?? '',
          );
        },
      ),
    ],
  );
});
