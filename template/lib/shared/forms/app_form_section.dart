import 'package:flutter/material.dart';

class AppFormSection extends StatelessWidget {
  const AppFormSection({
    super.key,
    this.title,
    this.description,
    required this.children,
    this.spacing = 16,
  });

  final String? title;
  final String? description;
  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spaced = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      spaced.add(children[i]);
      if (i != children.length - 1) {
        spaced.add(SizedBox(height: spacing));
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null) ...[
          Text(title!, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
        ],
        if (description != null) ...[
          Text(
            description!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
        ] else if (title != null)
          const SizedBox(height: 8),
        ...spaced,
      ],
    );
  }
}
