import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/exercise_model.dart';

class ExerciseTab extends StatefulWidget {
  const ExerciseTab({super.key});

  @override
  State<ExerciseTab> createState() => _ExerciseTabState();
}

class _ExerciseTabState extends State<ExerciseTab> with SingleTickerProviderStateMixin {
  String _selectedCategory = "Cardio";
  final List<String> _categories = [
    "Cardio", "Legs", "Back", "Chest", "Arms", "Shoulders", "Abs", "Glutes",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "FULL EXERCISE",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: 18,
            letterSpacing: 1.2,
            fontFamily: 'Montserrat',
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          _buildCategorySelector(),
          const SizedBox(height: 10),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: _buildExerciseList(key: ValueKey(_selectedCategory)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySelector() {
    return SizedBox(
      height: 45,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          bool isSelected = _selectedCategory == _categories[index];
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = _categories[index]),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 5),
              padding: const EdgeInsets.symmetric(horizontal: 25),
              decoration: BoxDecoration(
                color: isSelected ? Colors.black : const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(12),
                boxShadow: isSelected ? [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))] : [],
              ),
              alignment: Alignment.center,
              child: Text(
                _categories[index],
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black54,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildExerciseList({required Key key}) {
    final String? userId = FirebaseAuth.instance.currentUser?.uid;

    return StreamBuilder<QuerySnapshot>(
      key: key,
      stream: FirebaseFirestore.instance
          .collection('exercises')
          .where('category', isEqualTo: _selectedCategory)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Center(child: Text("Error loading data"));
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.black));
        }

        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return const Center(child: Text("No exercises found for this category."));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final exercise = ExerciseModel.fromFirestore(docs[index]);
            return _buildExerciseCard(context, exercise, userId, index);
          },
        );
      },
    );
  }

  Widget _buildExerciseCard(BuildContext context, ExerciseModel exercise, String? userId, int index) {
    final String itemId = exercise.title.replaceAll(' ', '_').toLowerCase();

    // Entrance Animation
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 400 + (index * 100)),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onTap: () => context.push('/training_detail', extra: exercise),
        child: Container(
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Row(
            children: [
              _buildImageStack(exercise, userId, itemId),
              const SizedBox(width: 15),
              Expanded(child: _buildExerciseDetails(exercise)),
              const Icon(Icons.chevron_right, color: Colors.grey),
              const SizedBox(width: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageStack(ExerciseModel exercise, String? userId, String itemId) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.horizontal(left: Radius.circular(15)),
          child: Image.network(
            exercise.img,
            width: 110,
            height: 110,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              width: 110, height: 110, color: Colors.grey[200],
              child: const Icon(Icons.image_not_supported, color: Colors.grey),
            ),
          ),
        ),
        Positioned(
          top: 8,
          left: 8,
          child: _buildFavoriteBtn(userId, itemId, exercise),
        ),
      ],
    );
  }

  Widget _buildExerciseDetails(ExerciseModel exercise) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          exercise.title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(Icons.local_fire_department, size: 14, color: Colors.orange),
            Text(" ${exercise.kcal} • ", style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const Icon(Icons.timer_outlined, size: 14, color: Color(0xFFA9C128)),
            Text(" ${exercise.time}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        const SizedBox(height: 8),
        _buildLevelBadge(exercise.level),
      ],
    );
  }

  Widget _buildLevelBadge(String level) {
    Color color;
    switch (level.toLowerCase()) {
      case 'beginner': color = Colors.green; break;
      case 'intermediate': color = Colors.blue; break;
      case 'advanced': color = Colors.red; break;
      default: color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        level,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildFavoriteBtn(String? userId, String itemId, ExerciseModel exercise) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(userId).collection('favorites').doc(itemId).snapshots(),
      builder: (context, snapshot) {
        bool isFav = snapshot.hasData && snapshot.data!.exists;
        return GestureDetector(
          onTap: () => _toggleFavorite(itemId, {
            'title': exercise.title, 'kcal': exercise.kcal, 'time': exercise.time,
            'img': exercise.img, 'level': exercise.level, 'type': 'exercise',
          }, isFav),
          child: CircleAvatar(
            radius: 14,
            backgroundColor: Colors.white.withOpacity(0.9),
            child: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.red : Colors.grey, size: 16),
          ),
        );
      },
    );
  }

  void _toggleFavorite(String itemId, Map<String, dynamic> data, bool isFavorited) async {
    final String? userId = FirebaseAuth.instance.currentUser?.uid;
    final ref = FirebaseFirestore.instance.collection('users').doc(userId).collection('favorites').doc(itemId);
    isFavorited ? await ref.delete() : await ref.set(data);
  }
}