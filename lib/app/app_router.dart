import 'package:go_router/go_router.dart';

import '../features/bmi_calculator/presentation/bmi_screen.dart';
import '../features/chandrastama/presentation/chandrastama_screen.dart';
import '../features/coin_toss/presentation/coin_toss_screen.dart';
import '../features/compass/presentation/compass_screen.dart';
import '../features/days_calculator/presentation/days_screen.dart';
import '../features/dice/presentation/dice_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/name_wheel/presentation/name_wheel_screen.dart';
import '../features/nutrition_calculator/presentation/nutrition_screen.dart';
import '../features/privacy/presentation/privacy_screen.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    GoRoute(path: '/days', builder: (context, state) => const DaysScreen()),
    GoRoute(
      path: '/chandrastama',
      builder: (context, state) => const ChandrastamaScreen(),
    ),
    GoRoute(path: '/dice', builder: (context, state) => const DiceScreen()),
    GoRoute(
      path: '/coin-toss',
      builder: (context, state) => const CoinTossScreen(),
    ),
    GoRoute(
      path: '/name-wheel',
      builder: (context, state) => const NameWheelScreen(),
    ),
    GoRoute(path: '/bmi', builder: (context, state) => const BmiScreen()),
    GoRoute(
        path: '/nutrition',
        builder: (context, state) => const NutritionScreen()),
    GoRoute(
      path: '/privacy',
      builder: (context, state) => const PrivacyScreen(),
    ),
    GoRoute(
      path: '/compass',
      builder: (context, state) => const CompassScreen(),
    ),
  ],
);
