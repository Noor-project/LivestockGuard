import 'package:flutter/material.dart';

class AppFrame extends StatelessWidget {
  const AppFrame({super.key, required this.child});

  final Widget child;
  static const double phoneWidth = 420;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    if (mq.size.width <= 600) return child;

    return ColoredBox(
      color: const Color(0xFFE3E8E2),
      child: Center(
        child: SizedBox(
          width: phoneWidth,
          height: double.infinity,
          child: DecoratedBox(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 30,
                ),
              ],
            ),
            child: ClipRect(
              child: MediaQuery(
                data: mq.copyWith(size: Size(phoneWidth, mq.size.height)),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
