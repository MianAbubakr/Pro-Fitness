import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FinalSuccessScreen extends StatefulWidget {
  const FinalSuccessScreen({super.key});

  @override
  State<FinalSuccessScreen> createState() => _FinalSuccessScreenState();
}

class _FinalSuccessScreenState extends State<FinalSuccessScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    // Continuous pulse for the image
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String userName = FirebaseAuth.instance.currentUser?.displayName ?? "Athlete";

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Title sliding down
            TweenAnimationBuilder<Offset>(
              duration: const Duration(milliseconds: 800),
              tween: Tween(begin: const Offset(0, -1), end: Offset.zero),
              curve: Curves.easeOutBack,
              builder: (context, offset, child) => FractionalTranslation(
                translation: offset,
                child: Text(
                  "LET'S GET STARTED, ${userName.toUpperCase()}!",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Montserrat',
                    letterSpacing: -0.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "Your fitness profile has been successfully created. We are ready to help you reach your goals.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black87, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 40),

            Expanded(
              child: ScaleTransition(
                scale: _pulseAnimation,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer glow/circle animation
                    TweenAnimationBuilder<double>(
                      duration: const Duration(seconds: 2),
                      tween: Tween(begin: 0.0, end: 1.0),
                      builder: (context, value, child) => Container(
                        width: 250 * value,
                        height: 250 * value,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFA9C128).withOpacity(0.1 * (1 - value)),
                        ),
                      ),
                    ),
                    Image.asset(
                      'assets/images/get_started_athletes.png',
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Text fading in from the bottom
            TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 1000),
              tween: Tween(begin: 0.0, end: 1.0),
              builder: (context, opacity, child) => Opacity(
                opacity: opacity,
                child: Padding(
                  padding: EdgeInsets.only(top: 20 * (1 - opacity)),
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 18,
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.w600,
                      ),
                      children: [
                        TextSpan(text: "Sculpt your "),
                        TextSpan(
                          text: "ideal body",
                          style: TextStyle(color: Color(0xFFA9C128)),
                        ),
                        TextSpan(
                          text: ", free your\ntrue self, transform your life.",
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 80),

            // Button popping in with Elastic effect
            TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 1200),
              tween: Tween(begin: 0.0, end: 1.0),
              curve: Curves.elasticOut,
              builder: (context, scale, child) => Transform.scale(
                scale: scale,
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () => context.go('/main_screen'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFA9C128),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 0,
                    ),
                    child: const Text(
                      "GET STARTED!",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}