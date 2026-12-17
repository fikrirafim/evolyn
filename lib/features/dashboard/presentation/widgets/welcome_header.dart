
import 'package:flutter/material.dart';

class WelcomeHeader extends StatelessWidget {
  final String displayName;
  final VoidCallback onProfileTap;

  const WelcomeHeader({
    super.key,
    required this.displayName,
    required this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'WELCOME BACK',
              style: TextStyle(
                color: Color(0xFFB9B5C9),
                fontSize: 12,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              displayName,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Ready to level up today?',
              style: TextStyle(
                color: Color(0xFFB9B5C9),
                fontSize: 13,
              ),
            ),
          ],
        ),
        IconButton(
          onPressed: onProfileTap,
          icon: const Icon(
            Icons.person_outline,
            color: Color(0xFFA68AF0),
            size: 28,
          ),
          style: IconButton.styleFrom(
            backgroundColor: const Color(0xFF252A3B),
            padding: const EdgeInsets.all(12),
          ),
        ),
      ],
    );
  }
}
