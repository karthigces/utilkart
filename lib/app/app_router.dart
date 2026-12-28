import 'package:go_router/go_router.dart';

import '../features/bmi_calculator/presentation/bmi_screen.dart';
import '../features/days_calculator/presentation/days_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/nutrition_calculator/presentation/nutrition_screen.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    GoRoute(path: '/days', builder: (context, state) => const DaysScreen()),
    GoRoute(path: '/bmi', builder: (context, state) => const BmiScreen()),
    GoRoute(
        path: '/nutrition',
        builder: (context, state) => const NutritionScreen()),
  ],
);
