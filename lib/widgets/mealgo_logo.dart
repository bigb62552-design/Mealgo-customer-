import 'package:flutter/material.dart';

/// Shared MealGo brand mark and wordmark for all MealGo apps.
class MealGoLogo extends StatelessWidget {
  const MealGoLogo({super.key, this.compact = false, this.light = false});

  final bool compact;
  final bool light;

  static const coral = Color(0xFFFF6B4A);
  static const ink = Color(0xFF24201F);

  @override
  Widget build(BuildContext context) {
    final markSize = compact ? 38.0 : 46.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: markSize,
          height: markSize,
          decoration: BoxDecoration(
            color: coral,
            borderRadius: BorderRadius.circular(compact ? 12 : 15),
          ),
          child: Icon(
            Icons.restaurant_menu_rounded,
            color: Colors.white,
            size: compact ? 23 : 28,
          ),
        ),
        const SizedBox(width: 9),
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: compact ? 23 : 27,
              fontWeight: FontWeight.w900,
              letterSpacing: -1.1,
              color: light ? Colors.white : ink,
            ),
            children: const [
              TextSpan(text: 'Meal'),
              TextSpan(text: 'Go', style: TextStyle(color: coral)),
            ],
          ),
        ),
      ],
    );
  }
}
