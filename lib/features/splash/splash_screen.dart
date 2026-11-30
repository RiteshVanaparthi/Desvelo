import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../authentication/auth_screen.dart';
import '../home/app_shell.dart';
import '../onboarding/onboarding_screen.dart';
import '../../core/widgets/animated_visualizer.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1150));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _scale = Tween<double>(begin: .82, end: 1).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _controller.forward();
    _timer = Timer(const Duration(milliseconds: 1850), _continue);
  }

  void _continue() {
    if (!mounted) return;
    final settings = context.read<SettingsProvider>();
    final auth = context.read<AuthProvider>();
    final page = !settings.onboardingComplete
        ? const OnboardingScreen()
        : auth.isAuthenticated
            ? const AppShell()
            : const AuthScreen();
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, _, _) => page,
      transitionDuration: const Duration(milliseconds: 520),
      transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
    ));
  }

  @override
  void dispose() { _timer?.cancel(); _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: RadialGradient(center: Alignment(.1, -.4), radius: 1.2, colors: [Color(0xFF302054), AppColors.background, AppColors.background])),
          child: Center(child: AnimatedBuilder(animation: _controller, builder: (_, _) => Opacity(
            opacity: _fade.value,
            child: Transform.scale(scale: _scale.value, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(width: 82, height: 82, decoration: BoxDecoration(borderRadius: BorderRadius.circular(27), gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.accent, AppColors.accentBlue]), boxShadow: [BoxShadow(color: AppColors.accent.withValues(alpha: .35), blurRadius: 38, offset: const Offset(0, 12))]), child: const Icon(Icons.graphic_eq_rounded, size: 44, color: Colors.white)),
              const SizedBox(height: 28),
              const Text('DESVELO', style: TextStyle(fontSize: 36, letterSpacing: 8, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              const Text('where the stars meet the strings', style: TextStyle(color: AppColors.muted, fontSize: 12, letterSpacing: 1.1)),
              const SizedBox(height: 30),
              const AnimatedVisualizer(height: 28, barCount: 7),
            ]))),
          )),
        ),
      );
}
