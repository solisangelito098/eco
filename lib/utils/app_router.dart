import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../screens/splash_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/home_screen.dart';
import '../screens/insect_list_screen.dart';
import '../screens/insect_detail_screen.dart';
import '../screens/add_insect_screen.dart';
import '../screens/edit_insect_screen.dart';
import '../screens/quiz_screen.dart';
import '../screens/api_facts_screen.dart';
import '../screens/profile_screen.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
      GoRoute(path: '/insects', builder: (_, __) => const InsectListScreen()),
      GoRoute(
        path: '/insects/:id',
        builder: (_, state) =>
            InsectDetailScreen(insectId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/add', builder: (_, __) => const AddInsectScreen()),
      GoRoute(
        path: '/edit/:id',
        builder: (_, state) =>
            EditInsectScreen(insectId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/quiz', builder: (_, __) => const QuizScreen()),
      GoRoute(path: '/facts', builder: (_, __) => const ApiFactsScreen()),
      GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
    ],
  );
}
