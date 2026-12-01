import 'dart:ui';

import 'package:PiliPlus/common/widgets/hover_guard.dart';
import 'package:PiliPlus/pages/setting/settings_third_pane.dart';
import 'package:material_ui/material_ui.dart';

/// 透明浮层菜单路由：
/// - 走根导航器路由栈，系统返回/手势返回或页面跳转时自动关闭，绝不残留
class GlassMenuRoute<T> extends PopupRoute<T> {
  GlassMenuRoute({
    required this.pageBuilder,
    Duration transitionDuration = Duration.zero,
    Duration reverseTransitionDuration = Duration.zero,
  }) : _transitionDuration = transitionDuration,
       _reverseTransitionDuration = reverseTransitionDuration;

  static final List<GlassMenuRoute<dynamic>> _activeRoutes =
      <GlassMenuRoute<dynamic>>[];

  /// 立即关闭当前活跃的浮层菜单（切 Tab / 跳页 / 原生顶底栏点击时调用，彻底杜绝菜单残留）
  static void dismissActive() {
    final routes = List<GlassMenuRoute<dynamic>>.of(_activeRoutes);
    _activeRoutes.clear();
    for (final route in routes.reversed) {
      if (route.isActive) {
        route.navigator?.removeRoute(route);
      }
    }
  }

  final Widget Function(
    BuildContext context,
    VoidCallback closeRoute,
    Animation<double> animation,
  ) pageBuilder;
  final Duration _transitionDuration;
  final Duration _reverseTransitionDuration;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => false;

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration => _transitionDuration;

  @override
  Duration get reverseTransitionDuration => _reverseTransitionDuration;

  @override
  void dispose() {
    _activeRoutes.remove(this);
    HoverGuard.parkCursor();
    super.dispose();
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    bool closed = false;
    void closeRoute() {
      if (closed) return;
      closed = true;
      if (_reverseTransitionDuration > Duration.zero && isCurrent) {
        navigator?.maybePop();
      } else {
        _activeRoutes.remove(this);
        if (isActive) {
          navigator?.removeRoute(this);
        }
      }
    }

    return pageBuilder(context, closeRoute, animation);
  }
}

Future<T?> showGlassMenuRoute<T>({
  required BuildContext context,
  required Widget Function(BuildContext context, VoidCallback closeRoute)
      builder,
  bool replaceActive = true,
}) {
  if (replaceActive) {
    GlassMenuRoute.dismissActive();
  }
  final route = GlassMenuRoute<T>(
    pageBuilder: (ctx, closeRoute, _) => builder(ctx, closeRoute),
  );
  GlassMenuRoute._activeRoutes.add(route);
  return Navigator.of(context, rootNavigator: true).push<T>(route);
}

class AnchoredPopoverScope extends InheritedWidget {
  const AnchoredPopoverScope({super.key, required super.child});

  static bool isAnchored(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<AnchoredPopoverScope>() !=
        null;
  }

  @override
  bool updateShouldNotify(covariant AnchoredPopoverScope oldWidget) => false;
}

/// 在触发控件（设置项）旁就近弹出的沉浸光感锚点浮层（支持选项、滑块与输入框，自动避让键盘）
Future<T?> showAnchoredGlassPopover<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool replaceActive = true,
  bool openToLeft = false,
  double minWidth = 260,
  double maxWidth = 360,
}) {
  if (!openToLeft) {
    final thirdPane = SettingsThirdPaneScope.maybeOf(context);
    if (thirdPane != null) {
      final anchorBox = context.findRenderObject() as RenderBox?;
      final double? anchorY = anchorBox != null && anchorBox.hasSize
          ? anchorBox.localToGlobal(Offset.zero).dy
          : null;
      return thirdPane.openPopover<T>(
        builder: builder,
        anchorGlobalY: anchorY,
      );
    }
  }
  final box = context.findRenderObject() as RenderBox?;
  if (box == null || !box.hasSize) {
    return showDialog<T>(context: context, builder: builder);
  }
  final topLeft = box.localToGlobal(Offset.zero);
  final rawRect = topLeft & box.size;
  final anchorRect = openToLeft
      ? rawRect
      : Rect.fromLTWH(
          rawRect.left + 16,
          rawRect.top,
          (rawRect.width - 32).clamp(0.0, rawRect.width),
          rawRect.height,
        );
  if (replaceActive) {
    GlassMenuRoute.dismissActive();
  }
  final route = GlassMenuRoute<T>(
    transitionDuration: openToLeft
        ? const Duration(milliseconds: 280)
        : Duration.zero,
    reverseTransitionDuration: openToLeft
        ? const Duration(milliseconds: 220)
        : Duration.zero,
    pageBuilder: (ctx, closeRoute, animation) {
      final media = MediaQuery.of(ctx);
      final bottomInset = media.viewInsets.bottom;
      final usableHeight = media.size.height - bottomInset;
      final openAbove =
          anchorRect.bottom + 260 > usableHeight - media.padding.bottom &&
          anchorRect.top > usableHeight * 0.38;
      Widget content = AnchoredPopoverScope(
        child: MediaQuery.removeViewInsets(
          removeBottom: true,
          context: ctx,
          child: Builder(builder: builder),
        ),
      );
      if (openToLeft) {
        final slideCurve = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        final fadeCurve = CurvedAnimation(
          parent: animation,
          curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
          reverseCurve: const Interval(0.45, 1.0, curve: Curves.easeIn),
        );
        content = ClipRect(
          child: FadeTransition(
            opacity: fadeCurve,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1.0, 0.0),
                end: Offset.zero,
              ).animate(slideCurve),
              child: content,
            ),
          ),
        );
      }
      return AnimatedPadding(
        padding: EdgeInsets.only(bottom: bottomInset),
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: barrierDismissible ? closeRoute : null,
                onSecondaryTap: barrierDismissible ? closeRoute : null,
                child: const SizedBox.expand(),
              ),
            ),
            CustomSingleChildLayout(
              delegate: _GlassActionMenuPositionDelegate(
                anchorRect: anchorRect,
                safePadding: media.padding,
                openAbove: openAbove,
                alignRight: false,
                openToLeft: openToLeft,
                minWidth: minWidth,
                maxWidth: maxWidth,
              ),
              child: content,
            ),
          ],
        ),
      );
    },
  );
  GlassMenuRoute._activeRoutes.add(route);
  return Navigator.of(context, rootNavigator: true).push<T>(route);
}

class GlassActionMenuItem {
  const GlassActionMenuItem({
    required this.label,
    required this.onTap,
    this.icon,
    this.selected = false,
    this.color,
  });

  final String label;
  final VoidCallback onTap;
  final Widget? icon;
  final bool selected;
  final Color? color;
}

/// 对标首页视频卡片三点菜单（video_popup_menu.dart）的通用沉浸光感浮层菜单
Future<void> showGlassActionMenu({
  required BuildContext context,
  required List<GlassActionMenuItem> items,
  bool replaceActive = true,
  double minWidth = 152,
  double maxWidth = 248,
}) {
  if (items.isEmpty) return Future.value();
  final button = context.findRenderObject() as RenderBox?;
  if (button == null || !button.hasSize) return Future.value();
  final topLeft = button.localToGlobal(Offset.zero);
  final anchorRect = topLeft & button.size;
  return showGlassMenuRoute<void>(
    context: context,
    replaceActive: replaceActive,
    builder: (ctx, closeRoute) => _GlassActionMenuSurface(
      anchorRect: anchorRect,
      items: items,
      minWidth: minWidth,
      maxWidth: maxWidth,
      onClose: closeRoute,
    ),
  );
}

class _GlassActionMenuSurface extends StatelessWidget {
  const _GlassActionMenuSurface({
    required this.anchorRect,
    required this.items,
    required this.minWidth,
    required this.maxWidth,
    required this.onClose,
  });

  final Rect anchorRect;
  final List<GlassActionMenuItem> items;
  final double minWidth;
  final double maxWidth;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final media = MediaQuery.of(context);
    final openAbove =
        anchorRect.bottom + 200 > media.size.height - media.padding.bottom &&
        anchorRect.top > media.size.height * 0.4;
    final alignRight = anchorRect.center.dx > media.size.width * 0.5;
    const outerRadius = BorderRadius.all(Radius.circular(18));
    const itemRadius = BorderRadius.all(Radius.circular(11));

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onClose,
            onSecondaryTap: onClose,
            child: const SizedBox.expand(),
          ),
        ),
        CustomSingleChildLayout(
          delegate: _GlassActionMenuPositionDelegate(
            anchorRect: anchorRect,
            safePadding: media.padding,
            openAbove: openAbove,
            alignRight: alignRight,
            minWidth: minWidth,
            maxWidth: maxWidth,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: outerRadius,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.14),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: outerRadius,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF1D1E22).withValues(alpha: 0.84)
                        : Colors.white.withValues(alpha: 0.88),
                    borderRadius: outerRadius,
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.14)
                          : Colors.white.withValues(alpha: 0.94),
                      width: 0.9,
                    ),
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: minWidth,
                      maxWidth: maxWidth,
                    ),
                    child: IntrinsicWidth(
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: items.map((item) {
                            final fg =
                                item.color ??
                                (item.selected
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurface);
                            return Material(
                              type: MaterialType.transparency,
                              borderRadius: itemRadius,
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                borderRadius: itemRadius,
                                hoverColor:
                                    (isDark ? Colors.white : Colors.black)
                                        .withValues(alpha: 0.08),
                                splashColor:
                                    (isDark ? Colors.white : Colors.black)
                                        .withValues(alpha: 0.12),
                                onTap: () {
                                  onClose();
                                  item.onTap();
                                },
                                child: Container(
                                  height: 38,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  decoration: item.selected
                                      ? BoxDecoration(
                                          color: theme.colorScheme.primary
                                              .withValues(
                                                alpha: isDark ? 0.22 : 0.12,
                                              ),
                                          borderRadius: itemRadius,
                                        )
                                      : null,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (item.icon != null) ...[
                                        IconTheme(
                                          data: IconThemeData(
                                            size: 16,
                                            color: fg.withValues(alpha: 0.85),
                                          ),
                                          child: item.icon!,
                                        ),
                                        const SizedBox(width: 9),
                                      ],
                                      Flexible(
                                        child: Text(
                                          item.label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: item.selected
                                                ? FontWeight.w600
                                                : FontWeight.w500,
                                            color: fg,
                                          ),
                                        ),
                                      ),
                                      if (item.selected) ...[
                                        const SizedBox(width: 8),
                                        Icon(
                                          Icons.check_rounded,
                                          size: 16,
                                          color: theme.colorScheme.primary,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GlassActionMenuPositionDelegate extends SingleChildLayoutDelegate {
  _GlassActionMenuPositionDelegate({
    required this.anchorRect,
    required this.safePadding,
    required this.openAbove,
    required this.alignRight,
    this.openToLeft = false,
    required this.minWidth,
    required this.maxWidth,
  });

  final Rect anchorRect;
  final EdgeInsets safePadding;
  final bool openAbove;
  final bool alignRight;
  final bool openToLeft;
  final double minWidth;
  final double maxWidth;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final mw = (constraints.maxWidth - 20).clamp(minWidth, maxWidth);
    final mh =
        (constraints.maxHeight - safePadding.top - safePadding.bottom - 20)
            .clamp(80.0, constraints.maxHeight);
    return BoxConstraints.loose(Size(mw, mh));
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    const double edgeMargin = 10.0;
    double x = openToLeft
        ? anchorRect.left - childSize.width - 10.0
        : (alignRight
              ? anchorRect.right - childSize.width
              : anchorRect.left);
    x = x.clamp(
      safePadding.left + edgeMargin,
      (size.width - safePadding.right - childSize.width - edgeMargin).clamp(
        safePadding.left + edgeMargin,
        size.width,
      ),
    );
    double y = openToLeft
        ? anchorRect.top
        : (openAbove
              ? anchorRect.top - childSize.height - 6
              : anchorRect.bottom + 6);
    y = y.clamp(
      safePadding.top + edgeMargin,
      (size.height - safePadding.bottom - childSize.height - edgeMargin).clamp(
        safePadding.top + edgeMargin,
        size.height,
      ),
    );
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_GlassActionMenuPositionDelegate oldDelegate) {
    return anchorRect != oldDelegate.anchorRect ||
        safePadding != oldDelegate.safePadding ||
        openAbove != oldDelegate.openAbove ||
        alignRight != oldDelegate.alignRight ||
        openToLeft != oldDelegate.openToLeft;
  }
}
