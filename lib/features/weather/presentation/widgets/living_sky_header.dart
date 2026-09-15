import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class LivingSkyHeader extends StatelessWidget {
  final SkyAtmosphere atmosphere;
  final Widget child;

  const LivingSkyHeader({
    super.key,
    required this.atmosphere,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: atmosphere.gradientColors,
        ),
      ),
      child: Stack(
        children: [
          // Ambient soft glow effect
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                // BoxDecoration tidak punya blurRadius; radial gradient yang
                // memudar ke transparan memberi glow lembut tanpa tepi keras.
                gradient: RadialGradient(
                  colors: [
                    atmosphere.accentColor.withValues(alpha: 0.18),
                    atmosphere.accentColor.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(child: child),
        ],
      ),
    );
  }
}
