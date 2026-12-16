import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../providers/auth_provider.dart';

/// Shown while the saved session is checked, then routes to the right screen.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  /// SharedPreferences key set once the onboarding slides were shown.
  static const onboardingSeenKey = 'onboarding_seen';

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _route();
  }

  Future<void> _route() async {
    final auth = context.read<AuthProvider>();
    // Keep the logo on screen briefly even when the check is instant
    await Future.wait([
      auth.ready,
      Future<void>.delayed(const Duration(milliseconds: 1200)),
    ]);
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    final String next;
    if (auth.isAuthenticated) {
      next = '/home';
    } else if (prefs.getBool(SplashPage.onboardingSeenKey) ?? false) {
      next = '/login';
    } else {
      next = '/onboarding';
    }
    Navigator.pushReplacementNamed(context, next);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF818CF8), Color(0xFF4F46E5)],
          ),
        ),
        child: SizedBox.expand(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.language, size: 96, color: Colors.white),
              SizedBox(height: 18),
              Text(
                'PolyglotJoy',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Изучайте языки с удовольствием',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              SizedBox(height: 40),
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
