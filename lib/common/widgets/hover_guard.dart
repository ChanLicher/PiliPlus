import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// 全局伪悬停与焦点回退守卫：
/// 1. 将焦点高亮策略设为 alwaysTouch，避免关闭弹窗/浮层或切页时焦点自动回退导致按钮/菜单无故高亮；
/// 2. 记录活跃的鼠标/触控笔设备，在切页、切 Tab、关弹窗或触屏点击后将虚拟光标停泊到视口外，
///    触发所有残留悬停的 onExit，直到物理鼠标再次移动才恢复正常悬停。
class HoverGuard {
  HoverGuard._();

  static const Offset _parkedPosition = Offset(-10000, -10000);

  static bool _initialized = false;
  static bool _dispatchingSynthetic = false;
  static bool _parkScheduled = false;
  static final Map<int, ({int viewId, PointerDeviceKind kind})> _hoverDevices =
      <int, ({int viewId, PointerDeviceKind kind})>{};

  static void init() {
    if (_initialized) return;
    _initialized = true;
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTouch;
    GestureBinding.instance.pointerRouter.addGlobalRoute(_handlePointerEvent);
  }

  static void _handlePointerEvent(PointerEvent event) {
    if (_dispatchingSynthetic) return;
    if (event is PointerRemovedEvent) {
      _hoverDevices.remove(event.device);
      return;
    }
    if (event.kind == PointerDeviceKind.mouse ||
        event.kind == PointerDeviceKind.stylus) {
      _hoverDevices[event.device] = (viewId: event.viewId, kind: event.kind);
      return;
    }
    if (event is PointerDownEvent && event.kind == PointerDeviceKind.touch) {
      parkCursor();
    }
  }

  /// 在当前帧结束后将已记录的鼠标/触控笔坐标停泊到屏幕外，清除一切残留悬停状态。
  static void parkCursor() {
    if (_hoverDevices.isEmpty || _parkScheduled) return;
    _parkScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _parkScheduled = false;
      if (_hoverDevices.isEmpty) return;
      final devices = Map<int, ({int viewId, PointerDeviceKind kind})>.of(
        _hoverDevices,
      );
      _dispatchingSynthetic = true;
      try {
        for (final entry in devices.entries) {
          GestureBinding.instance.handlePointerEvent(
            PointerHoverEvent(
              viewId: entry.value.viewId,
              device: entry.key,
              kind: entry.value.kind,
              position: _parkedPosition,
            ),
          );
        }
      } finally {
        _dispatchingSynthetic = false;
      }
    });
  }
}
