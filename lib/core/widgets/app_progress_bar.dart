import 'package:flutter/cupertino.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';

class AppProgressBar extends StatelessWidget {
  final double progress;
  final double height;
  final Color? color;
  final List<Color>? gradient;
  final Color trackColor;

  const AppProgressBar({
    super.key,
    required this.progress,
    this.height = 6,
    this.color,
    this.gradient,
    this.trackColor = AppColors.surfaceAlt,
  });

  @override
  Widget build(BuildContext context) {
    final value = progress.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        height: height,
        color: trackColor,
        child: LayoutBuilder(
          builder: (_, c) => Row(
            children: [
              Container(
                width: c.maxWidth * value,
                decoration: BoxDecoration(
                  color: gradient == null
                      ? (color ?? AppColors.primary)
                      : null,
                  gradient: gradient != null
                      ? LinearGradient(colors: gradient!)
                      : null,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
