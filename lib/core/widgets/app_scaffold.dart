import 'package:flutter/cupertino.dart';

import '../theme/app_colors.dart';
import 'warm_background.dart';

class AppScaffold extends StatelessWidget {
  final Widget child;
  final bool useWarmBackground;
  final List<Color>? gradient;
  final bool topSafeArea;
  final bool bottomSafeArea;
  final ObstructingPreferredSizeWidget? navigationBar;
  final Color? backgroundColor;

  const AppScaffold({
    super.key,
    required this.child,
    this.useWarmBackground = true,
    this.gradient,
    this.topSafeArea = true,
    this.bottomSafeArea = false,
    this.navigationBar,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    Widget body = child;
    if (topSafeArea || bottomSafeArea) {
      body = SafeArea(
        top: topSafeArea,
        bottom: bottomSafeArea,
        child: body,
      );
    }
    if (useWarmBackground) {
      body = WarmBackground(gradient: gradient, child: body);
    }
    return CupertinoPageScaffold(
      backgroundColor: backgroundColor ?? AppColors.background,
      navigationBar: navigationBar,
      child: body,
    );
  }
}
