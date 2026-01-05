import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfilingStepsScreen extends StatefulWidget {
  const ProfilingStepsScreen({super.key});

  @override
  State<ProfilingStepsScreen> createState() => _ProfilingStepsScreenState();
}

class _ProfilingStepsScreenState extends State<ProfilingStepsScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 1;
  final int _totalSteps = 7;
  bool _isSaving = false;

  // State Data
  String selectedActivity = "Running";
  int age = 25;
  double currentWeight = 87;
  double goalWeight = 70;
  double height = 175;
  String weightUnit = "KG";
  String heightUnit = "CM";
  String selectedLevel = "Intermediate";
  String selectedGoal = "Improve fitness";

  Future<void> _saveDataAndFinish() async {
    setState(() => _isSaving = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
          'favoriteActivity': selectedActivity,
          'age': age,
          'currentWeight': currentWeight,
          'goalWeight': goalWeight,
          'height': height,
          'weightUnit': weightUnit,
          'heightUnit': heightUnit,
          'fitnessLevel': selectedLevel,
          'fitnessGoal': selectedGoal,
          'setupComplete': true,
          'lastUpdated': FieldValue.serverTimestamp(),
        });
        if (mounted) context.push('/final_success');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _nextPage() {
    if (_currentStep < _totalSteps) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _saveDataAndFinish();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: _buildProgressBar(), // Added dynamic progress bar
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () {
            if (_currentStep > 1) {
              _pageController.previousPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (index) => setState(() => _currentStep = index + 1),
              children: [
                _buildFavoriteActivityStep(),
                _buildAgeStep(),
                _buildMeasurementStep("HOW MUCH DO YOU WEIGH?", isWeight: true, isGoal: false),
                _buildMeasurementStep("WHAT'S YOUR GOAL WEIGHT?", isWeight: true, isGoal: true),
                _buildMeasurementStep("WHAT IS YOUR HEIGHT?", isWeight: false, isGoal: false),
                _buildLevelStep(),
                _buildGoalStep(),
              ],
            ),
          ),
          _buildBottomButton(),
        ],
      ),
    );
  }

  // --- PROGRESS BAR ---
  Widget _buildProgressBar() {
    return Container(
      width: 150,
      height: 6,
      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10)),
      child: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            width: 150 * (_currentStep / _totalSteps),
            decoration: BoxDecoration(color: const Color(0xFFA9C128), borderRadius: BorderRadius.circular(10)),
          ),
        ],
      ),
    );
  }

  // --- BUTTON WIDGET ---
  Widget _buildBottomButton() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: SizedBox(
        width: double.infinity,
        height: 55,
        child: ElevatedButton(
          onPressed: _isSaving ? null : _nextPage,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFA9C128),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            elevation: 0,
          ),
          child: _isSaving
              ? const CircularProgressIndicator(color: Colors.white)
              : Text(_currentStep == _totalSteps ? "FINISH STEPS" : "NEXT STEPS",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        ),
      ),
    );
  }

  // --- STEP HEADER ---
  Widget _buildStepHeader(String title) {
    return Column(
      children: [
        const SizedBox(height: 10),
        Text(title, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Montserrat', fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 30),
      ],
    );
  }

  // --- ACTIVITY SELECTION WITH BOUNCE ---
  Widget _buildFavoriteActivityStep() {
    final activities = [
      {'name': 'Running', 'icon': Icons.directions_run},
      {'name': 'Walking', 'icon': Icons.directions_walk},
      {'name': 'Meal plan', 'icon': Icons.restaurant},
      {'name': 'Cycling', 'icon': Icons.directions_bike},
      {'name': 'Yoga', 'icon': Icons.self_improvement},
      {'name': 'Health', 'icon': Icons.favorite},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          _buildStepHeader("SELECT YOUR FAVORITE"),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 20, mainAxisSpacing: 20),
              itemCount: activities.length,
              itemBuilder: (context, index) {
                String name = activities[index]['name'] as String;
                bool isSelected = selectedActivity == name;
                return GestureDetector(
                  onTap: () => setState(() => selectedActivity = name),
                  child: AnimatedScale(
                    scale: isSelected ? 1.05 : 1.0,
                    duration: const Duration(milliseconds: 200),
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFFA9C128) : Colors.grey[100],
                            shape: BoxShape.circle,
                            boxShadow: isSelected ? [BoxShadow(color: const Color(0xFFA9C128).withOpacity(0.3), blurRadius: 10, spreadRadius: 2)] : [],
                          ),
                          child: Icon(activities[index]['icon'] as IconData, size: 40, color: isSelected ? Colors.white : Colors.black),
                        ),
                        const SizedBox(height: 8),
                        Text(name, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? const Color(0xFFA9C128) : Colors.black87)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // (Keeping _buildAgeStep and _buildMeasurementStep mostly similar, but adding subtle color transitions)
  Widget _buildAgeStep() {
    return Column(
      children: [
        _buildStepHeader("HOW OLD ARE YOU?"),
        Expanded(
          child: ListWheelScrollView.useDelegate(
            itemExtent: 80,
            physics: const FixedExtentScrollPhysics(),
            onSelectedItemChanged: (index) => setState(() => age = index + 10),
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: 80,
              builder: (context, index) {
                int displayAge = index + 10;
                bool isSelected = age == displayAge;
                return Center(
                  child: AnimatedScale(
                    scale: isSelected ? 1.1 : 0.8,
                    duration: const Duration(milliseconds: 200),
                    child: Text("$displayAge",
                        style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            color: isSelected ? Colors.black : Colors.grey[300]
                        )
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  // --- MEASUREMENT STEP ---
  Widget _buildMeasurementStep(String title, {required bool isWeight, required bool isGoal}) {
    double currentVal = isWeight ? (isGoal ? goalWeight : currentWeight) : height;
    String unit = isWeight ? weightUnit : heightUnit;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          _buildStepHeader(title),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _unitButton(isWeight ? "LBS" : "FEET", isActive: unit == (isWeight ? "LBS" : "FEET"),
                  onTap: () => setState(() => isWeight ? weightUnit = "LBS" : heightUnit = "FEET")),
              const SizedBox(width: 15),
              _unitButton(isWeight ? "KG" : "CM", isActive: unit == (isWeight ? "KG" : "CM"),
                  onTap: () => setState(() => isWeight ? weightUnit = "KG" : heightUnit = "CM")),
            ],
          ),
          const SizedBox(height: 40),
          // Animated text for value changes
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text("${currentVal.toInt()}", key: ValueKey(currentVal), style: const TextStyle(fontSize: 80, fontWeight: FontWeight.w900)),
          ),
          Text(unit.toLowerCase(), style: const TextStyle(fontSize: 20, color: Colors.grey, fontWeight: FontWeight.bold)),
          const SizedBox(height: 40),
          Slider(
            value: currentVal,
            min: isWeight ? 30 : 100,
            max: isWeight ? 200 : 250,
            activeColor: const Color(0xFFA9C128),
            inactiveColor: Colors.grey[100],
            onChanged: (val) {
              setState(() {
                if (isWeight) {
                  if (isGoal) goalWeight = val; else currentWeight = val;
                } else {
                  height = val;
                }
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _unitButton(String label, {required bool isActive, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
        decoration: BoxDecoration(color: isActive ? Colors.black : Colors.grey[100], borderRadius: BorderRadius.circular(25)),
        child: Text(label, style: TextStyle(color: isActive ? Colors.white : Colors.black, fontWeight: FontWeight.bold)),
      ),
    );
  }

  // --- SELECTION STEPS (6 & 7) ---
  Widget _buildLevelStep() {
    final levels = ["Beginner", "Intermediate", "Advanced"];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          _buildStepHeader("WHAT'S YOUR FITNESS LEVEL?"),
          ...levels.map((level) => _selectionTile(level, selectedLevel == level, () => setState(() => selectedLevel = level))).toList(),
        ],
      ),
    );
  }

  Widget _buildGoalStep() {
    final goals = [
      {"title": "Weight loss", "icon": Icons.monitor_weight_outlined},
      {"title": "Gain muscle", "icon": Icons.fitness_center},
      {"title": "Improve fitness", "icon": Icons.bolt},
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          _buildStepHeader("WHAT'S YOUR GOAL?"),
          ...goals.map((goal) => _selectionTile(goal['title'] as String, selectedGoal == goal['title'],
                  () => setState(() => selectedGoal = goal['title'] as String), icon: goal['icon'] as IconData)).toList(),
        ],
      ),
    );
  }

  Widget _selectionTile(String title, bool isSelected, VoidCallback onTap, {IconData? icon}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: isSelected ? 1.02 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
          decoration: BoxDecoration(
            color: isSelected ? Colors.black : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? Colors.black : Colors.grey.shade200),
            boxShadow: isSelected ? [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))] : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) Icon(icon, color: isSelected ? const Color(0xFFA9C128) : Colors.black, size: 24),
              if (icon != null) const SizedBox(width: 12),
              Text(title.toUpperCase(), style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
            ],
          ),
        ),
      ),
    );
  }
}