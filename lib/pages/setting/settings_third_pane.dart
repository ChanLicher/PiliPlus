import 'dart:async' show Completer;
import 'dart:ui' show ImageFilter;

import 'package:PiliPlus/common/widgets/glass_menu_route.dart'
    show AnchoredPopoverScope;
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// 宽屏设置页三级面板控制器：
/// - 初始状态关闭（保持原双栏布局）
/// - 点击二级菜单项时从右侧滑入统一宽度的三级面板，同时挤压推动左侧一、二级菜单
/// - 所有三级菜单统一置顶对齐，短内容保持自身自然高度，长内容自动延展填满可用高度
/// - 非输入框类菜单通过 setLiveResult 实现修改即生效，无需确定/取消按钮
/// - 子页面类三级菜单自动包裹统一沉浸光感毛玻璃容器与透明顶栏
class SettingsThirdPaneController extends ChangeNotifier {
  WidgetBuilder? _builder;
  bool _isFullPage = false;
  int _version = 0;
  Completer<dynamic>? _completer;
  RouteSettings? _routeSettings;
  bool _hasLiveResult = false;
  dynamic _liveResult;
  String? _sourceItemTitle;

  bool get isOpen => _builder != null;
  String? get sourceItemTitle => _sourceItemTitle;

  void setSourceItemTitle(String? title) {
    _sourceItemTitle = title?.trim();
  }

  /// 若三级菜单标题与触发它的二级菜单名称一致，则隐藏三级重复标题
  bool matchesSourceTitle(String? candidate) {
    final src = _sourceItemTitle?.trim();
    final dst = candidate?.trim();
    if (src == null || src.isEmpty || dst == null || dst.isEmpty) {
      return false;
    }
    return src == dst;
  }

  /// 二级菜单项当前是否处于三级展开激活态
  bool isActiveTitle(String? candidate) =>
      isOpen && matchesSourceTitle(candidate);
  WidgetBuilder? get builder => _builder;
  bool get isFullPage => _isFullPage;
  int get version => _version;
  RouteSettings? get routeSettings => _routeSettings;

  /// 记录非输入框类三级菜单的实时修改值，关闭或切换时自动回传生效
  void setLiveResult(dynamic value) {
    _hasLiveResult = true;
    _liveResult = value;
  }

  Future<T?> openPopover<T>({
    required WidgetBuilder builder,
    double? anchorGlobalY,
    String? title,
  }) {
    _completePending(_hasLiveResult ? _liveResult : null);
    final completer = Completer<T?>();
    _completer = completer;
    _builder = builder;
    _isFullPage = false;
    _hasLiveResult = false;
    _liveResult = null;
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
    _completePending(_hasLiveResult ? _liveResult : null);
    final completer = Completer<T?>();
    _completer = completer;
    _builder = builder;
    _isFullPage = true;
    _hasLiveResult = false;
    _liveResult = null;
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
    final resolved = result ?? (_hasLiveResult ? _liveResult : null);
    _hasLiveResult = false;
    _liveResult = null;
    _completePending(resolved);
    _builder = null;
    _sourceItemTitle = null;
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
    _completePending(_hasLiveResult ? _liveResult : null);
    super.dispose();
  }
}

class SettingsThirdPaneScope extends InheritedWidget {
  const SettingsThirdPaneScope({
    super.key,
    required this.controller,
    this.activeTitle,
    this.portraitSecondIconOnly = false,
    required super.child,
  });

  final SettingsThirdPaneController controller;
  final String? activeTitle;
  final bool portraitSecondIconOnly;

  static SettingsThirdPaneController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<SettingsThirdPaneScope>()
        ?.controller;
  }

  static bool isSecondIconOnly(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<SettingsThirdPaneScope>()
            ?.portraitSecondIconOnly ??
        false;
  }

  @override
  bool updateShouldNotify(SettingsThirdPaneScope oldWidget) =>
      controller != oldWidget.controller ||
      activeTitle != oldWidget.activeTitle ||
      portraitSecondIconOnly != oldWidget.portraitSecondIconOnly;
}

/// 三级面板容器：
/// - 统一置顶（top = 12），弹窗类按内容自然高度伸展（最长填满整栏高度），子页面自动套用沉浸光感毛玻璃容器与透明顶栏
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

    return MediaQuery.removePadding(
      context: context,
      removeTop: true,
      child: Navigator(
      key: ValueKey('settings_third_nav_${controller.version}'),
      observers: [_ThirdPanePopObserver(controller)],
      onGenerateRoute: (_) => PageRouteBuilder<dynamic>(
        opaque: false,
        settings: controller.routeSettings,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (navCtx, _, _) {
          if (controller.isFullPage) {
            final theme = Theme.of(navCtx);
            final isDark = theme.brightness == Brightness.dark;
            const radius = BorderRadius.all(Radius.circular(22));
            return Padding(
              padding: const EdgeInsets.all(12),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.40 : 0.12,
                      ),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: radius,
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF1C1D21).withValues(alpha: 0.86)
                            : Colors.white.withValues(alpha: 0.88),
                        borderRadius: radius,
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.12)
                              : Colors.white.withValues(alpha: 0.94),
                          width: 0.85,
                        ),
                      ),
                      child: Theme(
                        data: theme.copyWith(
                          scaffoldBackgroundColor: Colors.transparent,
                          canvasColor: Colors.transparent,
                          appBarTheme: theme.appBarTheme.copyWith(
                            backgroundColor: Colors.transparent,
                            surfaceTintColor: Colors.transparent,
                            elevation: 0,
                            scrolledUnderElevation: 0,
                          ),
                        ),
                        child: Builder(builder: builder),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }

          final cardWidth = (paneWidth - 24).clamp(240.0, paneWidth);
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
                  cardWidth: cardWidth,
                ),
                child: AnchoredPopoverScope(
                  child: Builder(builder: builder),
                ),
              ),
            ],
          );
        },
      ),
      ),
    );
  }
}

class _ThirdPanePopoverLayoutDelegate extends SingleChildLayoutDelegate {
  _ThirdPanePopoverLayoutDelegate({required this.cardWidth});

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
    return Offset(x, 12.0);
  }

  @override
  bool shouldRelayout(_ThirdPanePopoverLayoutDelegate oldDelegate) {
    return cardWidth != oldDelegate.cardWidth;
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
