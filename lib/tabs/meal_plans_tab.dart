import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../models/meal_model.dart';

class MealPlansTab extends StatefulWidget {
  const MealPlansTab({super.key});

  @override
  State<MealPlansTab> createState() => _MealPlansTabState();
}

class _MealPlansTabState extends State<MealPlansTab> with TickerProviderStateMixin {
  final String? userId = FirebaseAuth.instance.currentUser?.uid;
  int _selectedDateIndex = 0;
  String _selectedMealTime = "Breakfast";

  late List<DateTime> _calendarDates;
  late ScrollController _calendarController;

  @override
  void initState() {
    super.initState();
    _generateCalendar();
    _calendarController = ScrollController();
  }

  void _generateCalendar() {
    DateTime now = DateTime.now();
    _calendarDates = List.generate(30, (index) => now.add(Duration(days: index)));
  }

  @override
  Widget build(BuildContext context) {
    DateTime selectedDateTime = _calendarDates[_selectedDateIndex];
    String formattedSelectedDay = DateFormat('dd').format(selectedDateTime);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text("MEAL PLAN",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 18, fontFamily: 'Montserrat')),
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMonthPicker(selectedDateTime),
          _buildHorizontalCalendar(),
          const SizedBox(height: 20),
          _buildMealTypeToggle(),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('meal_plans')
                  .where('day', isEqualTo: formattedSelectedDay)
                  .where('mealType', isEqualTo: _selectedMealTime)
                  .snapshots(),
              builder: (context, snapshot) {
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _buildMealList(snapshot, key: ValueKey("$_selectedDateIndex-$_selectedMealTime")),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // --- 1. Month Selector ---
  Widget _buildMonthPicker(DateTime date) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          const Icon(Icons.calendar_today, size: 18, color: Color(0xFFA9C128)),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(DateFormat('MMMM').format(date), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text(DateFormat('yyyy').format(date), style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  // --- 2. Horizontal Date Picker ---
  Widget _buildHorizontalCalendar() {
    return SizedBox(
      height: 90,
      child: ListView.builder(
        controller: _calendarController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        itemCount: _calendarDates.length,
        itemBuilder: (context, index) {
          DateTime date = _calendarDates[index];
          bool isSelected = _selectedDateIndex == index;

          return GestureDetector(
            onTap: () => setState(() => _selectedDateIndex = index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 65,
              margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
              decoration: BoxDecoration(
                color: isSelected ? Colors.black : const Color(0xFFF8F8F8),
                borderRadius: BorderRadius.circular(15),
                boxShadow: isSelected ? [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))] : [],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(DateFormat('E').format(date),
                      style: TextStyle(color: isSelected ? Colors.white70 : Colors.grey, fontSize: 12)),
                  const SizedBox(height: 5),
                  Text(DateFormat('dd').format(date),
                      style: TextStyle(color: isSelected ? Colors.white : Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // --- 3. Meal Type Toggle ---
  Widget _buildMealTypeToggle() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 45,
      decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: ["Breakfast", "Lunch", "Dinner"].map((type) {
          bool isSelected = _selectedMealTime == type;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedMealTime = type),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFA9C128) : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(type,
                    style: TextStyle(color: isSelected ? Colors.white : Colors.black54, fontWeight: FontWeight.bold)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // --- 4. Meal List Builder ---
  Widget _buildMealList(AsyncSnapshot<QuerySnapshot> snapshot, {required Key key}) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFFA9C128)));
    }

    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.restaurant_menu, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            const Text("No meals found for this selection.", style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    final mealDocs = snapshot.data!.docs;
    return ListView.builder(
      key: key,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      itemCount: mealDocs.length,
      itemBuilder: (context, index) {
        final meal = MealModel.fromFirestore(mealDocs[index]);
        return _buildMealCard(context, meal);
      },
    );
  }

  Widget _buildMealCard(BuildContext context, MealModel meal) {
    final String itemId = meal.name.replaceAll(' ', '_').toLowerCase();

    return GestureDetector(
      onTap: () {
        if (!meal.isLocked) {
          context.push('/meal_detail', extra: meal);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Upgrade to Premium to unlock this meal plan!")),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Hero(
                  tag: 'meal-image-${meal.name}',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: ColorFiltered(
                      colorFilter: meal.isLocked
                          ? const ColorFilter.mode(Colors.grey, BlendMode.saturation)
                          : const ColorFilter.mode(Colors.transparent, BlendMode.multiply),
                      child: Image.network(
                        meal.image,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            height: 200,
                            width: double.infinity,
                            color: Colors.grey[100],
                            child: const Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFFA9C128),
                              ),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 200,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.broken_image_outlined, color: Colors.grey[400], size: 40),
                                const SizedBox(height: 8),
                                Text(
                                  "Image unavailable",
                                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                // Locked Overlay
                if (meal.isLocked)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Center(
                        child: Icon(Icons.lock, color: Colors.white, size: 40),
                      ),
                    ),
                  ),
                // Favorite Button
                if (!meal.isLocked)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: _buildFavoriteButton(itemId, meal),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(meal.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 6),
            _buildMealInfoRow(meal),
          ],
        ),
      ),
    );
  }

  Widget _buildMealInfoRow(MealModel meal) {
    return Row(
      children: [
        const Icon(Icons.local_fire_department, size: 16, color: Colors.orange),
        Text(" ${meal.kcal}  •  ", style: const TextStyle(fontSize: 13, color: Colors.grey)),
        const Icon(Icons.timer_outlined, size: 16, color: Color(0xFFA9C128)),
        Text(" ${meal.time}  •  ", style: const TextStyle(fontSize: 13, color: Colors.grey)),
        Text(meal.mealType, style: const TextStyle(fontSize: 13, color: Color(0xFFA9C128), fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildFavoriteButton(String itemId, MealModel meal) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(userId).collection('favorites').doc(itemId).snapshots(),
      builder: (context, snapshot) {
        bool isFav = snapshot.hasData && snapshot.data!.exists;
        return GestureDetector(
          onTap: () => _toggleFavorite(itemId, {
            'name': meal.name,
            'kcal': meal.kcal,
            'time': meal.time,
            'image': meal.image,
            'type': 'meal',
          }, isFav),
          child: CircleAvatar(
            radius: 18,
            backgroundColor: Colors.white,
            child: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.red : Colors.grey, size: 20),
          ),
        );
      },
    );
  }

  Future<void> _toggleFavorite(String itemId, Map<String, dynamic> data, bool isFavorited) async {
    final ref = FirebaseFirestore.instance.collection('users').doc(userId).collection('favorites').doc(itemId);
    isFavorited ? await ref.delete() : await ref.set(data);
  }
}