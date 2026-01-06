import 'package:flutter/material.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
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
          "MY PROGRESS",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _animatedItem(const Text("Activity", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), 0),
            const SizedBox(height: 15),
            _animatedItem(_buildActivityToggle(), 1),
            const SizedBox(height: 30),
            _animatedItem(_buildActivityChart(), 2),
            const SizedBox(height: 40),
            _animatedItem(const Text("Measurement", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), 3),
            const SizedBox(height: 15),
            _buildMeasurementGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityToggle() {
    return Row(
      children: [
        _toggleButton("Today", true),
        const SizedBox(width: 10),
        _toggleButton("Week", false),
        const SizedBox(width: 10),
        _toggleButton("Month", false),
      ],
    );
  }

  Widget _toggleButton(String text, bool isActive) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? Colors.black : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.black54,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildActivityChart() {
    final days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
    final heights = [80.0, 110.0, 150.0, 110.0, 170.0, 110.0, 130.0];

    return SizedBox(
      height: 250,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(days.length, (index) {
          bool isHigh = index == 4; // Highlighting Friday as per your original
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TweenAnimationBuilder<double>(
                duration: Duration(milliseconds: 1000 + (index * 100)),
                tween: Tween(begin: 0.0, end: heights[index]),
                curve: Curves.elasticOut, // Gives a slight bounce to the bars
                builder: (context, value, child) {
                  return Container(
                    width: 35,
                    height: value < 0 ? 0 : value,
                    decoration: BoxDecoration(
                      color: isHigh ? const Color(0xFFA9C128) : const Color(0xFFE0E0E0),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              Text(days[index], style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildMeasurementGrid() {
    // These start appearing after the chart (delay index 4+)
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 15,
      mainAxisSpacing: 15,
      childAspectRatio: 0.85,
      children: [
        _animatedItem(_measurementCard("Walk", "2265", "Steps", Icons.directions_walk, 0.7), 4),
        _animatedItem(_measurementCard("Sleep", "8:50", "Hours", Icons.nightlight_round, 0.5), 5),
        _animatedItem(_measurementCard("Workout", "222", "Exercise", Icons.fitness_center, 0.4), 6),
        _animatedItem(_measurementCard("Calories", "399", "Kcal", Icons.local_fire_department, 0.6), 7),
      ],
    );
  }

  Widget _measurementCard(String title, String value, String unit, IconData icon, double progress) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: 18, color: Colors.black54),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Center(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  double circleSize = constraints.maxHeight * 0.8;
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 1500),
                        tween: Tween(begin: 0.0, end: progress),
                        curve: Curves.easeInOutQuart,
                        builder: (context, value, child) {
                          return SizedBox(
                            height: circleSize,
                            width: circleSize,
                            child: CircularProgressIndicator(
                              value: value,
                              strokeWidth: 6,
                              backgroundColor: Colors.black12,
                              valueColor: const AlwaysStoppedAnimation<Color>(Colors.black),
                            ),
                          );
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FittedBox(
                              child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            ),
                            FittedBox(
                              child: Text(unit, style: const TextStyle(fontSize: 9, color: Colors.grey)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 5),
        ],
      ),
    );
  }
}