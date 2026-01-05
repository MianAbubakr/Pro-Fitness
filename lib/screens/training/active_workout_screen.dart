import 'package:flutter/material.dart';

class ActiveWorkoutScreen extends StatefulWidget {
  const ActiveWorkoutScreen({super.key});

  @override
  State<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends State<ActiveWorkoutScreen> {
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
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _animatedItem(
              const Text(
                "Exercise 3/12",
                style: TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.bold),
              ),
              0,
            ),
            const SizedBox(height: 5),
            _animatedItem(
              const Text(
                "STRETCHING WORKOUT LENGTH",
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, letterSpacing: 0.5),
              ),
              1,
            ),
            const SizedBox(height: 50),

            // --- 1. Circular Timer with Scale & Fill Animation ---
            Center(
              child: TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 800),
                tween: Tween(begin: 0.0, end: 1.0),
                curve: Curves.easeOutBack,
                builder: (context, scale, child) {
                  return Transform.scale(
                    scale: scale,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          height: 220,
                          width: 220,
                          child: TweenAnimationBuilder<double>(
                            duration: const Duration(seconds: 2),
                            tween: Tween(begin: 0.0, end: 0.7),
                            builder: (context, progress, child) {
                              return CircularProgressIndicator(
                                value: progress,
                                strokeWidth: 15,
                                strokeCap: StrokeCap.round,
                                backgroundColor: Colors.grey[100],
                                valueColor: const AlwaysStoppedAnimation<Color>(Colors.black),
                              );
                            },
                          ),
                        ),
                        const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "00:20",
                              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 40),
                            ),
                            Text(
                              "SECONDS LEFT",
                              style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 30),
            _animatedItem(
              const Center(
                child: Text(
                  "10:59",
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: Color(0xFFA9C128)),
                ),
              ),
              2,
            ),
            const SizedBox(height: 40),

            // --- 2. Control Buttons ---
            _animatedItem(
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.pause, color: Colors.black),
                      label: const Text("STOP", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        side: const BorderSide(color: Color(0xFFEEEEEE), width: 2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.skip_next, color: Colors.white),
                      label: const Text("NEXT TRAINING", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFA9C128),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        elevation: 5,
                        shadowColor: const Color(0xFFA9C128).withOpacity(0.4),
                      ),
                    ),
                  ),
                ],
              ),
              3,
            ),
            const SizedBox(height: 40),

            // --- 3. Up Next Section ---
            _animatedItem(
              const Text(
                "UP NEXT",
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.black54),
              ),
              4,
            ),
            const SizedBox(height: 15),
            _animatedItem(_buildUpNextCard(), 5),
          ],
        ),
      ),
    );
  }

  Widget _buildUpNextCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=200',
              width: 70, height: 70, fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 15),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Sitting Dumbbells",
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.bolt, size: 14, color: Colors.cyan),
                    Text(" 135 kcal  |  ", style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
                    Icon(Icons.access_time, size: 14, color: Color(0xFFA9C128)),
                    Text(" 5 min", style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
          // Small circular progress for "Up Next"
          SizedBox(
            height: 45,
            width: 45,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: 0.3,
                  strokeWidth: 4,
                  strokeCap: StrokeCap.round,
                  backgroundColor: Colors.white,
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFA9C128)),
                ),
                const Icon(Icons.play_arrow, size: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}