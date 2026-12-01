import 'package:PiliPlus/common/widgets/video_card/video_card_transition.dart'
    show AppleSpringCurve;
import 'package:material_ui/material_ui.dart';

/// 苹果流体弹簧卡片入场动效（轻盈上浮 + 微缩弹出 + 独立快速柔和淡入），
/// 配合 RepaintBoundary 隔离绘制层，供全站各类视频/直播/番剧/专栏卡片复用。
class CardEnterMotion extends StatefulWidget {
  const CardEnterMotion({
    super.key,
    required this.child,
    this.itemKey,
    this.beginScale = 0.95,
    this.beginOffsetY = 0.045,
    this.duration = const Duration(milliseconds: 500),
  });

  final Widget child;
  final Object? itemKey;
  final double beginScale;
  final double beginOffsetY;
  final Duration duration;

  @override
  State<CardEnterMotion> createState() => _CardEnterMotionState();
}

class _CardEnterMotionState extends State<CardEnterMotion>
    with SingleTickerProviderStateMixin {
  static final Curve _springCurve = AppleSpringCurve(
    response: 0.44,
    dampingRatio: 0.87,
    durationSeconds: 0.50,
  );
  static const Curve _fadeCurve = Interval(0.0, 0.52, curve: Curves.easeOut);

  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    final springCurved = CurvedAnimation(
      parent: _controller,
      curve: _springCurve,
    );
    _fade = CurvedAnimation(
      parent: _controller,
      curve: _fadeCurve,
    );
    _scale = Tween<double>(
      begin: widget.beginScale,
      end: 1.0,
    ).animate(springCurved);
    _slide = Tween<Offset>(
      begin: Offset(0, widget.beginOffsetY),
      end: Offset.zero,
    ).animate(springCurved);
    _controller.forward();
  }

  @override
  void didUpdateWidget(CardEnterMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.itemKey != null && widget.itemKey != oldWidget.itemKey) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: FadeTransition(
        opacity: _fade,
        child: SlideTransition(
          position: _slide,
          child: ScaleTransition(
            scale: _scale,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
