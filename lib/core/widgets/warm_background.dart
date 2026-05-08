import 'package:flutter/cupertino.dart';
import '../theme/app_colors.dart';

class WarmBackground extends StatelessWidget {
  final Widget child;
  final List<Color>? gradient;

  const WarmBackground({
    super.key,
    required this.child,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: gradient ??
                  const [
                    Color(0xFFFAF7F2),
                    Color(0xFFF6EFE7),
                    Color(0xFFF3E9DD),
                  ],
            ),
          ),
        ),
        const _SoftShapes(),
        child,
      ],
    );
  }
}

class _SoftShapes extends StatelessWidget {
  const _SoftShapes();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -120,
            right: -80,
            child: _blob(220, AppColors.primaryLight.withValues(alpha: 0.18)),
          ),
          Positioned(
            top: 220,
            left: -70,
            child: _blob(180, AppColors.accent.withValues(alpha: 0.10)),
          ),
          Positioned(
            bottom: -100,
            right: -60,
            child: _blob(240, AppColors.mossGreen.withValues(alpha: 0.10)),
          ),
        ],
      ),
    );
  }

  Widget _blob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
