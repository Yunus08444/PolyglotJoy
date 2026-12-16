import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../splash/splash_page.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _controller = PageController();
  int _page = 0;

  final List<_OnboardingSlide> _slides = const [
    _OnboardingSlide(
      title: 'Привет!',
      subtitle: 'Учите английский по 10 минут в день.',
      icon: Icons.language,
      gradient: [Color(0xFF818CF8), Color(0xFF6366F1)],
    ),
    _OnboardingSlide(
      title: 'Уроки',
      subtitle: 'Слова, фразы и упражнения от простого к сложному.',
      icon: Icons.menu_book,
      gradient: [Color(0xFF6366F1), Color(0xFF4F46E5)],
    ),
    _OnboardingSlide(
      title: 'Тесты',
      subtitle: 'Проверьте себя и сразу увидите ошибки.',
      icon: Icons.quiz,
      gradient: [Color(0xFF4F46E5), Color(0xFF4338CA)],
    ),
    _OnboardingSlide(
      title: 'Прогресс',
      subtitle: 'Очки, пройденные уроки и серия дней в профиле.',
      icon: Icons.emoji_events,
      gradient: [Color(0xFF4338CA), Color(0xFF3730A3)],
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < _slides.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );
    } else {
      _finish();
    }
  }

  void _skip() => _finish();

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(SplashPage.onboardingSeenKey, true);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: _slides.length,
            onPageChanged: (index) => setState(() => _page = index),
            itemBuilder: (context, index) {
              final slide = _slides[index];
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: slide.gradient,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 40,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 56,
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        child: Icon(slide.icon, size: 52, color: Colors.white),
                      ),
                      const SizedBox(height: 30),
                      Text(
                        slide.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        slide.subtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          Positioned(
            top: 34,
            right: 16,
            child: TextButton(
              onPressed: _skip,
              child: const Text(
                'Пропустить',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _slides.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _page == index ? 26 : 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: _page == index ? Colors.white : Colors.white54,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: _slides[_page].gradient.last,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _next,
                    child: Text(
                      _page == _slides.length - 1 ? 'Начать' : 'Далее',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingSlide {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;

  const _OnboardingSlide({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
  });
}
