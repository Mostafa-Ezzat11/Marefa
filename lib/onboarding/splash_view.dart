import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:marefa/general%20pages/services/auth_service.dart';
import 'package:marefa/onboarding/onboarding1.dart';
import 'package:marefa/student/views/student_main_view.dart';
import 'package:marefa/teacher/views/teacher_main_view.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _fadeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _controller.forward();

    _timer = Timer(const Duration(seconds: 4), () {
      if (!mounted) return;
      _checkLogin();
    });
  }

  Future<void> _checkLogin() async {
    try {
      final User? user = await AuthService.instance.restoreSession();

      if (!mounted) return;

      if (user == null) {
        _goToOnboarding();
        return;
      }

      await user.reload();

      if (!mounted) return;

      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser == null) {
        _goToOnboarding();
        return;
      }

      // Check email verification for email/password accounts.
      final isEmailPasswordUser = currentUser.providerData.any(
        (provider) => provider.providerId == 'password',
      );

      if (isEmailPasswordUser && !currentUser.emailVerified) {
        await AuthService.instance.logout();

        if (!mounted) return;

        _goToOnboarding();
        return;
      }

      // Get user role from Firestore.
      final role = await AuthService.instance.getUserRole(currentUser.uid);

      if (!mounted) return;

      if (role == 'student') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => StudentMainView()),
        );
      } else if (role == 'teacher') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => TeacherMainView()),
        );
      } else {
        await AuthService.instance.logout();

        if (!mounted) return;

        _goToOnboarding();
      }
    } catch (e) {
      debugPrint('Splash authentication error: $e');

      if (!mounted) return;

      // Don't automatically log out on temporary errors.
      _goToOnboarding();
    }
  }

  void _goToOnboarding() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => Onboarding1()),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff297253),
      body: Center(
        child: SlideTransition(
          position: _slideAnimation,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 62,
                  height: 62,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Text(
                    'M',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF258267),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // App Name
                const Text(
                  'Marefa',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 7),

                // App Slogan
                const Text(
                  'Learn Today · Build Tomorrow',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
