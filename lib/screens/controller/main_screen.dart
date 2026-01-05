import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../tabs/exercise_tab.dart';
import '../../tabs/home_tab.dart';
import '../../tabs/meal_plans_tab.dart';
import '../../tabs/profile_tab.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _tabs = [
    const HomeTab(),
    const MealPlansTab(),
    const ExerciseTab(),
    const ProfileTab(),
  ];

  Future<void> _handleSignOut() async {
    try {
      bool? confirm = await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text("Sign Out"),
          content: const Text("Are you sure you want to log out?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("CANCEL", style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("LOGOUT", style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );

      if (confirm == true) {
        await FirebaseAuth.instance.signOut();
        if (mounted) context.go('/login');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
      builder: (context, snapshot) {
        String? profilePicBase64;
        String displayName = user?.email?.split('@')[0].toUpperCase() ?? "USER";

        if (snapshot.hasData && snapshot.data!.exists) {
          var userData = snapshot.data!.data() as Map<String, dynamic>;
          profilePicBase64 = userData['profilePicture'];
          displayName = (userData['fullName'] ?? displayName).toUpperCase();
        }

        return Scaffold(
          drawer: _buildAnimatedDrawer(context, profilePicBase64, displayName),
          // 1. Animated tab switching
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.05, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: IndexedStack(
              key: ValueKey<int>(_currentIndex),
              index: _currentIndex,
              children: _tabs,
            ),
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            type: BottomNavigationBarType.fixed,
            selectedItemColor: const Color(0xFFA9C128),
            unselectedItemColor: Colors.grey,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: "Home"),
              BottomNavigationBarItem(icon: Icon(Icons.restaurant_menu), label: "Meals"),
              BottomNavigationBarItem(icon: Icon(Icons.fitness_center), label: "Exercise"),
              BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: "Profile"),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnimatedDrawer(BuildContext context, String? profilePic, String name) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          const SizedBox(height: 60),
          // Profile Section
          CircleAvatar(
            radius: 60,
            backgroundColor: Colors.grey[200],
            backgroundImage: (profilePic != null && profilePic.isNotEmpty)
                ? MemoryImage(base64Decode(profilePic)) : null,
            child: (profilePic == null || profilePic.isEmpty)
                ? const Icon(Icons.person, size: 60, color: Colors.grey) : null,
          ),
          const SizedBox(height: 15),
          Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const Text("Basic member", style: TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 30),

          // Staggered Menu Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: [
                _drawerItem(Icons.dashboard_outlined, "Dashboard", 0, () => Navigator.pop(context)),
                _drawerItem(Icons.show_chart_outlined, "My Progress", 1, () => context.push('/progress')),
                _drawerItem(Icons.fitness_center, "Training", 2, () => context.push('/training')),
                _drawerItem(Icons.notifications_none_outlined, "Notification", 3, () => context.push('/notifications')),
                _drawerItem(Icons.favorite_border, "My Favorites", 4, () => context.push('/favorites')),
                _drawerItem(Icons.headset_mic_outlined, "Contact Support", 5, () {}),
              ],
            ),
          ),

          const Divider(),
          _drawerItem(Icons.logout, "Sign Out", 6, _handleSignOut, isLogout: true),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, int index, VoidCallback onTap, {bool isLogout = false}) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 300 + (index * 100)),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(20 * (1 - value), 0),
            child: child,
          ),
        );
      },
      child: ListTile(
        leading: Icon(icon, color: isLogout ? Colors.redAccent : Colors.black87),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: isLogout ? Colors.redAccent : Colors.black,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}