import 'package:material_ui/material_ui.dart';

/// 鸿蒙 Next 沉浸光感圆球滑块 Thumb（纯白光感圆球 + 柔和环境投影 + 细描边）
class HarmonySliderThumbShape extends SliderComponentShape {
  const HarmonySliderThumbShape({this.enabledThumbRadius = 9.5});

  final double enabledThumbRadius;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return Size.fromRadius(enabledThumbRadius);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    final radius = enabledThumbRadius + activationAnimation.value * 1.4;

    // 柔和环境阴影
    final shadowPath = Path()
      ..addOval(Rect.fromCircle(center: center + const Offset(0, 1.5), radius: radius));
    canvas.drawShadow(shadowPath, Colors.black.withValues(alpha: 0.34), 4.0, true);

    // 纯白光感球体
    final fillPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, fillPaint);

    // 细腻外描边提升浅色背景层次感
    final rimPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    canvas.drawCircle(center, radius, rimPaint);
  }
}

/// 构造鸿蒙 Next 沉浸光感全局 SliderThemeData
SliderThemeData buildHarmonySliderTheme({
  required ColorScheme colorScheme,
  required bool isDark,
}) {
  return SliderThemeData(
    trackHeight: 7.5,
    trackShape: const RoundedRectSliderTrackShape(),
    thumbShape: const HarmonySliderThumbShape(enabledThumbRadius: 9.5),
    overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
    activeTrackColor: colorScheme.primary,
    inactiveTrackColor: isDark
        ? Colors.white.withValues(alpha: 0.15)
        : Colors.black.withValues(alpha: 0.09),
    disabledActiveTrackColor: colorScheme.primary.withValues(alpha: 0.35),
    disabledInactiveTrackColor: isDark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.black.withValues(alpha: 0.04),
    thumbColor: Colors.white,
    overlayColor: colorScheme.primary.withValues(alpha: isDark ? 0.20 : 0.14),
    activeTickMarkColor: Colors.white.withValues(alpha: 0.55),
    inactiveTickMarkColor: (isDark ? Colors.white : Colors.black).withValues(
      alpha: 0.22,
    ),
    valueIndicatorColor: colorScheme.primary,
    valueIndicatorTextStyle: TextStyle(
      fontSize: 12.5,
      fontWeight: FontWeight.w600,
      color: colorScheme.onPrimary,
    ),
  );
}
