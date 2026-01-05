import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/meal_model.dart';

class MealDetailScreen extends StatelessWidget {
  final MealModel meal;

  const MealDetailScreen({super.key, required this.meal});

  // CONSISTENT ANIMATION HELPER
  Widget _animatedItem(Widget child, int delayIndex) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 400 + (delayIndex * 150)),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final String? userId = FirebaseAuth.instance.currentUser?.uid;
    final String itemId = meal.name.replaceAll(' ', '_').toLowerCase();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // --- 1. Top Image Header with Hero ---
            Stack(
              children: [
                Hero(
                  tag: meal.image,
                  // Ensure this matches the tag in your grid/list
                  child: Container(
                    height: 380,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: NetworkImage(meal.image),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                // Back Button
                Positioned(
                  top: 50,
                  left: 20,
                  child: CircleAvatar(
                    backgroundColor: Colors.black26,
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                        size: 18,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                // Favorite Button
                Positioned(
                  top: 50,
                  right: 20,
                  child: StreamBuilder<DocumentSnapshot>(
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
                          'name': meal.name,
                          'kcal': meal.kcal,
                          'time': meal.time,
                          'image': meal.image,
                          'fat': meal.fat,
                          'protein': meal.protein,
                          'carbs': meal.carbs,
                          'type': 'meal',
                        }, isFav),
                        child: CircleAvatar(
                          backgroundColor: Colors.white,
                          child: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: isFav ? Colors.red : Colors.grey,
                            size: 20,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // --- 2. Floating Info Bar ---
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: _animatedItem(
                    Container(
                      height: 70,
                      margin: const EdgeInsets.symmetric(horizontal: 30),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(25),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 15,
                            offset: const Offset(0, -5),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildHeaderStat(
                            Icons.local_fire_department,
                            meal.kcal,
                            Colors.cyan,
                          ),
                          const VerticalDivider(indent: 20, endIndent: 20),
                          _buildHeaderStat(
                            Icons.access_time,
                            meal.time,
                            const Color(0xFFA9C128),
                          ),
                        ],
                      ),
                    ),
                    0,
                  ),
                ),
              ],
            ),

            // --- 3. Nutritional Breakdown ---
            Padding(
              padding: const EdgeInsets.all(25.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _animatedItem(
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildMacroStat("Fat", meal.fat),
                        _buildMacroStat("Protein", meal.protein),
                        _buildMacroStat("Carbs", meal.carbs),
                      ],
                    ),
                    1,
                  ),
                  const SizedBox(height: 35),
                  _animatedItem(
                    Text(
                      meal.name.toUpperCase(),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 22,
                        letterSpacing: 1.2,
                      ),
                    ),
                    2,
                  ),
                  const SizedBox(height: 15),
                  _animatedItem(
                    Text(
                      meal.description,
                      style: const TextStyle(
                        color: Colors.black54,
                        height: 1.6,
                        fontSize: 15,
                      ),
                    ),
                    3,
                  ),
                  const SizedBox(height: 35),
                  _animatedItem(
                    const Text(
                      "MEAL PLAN SUGGESTIONS",
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        color: Color(0xFFA9C128),
                      ),
                    ),
                    4,
                  ),
                  const SizedBox(height: 20),

                  // --- 4. DYNAMIC SUGGESTIONS ---
                  FutureBuilder<QuerySnapshot>(
                    future: FirebaseFirestore.instance
                        .collection('meal_plans')
                        .limit(4)
                        .get(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(color: Colors.black),
                        );
                      }

                      List<MealModel> suggestions = snapshot.data!.docs
                          .map((doc) => MealModel.fromFirestore(doc))
                          .where((m) => m.name != meal.name)
                          .take(3)
                          .toList();

                      return Column(
                        children: List.generate(suggestions.length, (index) {
                          // Start delay after the description animation (index 5+)
                          return _animatedItem(
                            _buildSubMealItem(context, suggestions[index]),
                            5 + index,
                          );
                        }),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // UI Helper methods remain mostly same but with refined styling
  Widget _buildHeaderStat(IconData icon, String label, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildMacroStat(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
        ),
      ],
    );
  }

  Widget _buildSubMealItem(BuildContext context, MealModel suggestedMeal) {
    return GestureDetector(
      onTap: () => context.push('/meal_detail', extra: suggestedMeal),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F8F8),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.network(
                suggestedMeal.image,
                width: 70,
                height: 70,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 70,
                  height: 70,
                  color: Colors.grey[200],
                  child: const Icon(
                    Icons.image_not_supported,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    suggestedMeal.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _SmallMacro(label: "Fat", value: suggestedMeal.fat),
                      _SmallMacro(
                        label: "Protein",
                        value: suggestedMeal.protein,
                      ),
                      _SmallMacro(label: "Carbs", value: suggestedMeal.carbs),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  void _toggleFavorite(
    String? userId,
    String itemId,
    Map<String, dynamic> data,
    bool isFav,
  ) async {
    if (userId == null) return;
    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(itemId);
    isFav ? await ref.delete() : await ref.set(data);
  }
}

class _SmallMacro extends StatelessWidget {
  final String label, value;

  const _SmallMacro({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10)),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11),
        ),
      ],
    );
  }
}
