import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/exercise_model.dart';
import '../models/meal_model.dart';
import '../screens/dynamicBannerSlider/dynamic_banner_slider.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    // Start the entrance animation
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // HELPER: Adds staggered slide-up effect
  Widget _animatedItem({required int index, required Widget child}) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        final start = index * 0.1;
        final curve = CurvedAnimation(
          parent: _animationController,
          curve: Interval(
            start,
            (start + 0.6).clamp(0.0, 1.0),
            curve: Curves.easeOutQuart,
          ),
        );
        return Opacity(
          opacity: curve.value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - curve.value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user?.uid)
          .snapshots(),
      builder: (context, snapshot) {
        String? profilePicBase64;
        String userName = "User";

        if (snapshot.hasData && snapshot.data!.exists) {
          var userData = snapshot.data!.data() as Map<String, dynamic>;
          profilePicBase64 = userData['profilePicture'];
          userName = userData['fullName'] ?? "User";
        }

        return Column(
          children: [
            _buildCustomHeader(context, profilePicBase64, userName),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    _animatedItem(index: 0, child: const DynamicBannerSlider()),
                    const SizedBox(height: 25),

                    _buildSectionHeader(
                      "POPULAR EXERCISE",
                      showSeeAll: true,
                      onSeeAllTap: () => context.push('/training'),
                    ),
                    _buildDynamicExerciseList(),

                    const SizedBox(height: 25),
                    _buildSectionHeader("MEAL PLANS", showSeeAll: false),
                    _buildDynamicMealList(),
                    const SizedBox(height: 25),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDynamicExerciseList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('exercises')
          .limit(4)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;

        return Column(
          children: List.generate(docs.length, (index) {
            final exercise = ExerciseModel.fromFirestore(docs[index]);
            return _animatedItem(
              index: index + 1, // Staggered delay
              child: GestureDetector(
                onTap: () => context.push('/training_detail', extra: exercise),
                child: _exerciseCard(context, exercise),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildDynamicMealList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('meal_plans')
          .limit(4)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();
        final docs = snapshot.data!.docs;

        return Column(
          children: List.generate(docs.length, (index) {
            final meal = MealModel.fromFirestore(docs[index]);
            return _animatedItem(
              index: index + 3, // Start delay after exercises
              child: GestureDetector(
                onTap: () => context.push('/meal_detail', extra: meal),
                child: _mealPlanItem(context, meal),
              ),
            );
          }),
        );
      },
    );
  }

  // --- UI Components (Headers & Cards) ---

  Widget _buildCustomHeader(
    BuildContext context,
    String? base64Img,
    String name,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 30),
      decoration: const BoxDecoration(
        color: Color(0xFFA9C128),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(35),
          bottomRight: Radius.circular(35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () => Scaffold.of(context).openDrawer(),
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.white24,
                  backgroundImage: (base64Img != null && base64Img.isNotEmpty)
                      ? MemoryImage(base64Decode(base64Img))
                      : null,
                  child: (base64Img == null || base64Img.isEmpty)
                      ? const Icon(Icons.person, color: Colors.white)
                      : null,
                ),
              ),
              InkWell(
                onTap: () => context.push('/notifications'),
                child: const Icon(
                  Icons.notifications_none_outlined,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            "Hello, ${_getGreeting()}",
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
          Text(
            "$name !",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              fontFamily: 'Montserrat',
            ),
          ),
          const SizedBox(height: 20),
          _buildSearchField(),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const TextField(
        decoration: InputDecoration(
          icon: Icon(Icons.search, color: Colors.black54),
          hintText: "Search",
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    String title, {
    bool showSeeAll = false,
    VoidCallback? onSeeAllTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 14,
              fontFamily: 'Montserrat',
            ),
          ),
          if (showSeeAll)
            GestureDetector(
              onTap: onSeeAllTap,
              child: const Text(
                "See all",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _exerciseCard(BuildContext context, ExerciseModel exercise) {
    final String? userId = FirebaseAuth.instance.currentUser?.uid;
    final String itemId = exercise.title.replaceAll(' ', '_').toLowerCase();

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 15, 20, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(15),
                ),
                child: Image.network(
                  exercise.img,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      height: 160,
                      color: Colors.grey[200],
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 160,
                      width: double.infinity,
                      color: const Color(0xFFF5F5F5), // Light grey background
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(
                            Icons.image_not_supported_outlined,
                            color: Colors.grey,
                            size: 30,
                          ),
                          SizedBox(height: 4),
                          Text(
                            "Image unavailable",
                            style: TextStyle(fontSize: 10, color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: _favoriteIcon(userId, itemId, exercise, 'exercise'),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  "${exercise.level} | ⏱ ${exercise.time}",
                  style: const TextStyle(
                    color: Color(0xFFA9C128),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _mealPlanItem(BuildContext context, MealModel meal) {
    final String? userId = FirebaseAuth.instance.currentUser?.uid;
    final String itemId = meal.name.replaceAll(' ', '_').toLowerCase();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.network(
                  meal.image,
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      height: 140,
                      color: Colors.grey[100],
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 140,
                      width: double.infinity,
                      color: const Color(0xFFF5F5F5), // Light grey background
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(
                            Icons.image_not_supported_outlined,
                            color: Colors.grey,
                            size: 30,
                          ),
                          SizedBox(height: 4),
                          Text(
                            "Image unavailable",
                            style: TextStyle(fontSize: 10, color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: _favoriteIcon(userId, itemId, meal, 'meal'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            meal.name,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          Text(
            meal.kcal,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _favoriteIcon(
    String? userId,
    String itemId,
    dynamic item,
    String type,
  ) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('favorites')
          .doc(itemId)
          .snapshots(),
      builder: (context, snapshot) {
        bool isFav = snapshot.hasData && snapshot.data!.exists;
        return GestureDetector(
          onTap: () => _toggleFavorite(userId, itemId, {
            'title': type == 'exercise' ? item.title : item.name,
            'kcal': item.kcal,
            'time': item.time,
            'img': type == 'exercise' ? item.img : item.image,
            'type': type,
          }, isFav),
          child: CircleAvatar(
            radius: 15,
            backgroundColor: Colors.white,
            child: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? Colors.red : Colors.grey,
              size: 18,
            ),
          ),
        );
      },
    );
  }

  void _toggleFavorite(
    String? userId,
    String itemId,
    Map<String, dynamic> data,
    bool isFavorited,
  ) async {
    if (userId == null) return;
    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(itemId);
    isFavorited ? await ref.delete() : await ref.set(data);
  }

  String _getGreeting() {
    final hour = DateTime.now().toUtc().add(const Duration(hours: 5)).hour;
    if (hour >= 5 && hour < 12) return "Good morning";
    if (hour >= 12 && hour < 17) return "Good afternoon";
    if (hour >= 17 && hour < 21) return "Good evening";
    return "Good night";
  }
}
