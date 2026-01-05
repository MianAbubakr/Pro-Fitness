import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/exercise_model.dart';

class TrainingDetailScreen extends StatefulWidget {
  final ExerciseModel exercise;
  const TrainingDetailScreen({super.key, required this.exercise});

  @override
  State<TrainingDetailScreen> createState() => _TrainingDetailScreenState();
}

class _TrainingDetailScreenState extends State<TrainingDetailScreen> {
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
    final String itemId = widget.exercise.title.replaceAll(' ', '_').toLowerCase();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- 1. Top Image Header with Hero ---
                Stack(
                  children: [
                    Hero(
                      tag: widget.exercise.img,
                      child: Container(
                        height: 380,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: NetworkImage(widget.exercise.img),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 50,
                      left: 20,
                      child: CircleAvatar(
                        backgroundColor: Colors.black26,
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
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
                            .collection('users').doc(userId)
                            .collection('favorites').doc(itemId).snapshots(),
                        builder: (context, snapshot) {
                          bool isFav = snapshot.hasData && snapshot.data!.exists;
                          return GestureDetector(
                            onTap: () => _toggleFavorite(userId, itemId, {
                              'title': widget.exercise.title,
                              'kcal': widget.exercise.kcal,
                              'time': widget.exercise.time,
                              'img': widget.exercise.img,
                              'level': widget.exercise.level,
                              'category': widget.exercise.category,
                              'type': 'exercise',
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
                    // Floating White Info Bar
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: _animatedItem(
                        Container(
                          height: 70,
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildTopStat(Icons.local_fire_department, widget.exercise.kcal, Colors.cyan),
                              const VerticalDivider(indent: 20, endIndent: 20),
                              _buildTopStat(Icons.access_time, widget.exercise.time, const Color(0xFFA9C128)),
                            ],
                          ),
                        ),
                        0,
                      ),
                    ),
                  ],
                ),

                // --- 2. Training Info Section ---
                Padding(
                  padding: const EdgeInsets.all(25.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Metadata Tags
                      _animatedItem(
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildDetailTag("Level", widget.exercise.level),
                            _buildDetailTag("Category", widget.exercise.category),
                            _buildDetailTag("Weight", "Lose"),
                          ],
                        ),
                        1,
                      ),
                      const SizedBox(height: 30),
                      _animatedItem(
                        Text(
                          widget.exercise.title.toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22, letterSpacing: 1.0),
                        ),
                        2,
                      ),
                      const SizedBox(height: 15),
                      _animatedItem(
                        const Text(
                          "Focus on form and breathing. This program is designed to build lean muscle and improve cardiovascular health through high-intensity movements.",
                          style: TextStyle(color: Colors.black54, height: 1.6, fontSize: 14),
                        ),
                        3,
                      ),
                      const SizedBox(height: 30),

                      // Schedule Button Row
                      _animatedItem(
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("3 Weeks - 20 Exercise", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                            ElevatedButton(
                              onPressed: () => _showScheduleBottomSheet(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Text("SCHEDULE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            )
                          ],
                        ),
                        4,
                      ),
                      const SizedBox(height: 35),

                      _animatedItem(
                        const Text("EXERCISE PROGRAM", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFFA9C128))),
                        5,
                      ),
                      const SizedBox(height: 20),

                      // Animated Exercise Items
                      _animatedItem(_buildExerciseItem("Jumping Rope", "110 kcal", "10 min", "https://images.unsplash.com/photo-1544033527-b192daee1f5b?w=200"), 6),
                      _animatedItem(_buildExerciseItem("Dynamic Stretching", "135 kcal", "8 min", "https://images.unsplash.com/photo-1517836357463-d25dfeac3438?w=200"), 7),
                      _animatedItem(_buildExerciseItem("Weighted Squats", "135 kcal", "5 min", "https://images.unsplash.com/photo-1517836357463-d25dfeac3438?w=200"), 8),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // --- 3. Fixed Bottom Button ---
          Positioned(
            bottom: 25,
            left: 20,
            right: 20,
            child: _animatedItem(
              SizedBox(
                height: 60,
                child: ElevatedButton(
                  onPressed: () => context.push('/active_workout'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFA9C128),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 8,
                    shadowColor: const Color(0xFFA9C128).withOpacity(0.5),
                  ),
                  child: const Text("START WORKOUT", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
                ),
              ),
              9,
            ),
          ),
        ],
      ),
    );
  }

  // --- UI Helpers (Icons, Tags, Items) ---

  Widget _buildTopStat(IconData icon, String label, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
      ],
    );
  }

  Widget _buildDetailTag(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F8F8),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
        ),
      ],
    );
  }

  Widget _buildExerciseItem(String title, String kcal, String time, String img) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.network(img, width: 75, height: 75, fit: BoxFit.cover),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.bolt, size: 14, color: Colors.cyan),
                    Text(" $kcal  |  ", style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
                    const Icon(Icons.access_time, size: 14, color: Color(0xFFA9C128)),
                    Text(" $time", style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.play_circle_fill, color: Colors.black, size: 30),
        ],
      ),
    );
  }

  void _showScheduleBottomSheet(BuildContext context) {
    // Standard implementation remains similar but with UI polish
    // ... (Your existing _showScheduleBottomSheet logic here)
  }

  void _toggleFavorite(String? userId, String itemId, Map<String, dynamic> data, bool isFav) async {
    if (userId == null) return;
    final ref = FirebaseFirestore.instance.collection('users').doc(userId).collection('favorites').doc(itemId);
    isFav ? await ref.delete() : await ref.set(data);
  }
}