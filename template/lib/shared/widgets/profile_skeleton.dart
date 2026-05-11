import 'package:flutter/material.dart';

class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;
    BoxDecoration box([double radius = 8]) => BoxDecoration(
          color: base,
          borderRadius: BorderRadius.circular(radius),
        );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(color: base, shape: BoxShape.circle),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Container(width: 140, height: 18, decoration: box()),
        ),
        const SizedBox(height: 8),
        Center(
          child: Container(width: 220, height: 14, decoration: box()),
        ),
        const SizedBox(height: 32),
        for (var i = 0; i < 5; i++) ...[
          Container(height: 48, decoration: box(12)),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
