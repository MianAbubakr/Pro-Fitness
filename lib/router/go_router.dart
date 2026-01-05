import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pro_fitness/screens/categories/categories_screen.dart';
import 'package:pro_fitness/screens/controller/main_screen.dart';
import 'package:pro_fitness/screens/editProfile/edit_profile_screen.dart';
import 'package:pro_fitness/screens/favorite/my_favorite_screen.dart';
import 'package:pro_fitness/screens/forgotPassword/forgot_password_screen.dart';
import 'package:pro_fitness/screens/forgotPassword/verify_forgot_password_screen.dart';
import 'package:pro_fitness/screens/mealDetail/meal_detail_screen.dart';
import 'package:pro_fitness/screens/myProgress/progress_screen.dart';
import 'package:pro_fitness/screens/notification/notification_screen.dart';
import 'package:pro_fitness/screens/onboarding/onboarding_screen.dart';
import 'package:pro_fitness/screens/signIn/login_screen.dart';
import 'package:pro_fitness/screens/signUp/proflingSteps/final_success_screen.dart';
import 'package:pro_fitness/screens/signUp/proflingSteps/profiling_steps_screen.dart';
import 'package:pro_fitness/screens/signUp/signUp_screen.dart';
import 'package:pro_fitness/screens/training/active_workout_screen.dart';
import 'package:pro_fitness/screens/training/training_detail_screen.dart';
import 'package:pro_fitness/screens/training/traning_screen.dart';
import 'package:pro_fitness/screens/welcome/welcome_screen.dart';

import '../models/exercise_model.dart';
import '../models/meal_model.dart';

final GoRouter appRouter = GoRouter(
  // Use a redirect to check if user is logged in
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const RootNavigation(),),
    GoRoute(path: '/welcome_screen', builder: (context, state) => const WelcomeScreen(),),
    GoRoute(path: '/onboarding', builder: (context, state) => const OnboardingScreen(),),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen(),),
    GoRoute(path: '/forgot_password', builder: (context, state) => const ForgotPasswordScreen(),),
    GoRoute(path: '/verify_forgot_password', builder: (context, state) => const VerifyForgotPasswordScreen(),),
    GoRoute(path: '/signup', builder: (context, state) => const SignUpScreen(),),
    GoRoute(path: '/profiling_steps', builder: (context, state) => const ProfilingStepsScreen(),),
    GoRoute(path: '/final_success', builder: (context, state) => const FinalSuccessScreen(),),
    GoRoute(path: '/main_screen', builder: (context, state) => const MainScreen(),),
    GoRoute(path: '/progress', builder: (context, state) => const ProgressScreen()),
    GoRoute(path: '/training', builder: (context, state) => const TrainingScreen()),
    GoRoute(path: '/categories', builder: (context, state) => const CategoriesScreen()),
    GoRoute(path: '/notifications', builder: (context, state) => const NotificationsScreen()),
    GoRoute(path: '/favorites', builder: (context, state) => const MyFavoritesScreen()),
    GoRoute(path: '/meal_detail', builder: (context, state) {
      // If state.extra is null, provide a fallback or return an error widget
      if (state.extra == null) {
        return const Scaffold(
          body: Center(child: Text("Error: No meal data found.")),
        );
      }
      final meal = state.extra as MealModel;
      return MealDetailScreen(meal: meal);
    },),
    GoRoute(path: '/edit_profile', builder: (context, state) => const EditProfileScreen()),
    GoRoute(path: '/training_detail', builder: (context, state) {
      // This is where the error happens if state.extra is null
      if (state.extra == null) {
        return const Scaffold(
          body: Center(child: Text("Error: No exercise data provided.")),
        );
      }

      // Ensure we are actually receiving an ExerciseModel
      if (state.extra is! ExerciseModel) {
        return const Scaffold(
          body: Center(child: Text("Error: Invalid data type.")),
        );
      }
      final exercise = state.extra as ExerciseModel;
      return TrainingDetailScreen(exercise: exercise);
    },),
    GoRoute(path: '/active_workout', builder: (context, state) => const ActiveWorkoutScreen()),
  ]
);

// This widget decides where the user goes when they open the app
class RootNavigation extends StatelessWidget {
  const RootNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // If Firebase is still checking the connection
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator(color: Color(0xFFA9C128))),);
        }

        if (snapshot.hasData) {
          // User is logged in, now check if they finished profiling
          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance
                .collection('users')
                .doc(snapshot.data!.uid)
                .get(),
            builder: (context, userSnap) {
              if (userSnap.connectionState == ConnectionState.waiting) {
                return const Scaffold(body: Center(child: CircularProgressIndicator(color: Color(0xFFA9C128))));
              }

              if (userSnap.hasData && userSnap.data!.exists) {
                bool isComplete = userSnap.data!.get('setupComplete') ?? false;
                if (isComplete) {
                  return const MainScreen();
                } else {
                  return const ProfilingStepsScreen();
                }
              }
              // If document doesn't exist yet, send to profiling
              return const ProfilingStepsScreen();
            },
          );
        }

        // If no user is found (Not logged in)
        return const WelcomeScreen();
      },
    );
  }
}