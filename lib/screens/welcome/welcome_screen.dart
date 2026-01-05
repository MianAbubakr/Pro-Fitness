import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  // Animations
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _buttonScaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500), // Slightly longer for elegance
    );

    // 1. Athlete Image Scale
    _scaleAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack),
      ),
    );

    // 2. Global Fade for content
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 0.7, curve: Curves.easeIn),
      ),
    );

    // 3. Smooth Slide Up for text and cards
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0.4, 0.9, curve: Curves.fastLinearToSlowEaseIn),
      ),
    );

    // 4. Button Pop animation
    _buttonScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.7, 1.0, curve: Curves.elasticOut),
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE2F1AF), Colors.white],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Athlete Image
                  Positioned(
                    bottom: 0,
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: Image.asset(
                        'assets/images/athlete.png',
                        height: MediaQuery.of(context).size.height * 0.5,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),

                  // Staggered Cards using different intervals
                  _staggeredCard(
                    left: 30, top: 300,
                    delayStart: 0.5,
                    child: _buildStatCard(
                      icon: Icons.location_on,
                      title: "find a gym\nnear you",
                      subtitle: "search the best\ngym in your area",
                      iconColor: Colors.red,
                    ),
                  ),
                  _staggeredCard(
                    right: 60, top: 280,
                    delayStart: 0.6, // Starts slightly later
                    child: _buildStatCard(
                      icon: Icons.favorite,
                      title: "89 BPM",
                      subtitle: "3 mins ago",
                      iconColor: Colors.redAccent,
                    ),
                  ),
                  _staggeredCard(
                    left: 50, bottom: 5,
                    delayStart: 0.7, // Starts last
                    child: _buildStatCard(
                      icon: Icons.groups,
                      title: "1.5k",
                      subtitle: "members",
                      iconColor: Colors.purple,
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Section
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SlideTransition(
                      position: _slideAnimation,
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: RichText(
                          text: const TextSpan(
                            style: TextStyle(fontSize: 40, fontFamily: 'Montserrat', fontWeight: FontWeight.w700),
                            children: [
                              TextSpan(text: 'PRO ', style: TextStyle(color: Colors.black)),
                              TextSpan(text: 'FITNESS', style: TextStyle(color: Color(0xFFB0C929))),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: const Text(
                        "We train your body to be\ngreat and fit.",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.black87, height: 1.4),
                      ),
                    ),
                    const SizedBox(height: 48),
                    // Animated "Let's Start" Button
                    ScaleTransition(
                      scale: _buttonScaleAnimation,
                      child: SizedBox(
                        width: 230,
                        height: 65,
                        child: ElevatedButton(
                          onPressed: () => context.push('/onboarding'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1A1A1A),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            elevation: 8,
                          ),
                          child: const Text("LET'S START", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Improved Animated Card Helper with Staggering
  Widget _staggeredCard({
    double? left, double? right, double? top, double? bottom,
    required double delayStart,
    required Widget child,
  }) {
    return Positioned(
      left: left, right: right, top: top, bottom: bottom,
      child: FadeTransition(
        opacity: CurvedAnimation(
          parent: _controller,
          curve: Interval(delayStart, delayStart + 0.2, curve: Curves.easeIn),
        ),
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero).animate(
            CurvedAnimation(
              parent: _controller,
              curve: Interval(delayStart, delayStart + 0.3, curve: Curves.easeOutBack),
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildStatCard({required IconData icon, required String title, required String subtitle, required Color iconColor}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(height: 4),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11)),
          Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54, fontSize: 9)),
        ],
      ),
    );
  }
}