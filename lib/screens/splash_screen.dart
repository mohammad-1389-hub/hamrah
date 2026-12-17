import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../state/app_scope.dart';
import '../widgets/logo.dart';
import 'auth_screen.dart';
import 'main_shell.dart';

/// صفحه شروع: نمایش لوگو و سپس رفتن به ورود یا صفحه اصلی.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _timer = Timer(const Duration(milliseconds: 1900), _goNext);
  }

  void _goNext() {
    if (!mounted) return;
    final state = context.getInheritedWidgetOfExactType<AppScope>()?.notifier;
    final Widget next = (state != null && state.isLoggedIn)
        ? const MainShell()
        : const AuthScreen();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, __, ___) => next,
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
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
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: navyGradient),
        child: Stack(
          children: [
            Positioned(
              top: -90,
              left: -90,
              child: _GlowCircle(size: 260, color: AppColors.turquoise),
            ),
            Positioned(
              bottom: -110,
              right: -80,
              child: _GlowCircle(size: 300, color: AppColors.turquoiseLight),
            ),
            Center(
              child: FadeTransition(
                opacity: _fade,
                child: ScaleTransition(
                  scale: _scale,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const HamrahLogo(size: 168),
                      const SizedBox(height: 28),
                      Container(
                        width: 44,
                        height: 3,
                        decoration: BoxDecoration(
                          gradient: turquoiseGradient,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'کارهای بیشتر، رفت‌وآمد کمتر',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xB3FFFFFF),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Positioned(
              bottom: 34,
              left: 0,
              right: 0,
              child: Text(
                'نسخه ۱٫۰',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Color(0x66FFFFFF)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowCircle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        shape: BoxShape.circle,
      ),
    );
  }
}
