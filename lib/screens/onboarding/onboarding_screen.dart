import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/onboarding_data.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingData> _onboardingList = [
    OnboardingData(
      titlePart1: "PERFECT BODY\nDOING ",
      titleHighlight: "CROSSFIT",
      titlePart2: "\nEXERCISES",
      imagePath: 'assets/images/onboarding1.png',
      themeColor: const Color(0xFFA9C128),
    ),
    OnboardingData(
      titlePart1: "SHOT STRONG\n",
      titleHighlight: "TIMELESS",
      titlePart2: "\nMAN TRAINING",
      imagePath: 'assets/images/onboarding2.png',
      themeColor: const Color(0xFFFFB700),
    ),
    OnboardingData(
      titlePart1: "HEALTHY MUSCULAR\n",
      titleHighlight: "SPORTSWOMAN",
      titlePart2: "\nSTANDING",
      imagePath: 'assets/images/onboarding3.png',
      themeColor: const Color(0xFFA9C128),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemCount: _onboardingList.length,
            itemBuilder: (context, index) {
              // We use AnimatedBuilder to detect the scroll position for a scale effect
              return AnimatedBuilder(
                animation: _pageController,
                builder: (context, child) {
                  double value = 1.0;
                  if (_pageController.position.hasContentDimensions) {
                    value = (_pageController.page! - index);
                    value = (1 - (value.abs() * 0.3)).clamp(0.0, 1.0);
                  }
                  return _buildPageContent(_onboardingList[index], value, index == _currentPage);
                },
              );
            },
          ),

          // Bottom Controls
          Positioned(
            bottom: 50,
            left: 30,
            right: 30,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => context.push('/login'),
                  child: const Text(
                    "SKIP",
                    style: TextStyle(color: Colors.black, fontFamily: 'Montserrat', fontWeight: FontWeight.bold),
                  ),
                ),

                Row(
                  children: List.generate(
                    _onboardingList.length,
                        (index) => _buildDot(index),
                  ),
                ),

                TextButton(
                  onPressed: () {
                    if (_currentPage < _onboardingList.length - 1) {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeInOutCubic,
                      );
                    } else {
                      context.push('/login');
                    }
                  },
                  child: const Text(
                    "NEXT",
                    style: TextStyle(color: Colors.black, fontFamily: 'Montserrat', fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageContent(OnboardingData data, double scale, bool isCurrentPage) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [data.themeColor.withOpacity(0.2), Colors.white],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animated Image: Scales down slightly as it swipes away
          Transform.scale(
            scale: scale,
            child: Image.asset(
              data.imagePath,
              height: MediaQuery.of(context).size.height * 0.45,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 40),

          // Animated Text: Slides up and fades in when it becomes the active page
          AnimatedOpacity(
            duration: const Duration(milliseconds: 400),
            opacity: isCurrentPage ? 1.0 : 0.0,
            child: TweenAnimationBuilder<Offset>(
              duration: const Duration(milliseconds: 500),
              tween: isCurrentPage
                  ? Tween(begin: const Offset(0, 20), end: Offset.zero)
                  : Tween(begin: Offset.zero, end: const Offset(0, 20)),
              builder: (context, offset, child) {
                return Transform.translate(
                  offset: offset,
                  child: child,
                );
              },
              child: RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 28,
                    fontFamily: 'Montserrat',
                    fontWeight: FontWeight.w900,
                    color: Colors.black,
                    height: 1.2,
                  ),
                  children: [
                    TextSpan(text: data.titlePart1),
                    TextSpan(text: data.titleHighlight, style: TextStyle(color: data.themeColor)),
                    TextSpan(text: data.titlePart2),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot(int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(right: 8),
      height: 8,
      width: _currentPage == index ? 24 : 8,
      decoration: BoxDecoration(
        color: _currentPage == index ? const Color(0xFFA9C128) : Colors.grey.withOpacity(0.3),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}