import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'game_list_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingData> _onboardingSteps = [
    OnboardingData(
      title: "FUNXRUSH",
      subtitle: "Ready to enter the arena?",
      isDark: true,
      showLogo: true,
    ),
    OnboardingData(
      title: "Games for\nEvery Moment",
      subtitle: "Whether you have 2, 5, or 10 minutes, there's always a challenge waiting.",
      isDark: false,
      showLogo: true,
      features: [
        {"title": "INSTANT START", "desc": "Zero load times, pure adrenaline.", "icon": Icons.bolt},
        {"title": "ELITE REWARDS", "desc": "Earn while you conquer.", "icon": Icons.stars},
        {"title": "GLOBAL RANK", "desc": "Climb the urgent leaderboard.", "icon": Icons.groups},
      ],
    ),
    OnboardingData(
      title: "Unlock Rewards\nEvery Day",
      subtitle: "Win games, climb the ranks, and earn exclusive rewards for your performance.",
      isDark: false,
      showLogo: true,
      showGift: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: _onboardingSteps.length,
            itemBuilder: (context, index) {
              return OnboardingPage(
                data: _onboardingSteps[index],
                onNext: () {
                  if (_currentPage < _onboardingSteps.length - 1) {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  } else {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const GameListScreen()),
                    );
                  }
                },
                onPrevious: () {
                  _pageController.previousPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class OnboardingData {
  final String title;
  final String subtitle;
  final bool isDark;
  final bool showLogo;
  final bool showGift;
  final List<Map<String, dynamic>>? features;

  OnboardingData({
    required this.title,
    required this.subtitle,
    this.isDark = true,
    this.showLogo = false,
    this.showGift = false,
    this.features,
  });
}

class OnboardingPage extends StatelessWidget {
  final OnboardingData data;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const OnboardingPage({
    super.key,
    required this.data,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: data.isDark ? AppColors.background : Colors.white,
        gradient: !data.isDark
            ? RadialGradient(
                center: Alignment.centerRight,
                radius: 1.5,
                colors: [
                  AppColors.primary.withOpacity(0.1),
                  Colors.white,
                ],
              )
            : null,
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              if (data.showLogo)
                Image.asset('assets/images/funx.png', height: 60),
              const Spacer(),
              if (data.showGift) _buildGiftIcon(),
              const SizedBox(height: 40),
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutCubic,
                builder: (context, double value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, 30 * (1 - value)),
                      child: Column(
                        children: [
                          _buildTitle(),
                          const SizedBox(height: 20),
                          Text(
                            data.subtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: data.isDark ? Colors.white70 : Colors.black54,
                              fontSize: 15,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 40),
              if (data.features != null) _buildFeaturesList(),
              const Spacer(),
              _buildPagination(),
              const SizedBox(height: 30),
              _buildNextButton(),
              const SizedBox(height: 20),
              _buildBottomLink(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    List<String> parts = data.title.split('\n');
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w900,
          color: data.isDark ? Colors.white : Colors.black,
          height: 1.1,
        ),
        children: [
          TextSpan(text: parts[0]),
          if (parts.length > 1) ...[
            const TextSpan(text: '\n'),
            TextSpan(
              text: parts[1],
              style: const TextStyle(color: AppColors.primary),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGiftIcon() {
    return Container(
      height: 200,
      width: 200,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 40,
            spreadRadius: 10,
          )
        ],
      ),
      child: const Center(
        child: Icon(Icons.card_giftcard, size: 100, color: AppColors.primary),
      ),
    );
  }

  Widget _buildFeaturesList() {
    return Column(
      children: data.features!.map((f) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
                  ],
                ),
                child: Icon(f['icon'], color: AppColors.primary, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      f['title'],
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      f['desc'],
                      style: const TextStyle(color: Colors.black54, fontSize: 12),
                    ),
                  ],
                ),
              )
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPagination() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 30,
          height: 6,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: Colors.grey.withOpacity(0.3),
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }

  Widget _buildNextButton() {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4ADE80), Color(0xFF22C55E)],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: ElevatedButton(
        onPressed: onNext,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              data.showGift ? "LET'S GO" : "NEXT",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(width: 10),
            const Icon(Icons.arrow_forward, color: Colors.white),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomLink() {
    return TextButton(
      onPressed: data.showGift ? onPrevious : () {},
      child: Text(
        data.showGift ? "PREVIOUS STEP" : "SKIP INTRO",
        style: const TextStyle(
          color: Colors.black45,
          fontWeight: FontWeight.bold,
          fontSize: 12,
          letterSpacing: 1,
        ),
      ),
    );
  }
}
