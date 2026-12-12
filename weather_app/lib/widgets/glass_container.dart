import 'dart:ui';

import 'package:material_ui/material_ui.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final double blur;
  final double opacity;
  final Color tintColor;

  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.padding = const EdgeInsets.all(20),
    this.blur = 16,
    this.opacity = 0.14,
    this.tintColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                tintColor.withAlpha(
                  ((opacity + 0.06).clamp(0.0, 1.0) * 255).round(),
                ),
                tintColor.withAlpha((opacity.clamp(0.0, 1.0) * 255).round()),
              ],
            ),
            border: Border.all(
              color: Colors.white.withAlpha((0.26 * 255).round()),
              width: 1.2,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
