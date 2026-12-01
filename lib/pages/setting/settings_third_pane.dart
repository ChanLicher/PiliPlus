import 'dart:async' show Completer;

import 'package:PiliPlus/common/widgets/glass_menu_route.dart'
    show AnchoredPopoverScope;
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// 宽屏设置页统一三级菜单宽度
const double kSettingsThirdPaneWidth = 340.0;

/// 宽屏设置页三级面板控制器：
/// - 初始状态关闭（保持原双栏布局）
/// - 点击二级菜单项时从右侧滑入统一宽度的三级面板，同时挤压推动左侧一、二级菜单
/// - 弹窗类三级菜单保持自身自然高度与沉浸光感毛玻璃卡片，不强行拉满全高、不重复加标题栏
/// - 子页面类三级菜单直接挂入独立嵌套 Navigator，沿用其自身返回栏与滚动，杜绝界面套界面
class SettingsThirdPaneController extends ChangeNotifier {
  WidgetBuilder? _builder;
  bool _isFullPage = false;
  double? _anchorGlobalY;
  int _version = 0;
  Completer<dynamic>? _completer;
  RouteSettings? _routeSettings;

  bool get isOpen => _builder != null;
  WidgetBuilder? get builder => _builder;
  bool get isFullPage => _isFullPage;
  double? get anchorGlobalY => _anchorGlobalY;
  int get version => _version;
  RouteSettings? get routeSettings => _routeSettings;

  Future<T?> openPopover<T>({
    required WidgetBuilder builder,
    double? anchorGlobalY,
    String? title,
  }) {
    _completePending(null);
    final completer = Completer<T?>();
    _completer = completer;
    _builder = builder;
    _anchorGlobalY = anchorGlobalY;
    _isFullPage = false;
    _routeSettings = const RouteSettings(name: '/settings_third_popover');
    _version++;
    notifyListeners();
    return completer.future;
  }

  Future<T?> openPage<T>({
    required WidgetBuilder builder,
    String? title,
    RouteSettings? routeSettings,
  }) {
    _completePending(null);
    final completer = Completer<T?>();
    _completer = completer;
    _builder = builder;
    _anchorGlobalY = null;
    _isFullPage = true;
    _routeSettings =
        routeSettings ?? const RouteSettings(name: '/settings_third_page');
    _version++;
    notifyListeners();
    return completer.future;
  }

  Future<T?> openNamedRoute<T>(
    String routeName, {
    Object? arguments,
    String? title,
  }) {
    final page = Get.routeTree.matchRoute(routeName).route?.page;
    if (page == null) {
      return Get.toNamed<T>(routeName, arguments: arguments) ??
          Future<T?>.value(null);
    }
    return openPage<T>(
      builder: (_) => page(),
      title: title,
      routeSettings: RouteSettings(name: routeName, arguments: arguments),
    );
  }

  void completeAndClose([dynamic result]) {
    if (!isOpen) return;
    _completePending(result);
    _builder = null;
    _anchorGlobalY = null;
    _routeSettings = null;
    notifyListeners();
  }

  void close() => completeAndClose(null);

  void _completePending(dynamic value) {
    final c = _completer;
    _completer = null;
    if (c != null && !c.isCompleted) {
      c.complete(value);
    }
  }

  @override
  void dispose() {
    _completePending(null);
    super.dispose();
  }
}

class SettingsThirdPaneScope extends InheritedWidget {
  const SettingsThirdPaneScope({
    super.key,
    required this.controller,
    required super.child,
  });

  final SettingsThirdPaneController controller;

  static SettingsThirdPaneController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<SettingsThirdPaneScope>()
        ?.controller;
  }

  @override
  bool updateShouldNotify(SettingsThirdPaneScope oldWidget) =>
      controller != oldWidget.controller;
}

/// 三级面板容器：
/// - 透明承接设置页统一背景，与二级菜单之间使用与一二级一致的细分隔线
/// - 弹窗类菜单保持原始自然高度与毛玻璃卡片质感（点击上下空白可平滑关闭）
/// - 子页面类菜单直接渲染在嵌套 Navigator 内，自带返回键即可关闭三级面板
class SettingsThirdPaneHost extends StatelessWidget {
  const SettingsThirdPaneHost({
    super.key,
    required this.controller,
    required this.paneWidth,
  });

  final SettingsThirdPaneController controller;
  final double paneWidth;

  @override
  Widget build(BuildContext context) {
    final builder = controller.builder;
    if (builder == null) return const SizedBox.shrink();

    return Navigator(
      key: ValueKey('settings_third_nav_${controller.version}'),
      observers: [_ThirdPanePopObserver(controller)],
      onGenerateRoute: (_) => PageRouteBuilder<dynamic>(
        opaque: false,
        settings: controller.routeSettings,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (navCtx, _, _) {
          if (controller.isFullPage) {
            return ClipRect(
              child: Builder(builder: builder),
            );
          }
          final cardWidth = (paneWidth - 24).clamp(240.0, paneWidth);
          return LayoutBuilder(
            builder: (ctx, constraints) {
              double topOffset = 12.0;
              final anchorY = controller.anchorGlobalY;
              if (anchorY != null) {
                final paneBox = ctx.findRenderObject() as RenderBox?;
                if (paneBox != null && paneBox.hasSize) {
                  final paneTop = paneBox.localToGlobal(Offset.zero).dy;
                  topOffset = (anchorY - paneTop).clamp(
                    12.0,
                    (constraints.maxHeight * 0.55).clamp(12.0, constraints.maxHeight),
                  );
                }
              }
              return Stack(
                children: [
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: controller.close,
                      child: const SizedBox.expand(),
                    ),
                  ),
                  CustomSingleChildLayout(
                    delegate: _ThirdPanePopoverLayoutDelegate(
                      preferredTop: topOffset,
                      cardWidth: cardWidth,
                    ),
                    child: AnchoredPopoverScope(
                      child: Builder(builder: builder),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _ThirdPanePopoverLayoutDelegate extends SingleChildLayoutDelegate {
  _ThirdPanePopoverLayoutDelegate({
    required this.preferredTop,
    required this.cardWidth,
  });

  final double preferredTop;
  final double cardWidth;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final maxH = (constraints.maxHeight - 24).clamp(120.0, constraints.maxHeight);
    return BoxConstraints(
      minWidth: cardWidth,
      maxWidth: cardWidth,
      minHeight: 0,
      maxHeight: maxH,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final x = ((size.width - childSize.width) / 2).clamp(0.0, size.width);
    final maxTop = (size.height - childSize.height - 12).clamp(12.0, size.height);
    final y = preferredTop.clamp(12.0, maxTop);
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_ThirdPanePopoverLayoutDelegate oldDelegate) {
    return preferredTop != oldDelegate.preferredTop ||
        cardWidth != oldDelegate.cardWidth;
  }
}

class _ThirdPanePopObserver extends NavigatorObserver {
  _ThirdPanePopObserver(this.controller);

  final SettingsThirdPaneController controller;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (previousRoute == null) {
      route.popped.then((value) {
        controller.completeAndClose(value);
      });
    }
  }
}
