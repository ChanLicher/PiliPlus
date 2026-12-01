import 'dart:async' show Completer;

import 'package:PiliPlus/common/widgets/glass_menu_route.dart'
    show AnchoredPopoverScope;
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// 宽屏设置页三级面板控制器：
/// - 初始状态关闭（保持原两栏布局）
/// - 点击二级菜单项时从右侧滑入三级面板，同时挤压推动左侧一、二级菜单
/// - 内部托管独立嵌套 Navigator，使所有 SelectDialog / SliderDialog / 子页面
///   内的 Navigator.of(context).pop(result) 自动回传结果并平滑收回三级面板
class SettingsThirdPaneController extends ChangeNotifier {
  WidgetBuilder? _builder;
  String? _title;
  bool _isFullPage = false;
  int _version = 0;
  Completer<dynamic>? _completer;
  RouteSettings? _routeSettings;

  bool get isOpen => _builder != null;
  WidgetBuilder? get builder => _builder;
  String? get title => _title;
  bool get isFullPage => _isFullPage;
  int get version => _version;
  RouteSettings? get routeSettings => _routeSettings;

  Future<T?> openPopover<T>({
    required WidgetBuilder builder,
    String? title,
  }) {
    _completePending(null);
    final completer = Completer<T?>();
    _completer = completer;
    _builder = builder;
    _title = title;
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
    _title = title;
    _isFullPage = true;
    _routeSettings = routeSettings ?? const RouteSettings(name: '/settings_third_page');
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
    _title = null;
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

/// 三级面板容器：在独立嵌套 Navigator 中承载弹窗或子页面，拦截 pop 并通知外层收回
class SettingsThirdPaneHost extends StatelessWidget {
  const SettingsThirdPaneHost({
    super.key,
    required this.controller,
  });

  final SettingsThirdPaneController controller;

  @override
  Widget build(BuildContext context) {
    final builder = controller.builder;
    if (builder == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final pageBg = isDark ? const Color(0xFF121316) : const Color(0xFFF7F8FA);

    return ColoredBox(
      color: pageBg,
      child: Navigator(
        key: ValueKey('settings_third_nav_${controller.version}'),
        observers: [_ThirdPanePopObserver(controller)],
        onGenerateRoute: (_) => PageRouteBuilder<dynamic>(
          settings: controller.routeSettings,
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (navCtx, _, _) {
            if (controller.isFullPage) {
              return Column(
                children: [
                  _buildHeader(navCtx, isDark, controller.title ?? '详情设置'),
                  Expanded(
                    child: ClipRect(
                      child: Builder(builder: builder),
                    ),
                  ),
                ],
              );
            }
            return Column(
              children: [
                _buildHeader(navCtx, isDark, controller.title ?? '选项设置'),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: AnchoredPopoverScope(
                        child: Builder(builder: builder),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark, String title) {
    final theme = Theme.of(context);
    return Container(
      height: 48,
      padding: const EdgeInsets.only(left: 16, right: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: (isDark ? Colors.white : Colors.black).withValues(
              alpha: 0.07,
            ),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            tooltip: '关闭',
            icon: const Icon(Icons.close_rounded, size: 20),
            onPressed: controller.close,
          ),
        ],
      ),
    );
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
