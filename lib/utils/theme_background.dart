import 'package:flutter/material.dart';

/// Fondo de pantalla que sigue el color de acento y el modo claro/oscuro.
class AppPageBackground extends StatelessWidget {
  const AppPageBackground({super.key, required this.child});

  final Widget child;

  static BoxDecoration decoration(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool dark = Theme.of(context).brightness == Brightness.dark;

    if (dark) {
      return BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[
            colors.surface,
            Color.alphaBlend(colors.primary.withValues(alpha: 0.14), colors.surface),
            colors.surfaceContainerHighest.withValues(alpha: 0.45),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      );
    }

    return BoxDecoration(
      gradient: LinearGradient(
        colors: <Color>[
          Color.alphaBlend(colors.primary.withValues(alpha: 0.07), colors.surface),
          colors.surface,
          Color.alphaBlend(colors.secondary.withValues(alpha: 0.05), colors.surfaceContainerLowest),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: decoration(context),
      child: child,
    );
  }
}
