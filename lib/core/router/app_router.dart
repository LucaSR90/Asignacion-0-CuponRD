import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/coupons/presentation/screens/home_screen.dart';
import '../../features/coupons/presentation/screens/search_screen.dart';
import '../../features/coupons/presentation/screens/categories_screen.dart';
import '../../features/coupons/presentation/screens/coupon_detail_screen.dart';
import '../../features/favorites/presentation/screens/favorites_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/scanner/presentation/screens/scanner_screen.dart';
import '../../shared/presentation/screens/main_screen.dart';
import '../../shared/presentation/screens/splash_screen.dart';
import '../../shared/presentation/screens/onboarding_screen.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      // Splash
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      // Onboarding
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      // Auth Routes
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      // Main App Shell (Home, Categories, Scanner, Favorites, Profile)
      GoRoute(
        path: '/home',
        builder: (context, state) => const MainScreen(),
      ),
      // Mantener rutas individuales si se navega directamente, 
      // pero ahora MainScreen maneja la navegación principal.
      GoRoute(
        path: '/categories',
        builder: (context, state) => const MainScreen(),
      ),
      GoRoute(
        path: '/favorites',
        builder: (context, state) => const MainScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const MainScreen(),
      ),
      GoRoute(
        path: '/scanner',
        builder: (context, state) => const MainScreen(),
      ),
      // Coupon Detail
      GoRoute(
        path: '/coupon/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return CouponDetailScreen(couponId: id);
        },
      ),
    ],
  );
});
