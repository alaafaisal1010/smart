import 'dart:async';
import 'package:flutter/material.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // تحريك Fade In للشعار والنص
    _fadeController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _fadeController, curve: Curves.easeIn));

    _fadeController.forward();

    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE3F2FD),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // شعار مركب
              Stack(
                alignment: Alignment.center,
                children: [
                  // أيقونة كتاب
                  Icon(Icons.menu_book, size: 100, color: Colors.white),
                  // قبعة تخرج
                  Positioned(
                    top: 10,
                    child: Icon(Icons.school, size: 60, color: Colors.white70),
                  ),
                  // لمسة ذكية (رمز لمبة)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Icon(Icons.lightbulb, size: 40, color: Colors.yellow),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'المساعد الدراسي الذكي',
                style: const TextStyle(
                  fontSize: 26,
                  color: Color(0xFF1565C0),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: 60,
                height: 60,
                child: CircularProgressIndicator(
                  strokeWidth: 6,
                  color: const Color(0xFF42A5F5),
                  backgroundColor: Colors.white.withOpacity(0.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
