import 'package:flutter/material.dart';

import '../../start_route.dart';
import '../../theme/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  // One controller drives everything: 0 to 1 over 2.6 seconds
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  // Circles rise first (0 to 60 percent)
  late final Animation<double> _circles = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.0, 0.6, curve: Curves.easeOutCubic),
  );

  // Logo fades in and grows a little (10 to 50 percent)
  late final Animation<double> _logo = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.1, 0.5, curve: Curves.easeOutCubic),
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      // Phone setting "remove animations": show the end state, then go
      _c.value = 1;
      Future.delayed(const Duration(seconds: 1), _next);
    } else {
      _c.forward().whenComplete(_next);
    }
  }

  // Language screen (first time), dashboard (logged in) or login
  void _next() {
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, startRoute());
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  // A round shape that rises from below the screen edge
  Widget _circle({
    required double size,
    required Color color,
    required double rise,
  }) {
    return AnimatedBuilder(
      animation: _circles,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, (1 - _circles.value) * rise),
        child: child,
      ),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The splash always uses the brand colours, in light and dark mode
    return Scaffold(
      backgroundColor: AppColors.ivory,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Orange circle (behind), bottom right
          Positioned(
            right: -70,
            bottom: -90,
            child: _circle(size: 240, color: AppColors.accent, rise: 200),
          ),
          // Teal circle (front), bottom left
          Positioned(
            left: -100,
            bottom: -120,
            child: _circle(size: 320, color: AppColors.primary, rise: 260),
          ),
          // Logo in the middle
          Align(
            alignment: const Alignment(0, -0.15),
            child: FadeTransition(
              opacity: _logo,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.85, end: 1.0).animate(_logo),
                child: Image.asset('assets/logo.png', width: 220),
              ),
            ),
          ),
          // Thin progress line under the logo
          Align(
            alignment: const Alignment(0, 0.3),
            child: SizedBox(
              width: 120,
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) => ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: _c.value,
                    minHeight: 4,
                    color: AppColors.primary,
                    backgroundColor: AppColors.mist,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
