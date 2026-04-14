import 'package:flutter/material.dart';
import 'dart:async';
import 'package:subtrack/core/services/security_service.dart';
import 'package:subtrack/features/auth/presentation/activation_screen.dart';
import 'package:subtrack/main.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    // منظر سريع جداً (يدوب ثانية ونصف)
    await Future.delayed(const Duration(milliseconds: 1500));

    if (!mounted) return;

    final securityService = SecurityService();
    final isActivated = await securityService.isActivated();

    // اذهب للشاشة الصح بناءً على التفعيل
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) =>
            isActivated ? const MainNavigator() : const ActivationScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F2027), // نفس لون خلفية التطبيق
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // الشعار الجديد اللي صممناه
            Image.asset(
              'assets/images/app_icon.png',
              height: 120, // حجم الشعار في شاشة الدخول
              width: 120,
            ),
            const SizedBox(height: 24),
            // اسم التطبيق وجملة تسويقية
            const Text(
              'SubTrack',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.5,
              ),
            ),
            const Text(
              'Master Your Subscriptions',
              style: TextStyle(
                color: Color(0xFF8E8E93),
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
