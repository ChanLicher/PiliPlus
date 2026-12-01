import 'package:PiliPlus/common/widgets/video_card/card_enter_motion.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:material_ui/material_ui.dart';

/// 统一沉浸光感交互卡片：
/// - 仅响应鼠标悬停（触摸不粘滞）
/// - 悬停平滑微浮（AnimatedSlide + AnimatedScale easeOutBack）+ 边框光感提亮 + 柔和投影增强
/// - 内部严格按圆角裁剪，保证 InkWell 悬停/水波纹反馈与卡片圆角完全对齐
class LuminousGlassCard extends StatefulWidget {
  const LuminousGlassCard({
    super.key,
    required this.child,
    this.margin = const EdgeInsets.symmetric(horizontal: 12, vertical: 3.5),
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
    this.hoverScale = 1.016,
    this.hoverLiftY = -0.014,
    this.enableEnterMotion = true,
  });

  final Widget child;
  final EdgeInsetsGeometry margin;
  final BorderRadius borderRadius;
  final double hoverScale;
  final double hoverLiftY;
  final bool enableEnterMotion;

  @override
  State<LuminousGlassCard> createState() => _LuminousGlassCardState();
}

class _LuminousGlassCardState extends State<LuminousGlassCard> {
  final ValueNotifier<bool> _hovered = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _hovered.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Widget card = RepaintBoundary(
      child: Padding(
        padding: widget.margin,
        child: MouseRegion(
          onHover: (event) {
            if (event.kind == PointerDeviceKind.mouse &&
                event.delta != Offset.zero &&
                !_hovered.value) {
              _hovered.value = true;
            }
          },
          onExit: (_) {
            if (_hovered.value) {
              _hovered.value = false;
            }
          },
          child: ValueListenableBuilder<bool>(
            valueListenable: _hovered,
            child: RepaintBoundary(
              child: Material(
                type: MaterialType.transparency,
                borderRadius: widget.borderRadius,
                clipBehavior: Clip.antiAlias,
                child: widget.child,
              ),
            ),
            builder: (context, hovered, child) {
              return AnimatedSlide(
                offset: hovered ? Offset(0, widget.hoverLiftY) : Offset.zero,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                child: AnimatedScale(
                  scale: hovered ? widget.hoverScale : 1.0,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutBack,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(
                              0xFF191A1D,
                            ).withValues(alpha: hovered ? 0.98 : 0.94)
                          : Colors.white.withValues(
                              alpha: hovered ? 0.99 : 0.95,
                            ),
                      borderRadius: widget.borderRadius,
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withValues(
                                alpha: hovered ? 0.16 : 0.08,
                              )
                            : Colors.black.withValues(
                                alpha: hovered ? 0.09 : 0.045,
                              ),
                        width: 0.8,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark
                                ? (hovered ? 0.34 : 0.20)
                                : (hovered ? 0.085 : 0.035),
                          ),
                          blurRadius: hovered ? 16 : 10,
                          offset: Offset(0, hovered ? 6 : 3),
                        ),
                      ],
                    ),
                    child: child,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    if (!widget.enableEnterMotion) return card;
    return CardEnterMotion(child: card);
  }
}
