import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class PetPalBackground extends StatelessWidget {
  const PetPalBackground({super.key, required this.child, this.showGlow = true});

  final Widget child;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFDFEFE), Color(0xFFEAF6F5), Color(0xFFF6FAFC)],
        ),
      ),
      child: Stack(
        children: [
          if (showGlow)
            Positioned(
              top: -90,
              right: -50,
              child: _Glow(color: PetPalColors.orange.withOpacity(0.14), size: 220),
            ),
          if (showGlow)
            Positioned(
              bottom: -120,
              left: -40,
              child: _Glow(color: PetPalColors.teal.withOpacity(0.12), size: 260),
            ),
          child,
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withOpacity(0.0)]),
        ),
      ),
    );
  }
}
