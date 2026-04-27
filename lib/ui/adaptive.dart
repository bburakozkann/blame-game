import 'dart:math' as math;

import 'package:flutter/widgets.dart';

class BlameViewport extends InheritedWidget {
  const BlameViewport({
    required this.scale,
    required super.child,
    super.key,
  });

  final double scale;

  static double scaleOf(BuildContext context) {
    final viewport =
        context.dependOnInheritedWidgetOfExactType<BlameViewport>();
    return viewport?.scale ?? 1.0;
  }

  static double scaled(
    BuildContext context,
    double value, {
    double min = 0.0,
    double? max,
  }) {
    final scaledValue = value * scaleOf(context);
    if (max == null) return math.max(min, scaledValue);
    return scaledValue.clamp(min, max);
  }

  @override
  bool updateShouldNotify(BlameViewport oldWidget) => scale != oldWidget.scale;
}
