import 'package:PiliPlus/common/widgets/glass_icon_button.dart';
import 'dart:ui' show ImageFilter;

import 'package:PiliPlus/common/widgets/appbar/appbar.dart';
import 'package:PiliPlus/common/widgets/flutter/pop_scope.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/gesture/horizontal_drag_gesture_recognizer.dart';
import 'package:PiliPlus/common/widgets/keep_alive_wrapper.dart';
import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models_new/history/list.dart';
import 'package:PiliPlus/pages/history/base_controller.dart';
import 'package:PiliPlus/pages/history/controller.dart';
import 'package:PiliPlus/pages/history/widgets/item.dart';
import 'package:PiliPlus/utils/extension/scroll_controller_ext.dart';
import 'package:PiliPlus/utils/grid.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key, this.type});

  final String? type;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage>
    with AutomaticKeepAliveClientMixin, GridMixin {
  late final HistoryController _historyController;
  final GlobalKey _moreBtnKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _historyController = Get.put(
      HistoryController(widget.type),
      tag: widget.type ?? 'all',
    );
  }

  HistoryController currCtr([int? index]) {
    try {
      index ??= _historyController.tabController!.index;
      if (index != 0) {
        return Get.find<HistoryController>(
          tag: _historyController.tabs[index - 1].type,
        );
      }
    } catch (_) {}
    return _historyController;
  }

  @override
  void dispose() {
    Get.delete<HistoryBaseController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final padding = MediaQuery.viewPaddingOf(context);
    Widget child = refreshIndicator(
      onRefresh: _historyController.onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        controller: _historyController.scrollController,
        slivers: [
          SliverPadding(
            padding: EdgeInsets.only(
              top: 7,
              bottom: padding.bottom + 100,
            ),
            sliver: Obx(
              () => _buildBody(_historyController.loadingState.value),
            ),
          ),
        ],
      ),
    );
    if (widget.type != null) {
      return child;
    }
    return Obx(
      () {
        final enableMultiSelect =
            _historyController.baseCtr.enableMultiSelect.value;
        return popScope(
          canPop: !enableMultiSelect,
          onPopInvokedWithResult: (didPop, result) {
            if (enableMultiSelect) {
              currCtr().handleSelect();
            }
          },
          child: Builder(
            builder: (context) {
              final theme = Theme.of(context);
              final isDark = theme.brightness == Brightness.dark;
              final pageBg = isDark
                  ? const Color(0xFF0E0E10)
                  : const Color(0xFFF5F6F8);
              return SimpleScaffold(
                appBar: MultiSelectAppBarWidget(
                  visible: enableMultiSelect,
                  ctr: currCtr(),
                  child: _buildAppBar,
                ),
                body: ColoredBox(
                  color: pageBg,
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: padding.left,
                      right: padding.right,
                    ),
                    child: Obx(() {
                      final tabs = _historyController.tabs;
                      if (tabs.isEmpty) {
                        return child;
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.06)
                                    : Colors.white.withValues(alpha: 0.86),
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(16),
                                ),
                                border: Border.all(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.11)
                                      : Colors.white.withValues(alpha: 0.95),
                                  width: 0.85,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(3),
                                child: SizedBox(
                                  height: 36,
                                  child: TabBar(
                                    isScrollable: true,
                                    tabAlignment: TabAlignment.start,
                                    dividerHeight: 0,
                                    indicatorSize: TabBarIndicatorSize.tab,
                                    splashBorderRadius: const BorderRadius.all(
                                      Radius.circular(13),
                                    ),
                                    indicator: BoxDecoration(
                                      color: theme.colorScheme.primary
                                          .withValues(
                                            alpha: isDark ? 0.22 : 0.12,
                                          ),
                                      borderRadius: const BorderRadius.all(
                                        Radius.circular(13),
                                      ),
                                    ),
                                    labelColor: theme.colorScheme.primary,
                                    unselectedLabelColor:
                                        theme.colorScheme.onSurfaceVariant,
                                    labelStyle: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    unselectedLabelStyle: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w400,
                                    ),
                                    controller: _historyController.tabController,
                                    onTap: (index) {
                                      if (!_historyController
                                          .tabController!
                                          .indexIsChanging) {
                                        currCtr().scrollController.animToTop();
                                      } else {
                                        if (enableMultiSelect) {
                                          currCtr(
                                            _historyController
                                                .tabController!
                                                .previousIndex,
                                          ).handleSelect();
                                        }
                                      }
                                    },
                                    tabs: [
                                      const Tab(text: '全部'),
                                      ...tabs.map(
                                        (item) => Tab(text: item.name),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: TabBarView(
                              physics: enableMultiSelect
                                  ? const NeverScrollableScrollPhysics()
                                  : tabBarScrollPhysics,
                              controller: _historyController.tabController,
                              horizontalDragGestureRecognizer:
                                  CustomHorizontalDragGestureRecognizer.new,
                              children: [
                                KeepAliveWrapper(child: child),
                                ...tabs.map(
                                  (item) => HistoryPage(type: item.type),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showHistoryMoreMenu(BuildContext context) {
    final box = _moreBtnKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final overlay = Overlay.of(context, rootOverlay: true);
    final media = MediaQuery.of(context);
    final pos = box.localToGlobal(Offset.zero);
    final size = box.size;
    const menuWidth = 160.0;
    final left = (pos.dx + size.width - menuWidth).clamp(
      12.0,
      media.size.width - menuWidth - 12.0,
    );
    final top = pos.dy + size.height + 6;
    late OverlayEntry entry;
    void dismiss() {
      if (entry.mounted) entry.remove();
    }

    final items = <({String label, VoidCallback onTap})>[
      (
        label: !_historyController.baseCtr.pauseStatus.value
            ? '暂停观看记录'
            : '恢复观看记录',
        onTap: () => _historyController.baseCtr.onPauseHistory(context),
      ),
      (
        label: '清空观看记录',
        onTap: () => _historyController.baseCtr.onClearHistory(
          context,
          () {
            _historyController.loadingState.value = const Success(null);
            if (_historyController.tabController != null) {
              for (final item in _historyController.tabs) {
                try {
                  Get.find<HistoryController>(
                    tag: item.type,
                  ).loadingState.value = const Success(
                    null,
                  );
                } catch (_) {}
              }
            }
          },
        ),
      ),
      (
        label: '删除已看记录',
        onTap: currCtr().onDelViewedHistory,
      ),
    ];

    entry = OverlayEntry(
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        const radius = BorderRadius.all(Radius.circular(16));
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: dismiss,
                onSecondaryTap: dismiss,
                child: const SizedBox.expand(),
              ),
            ),
            Positioned(
              left: left,
              top: top,
              width: menuWidth,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.42 : 0.14,
                      ),
                      blurRadius: 22,
                      offset: const Offset(0, 8),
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
                            ? const Color(0xCC1E1F24)
                            : Colors.white.withValues(alpha: 0.88),
                        borderRadius: radius,
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.14)
                              : Colors.white.withValues(alpha: 0.95),
                          width: 0.9,
                        ),
                      ),
                      child: Material(
                        type: MaterialType.transparency,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final item in items)
                                InkWell(
                                  onTap: () {
                                    dismiss();
                                    item.onTap();
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        item.label,
                                        style: const TextStyle(fontSize: 13.5),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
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
      },
    );
    overlay.insert(entry);
  }

  AppBar get _buildAppBar {
    final btnStyle = IconButton.styleFrom(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    );
    return AppBar(
      title: const Text('观看记录'),
      bottom: _buildPauseTip,
      actions: [
        GlassAppBarButton(
          icon: Icons.search_rounded,
          iconSize: 19,
          onPressed: () => Get.toNamed('/historySearch'),
        ),
        GlassAppBarButton(
          key: _moreBtnKey,
          icon: Icons.more_vert_rounded,
          iconSize: 19,
          onPressed: () => _showHistoryMoreMenu(context),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildBody(LoadingState<List<HistoryItemModel>?> loadingState) {
    return switch (loadingState) {
      Loading() => gridSkeleton,
      Success(:final response) =>
        response != null && response.isNotEmpty
            ? SliverGrid.builder(
                gridDelegate: gridDelegate,
                itemBuilder: (context, index) {
                  if (index == response.length - 1) {
                    _historyController.onLoadMore();
                  }
                  final item = response[index];
                  return HistoryItem(
                    item: item,
                    ctr: _historyController,
                    onDelete: (kid, business) =>
                        _historyController.delHistory(item),
                  );
                },
                itemCount: response.length,
              )
            : HttpError(onReload: _historyController.onReload),
      Error(:final errMsg) => HttpError(
        errMsg: errMsg,
        onReload: _historyController.onReload,
      ),
    };
  }

  PreferredSizeWidget? get _buildPauseTip {
    if (_historyController.baseCtr.pauseStatus.value) {
      final theme = Theme.of(context).colorScheme;
      return PreferredSize(
        preferredSize: const Size.fromHeight(38),
        child: Container(
          height: 38,
          color: theme.secondaryContainer.withValues(alpha: 0.8),
          padding: const EdgeInsets.only(left: 16, right: 6),
          child: Row(
            children: [
              Expanded(
                child: Text.rich(
                  strutStyle: const StrutStyle(height: 1, leading: 0),
                  style: TextStyle(
                    height: 1,
                    color: theme.onSecondaryContainer,
                  ),
                  TextSpan(
                    children: [
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Icon(
                          Icons.info_outline,
                          size: 18,
                          color: theme.onSecondaryContainer,
                        ),
                      ),
                      const TextSpan(text: ' 历史记录功能已关闭'),
                    ],
                  ),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _historyController.baseCtr.onPauseHistory(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 10,
                  ),
                  child: Text(
                    '点击开启',
                    strutStyle: const StrutStyle(height: 1, leading: 0),
                    style: TextStyle(height: 1, color: theme.primary),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return null;
  }

  @override
  bool get wantKeepAlive => widget.type != null;
}
