import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/exercise_model.dart';

class TrainingScreen extends StatefulWidget {
  const TrainingScreen({super.key});

  @override
  State<TrainingScreen> createState() => _TrainingScreenState();
}

class _TrainingScreenState extends State<TrainingScreen> {
  // State for the horizontal category selector
  String _selectedCategory = "Beginner";
  final List<String> _categories = ["Beginner", "Intermediate", "Advanced"];

  final String? userId = FirebaseAuth.instance.currentUser?.uid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "TRAINING",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: 18,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          // --- 1. Horizontal Category Selector ---
          _buildCategorySelector(),
          const SizedBox(height: 10),
          // --- 2. Exercise List ---
          Expanded(
            child: _buildExerciseList(),
          ),
        ],
      ),
    );
  }

  // --- 1. Category Selector (Remains the same) ---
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
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 5),
              padding: const EdgeInsets.symmetric(horizontal: 25),
              decoration: BoxDecoration(
                color: isSelected ? Colors.black : const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(10),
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

  // --- 2. Exercise List with Favorite Functionality ---
  Widget _buildExerciseList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('exercises')
          .where('level', isEqualTo: _selectedCategory)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Center(child: Text("Error loading data"));
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.black));
        }

        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return Center(child: Text("No $_selectedCategory exercises found."));
        }

        return ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: docs.length,
          separatorBuilder: (context, index) => const SizedBox(height: 25),
          itemBuilder: (context, index) {
            final exercise = ExerciseModel.fromFirestore(docs[index]);
            // Create a unique ID for favorites
            final String itemId = exercise.title.replaceAll(' ', '_').toLowerCase();

            return GestureDetector(
              onTap: () => context.push('/training_detail', extra: exercise),
              child: Container(
                color: Colors.transparent,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- Image Stack with Heart Icon ---
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            exercise.img,
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                width: 100,
                                height: 100,
                                color: Colors.grey[100],
                                child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 100,
                                height: 100,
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
                                      "No Image",
                                      style: TextStyle(fontSize: 10, color: Colors.grey),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        Positioned(
                          top: 5,
                          right: 5,
                          child: StreamBuilder<DocumentSnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection('users').doc(userId)
                                .collection('favorites').doc(itemId).snapshots(),
                            builder: (context, favSnapshot) {
                              bool isFav = favSnapshot.hasData && favSnapshot.data!.exists;
                              return GestureDetector(
                                onTap: () => _toggleFavorite(itemId, {
                                  'title': exercise.title,
                                  'kcal': exercise.kcal,
                                  'time': exercise.time,
                                  'img': exercise.img,
                                  'level': exercise.level,
                                  'type': 'exercise', // Important for Favorites Screen
                                }, isFav),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    isFav ? Icons.favorite : Icons.favorite_border,
                                    color: isFav ? Colors.red : Colors.grey,
                                    size: 14,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            exercise.title,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.local_fire_department, size: 14, color: Colors.cyan),
                              Text(" ${exercise.kcal}  |  ", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                              const Icon(Icons.timer_outlined, size: 14, color: Color(0xFFA9C128)),
                              Text(" ${exercise.time}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            exercise.level,
                            style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // --- Toggle Favorite Method ---
  void _toggleFavorite(String itemId, Map<String, dynamic> data, bool isFavorited) async {
    if (userId == null) return;

    final ref = FirebaseFirestore.instance
        .collection('users').doc(userId)
        .collection('favorites').doc(itemId);

    if (isFavorited) {
      await ref.delete();
    } else {
      await ref.set(data);
    }
  }
}