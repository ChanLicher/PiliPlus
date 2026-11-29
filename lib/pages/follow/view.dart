import 'package:PiliPlus/common/widgets/glass_icon_button.dart';
import 'dart:ui' show ImageFilter;

import 'package:PiliPlus/common/widgets/dialog/dialog.dart';
import 'package:PiliPlus/common/widgets/dialog/simple_dialog_option.dart';
import 'package:PiliPlus/common/widgets/loading_widget/loading_widget.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/scroll_physics.dart' show tabBarView;
import 'package:PiliPlus/common/widgets/view_safe_area.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models/member/tags.dart';
import 'package:PiliPlus/pages/common/fab_mixin.dart';
import 'package:PiliPlus/pages/follow/child/child_controller.dart';
import 'package:PiliPlus/pages/follow/child/child_view.dart';
import 'package:PiliPlus/pages/follow/controller.dart';
import 'package:PiliPlus/pages/follow_tag_sort/view.dart';
import 'package:PiliPlus/utils/bili_utils.dart';
import 'package:PiliPlus/utils/parse_int.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/request_utils.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:flutter/services.dart' show LengthLimitingTextInputFormatter;
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class FollowPage extends StatefulWidget {
  const FollowPage({super.key});

  @override
  State<FollowPage> createState() => _FollowPageState();

  static void toFollowPage({dynamic mid, String? name}) {
    if (mid == null) return;
    Get.toNamed(
      '/follow',
      arguments: {
        'mid': safeToInt(mid),
        'name': name,
      },
    );
  }
}

class _FollowPageState extends State<FollowPage>
    with SingleTickerProviderStateMixin, BaseFabMixin, LazyFabMixin {
  final _tag = Utils.generateRandomString(8);
  final GlobalKey _moreBtnKey = GlobalKey();
  late final FollowController _followController;

  @override
  void initState() {
    super.initState();
    _followController = Get.put(FollowController(_tag), tag: _tag);
  }

  @override
  bool onNotification(UserScrollNotification notification) {
    if (notification.metrics.axisDirection == .down) {
      return super.onNotification(notification);
    }
    return false;
  }

  void _showFollowMoreMenu(BuildContext context) {
    final box = _moreBtnKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final overlay = Overlay.of(context, rootOverlay: true);
    final media = MediaQuery.of(context);
    final pos = box.localToGlobal(Offset.zero);
    final size = box.size;
    const menuWidth = 156.0;
    final left = (pos.dx + size.width - menuWidth).clamp(
      12.0,
      media.size.width - menuWidth - 12.0,
    );
    final top = pos.dy + size.height + 6;
    late OverlayEntry entry;
    void dismiss() {
      if (entry.mounted) entry.remove();
    }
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
                          child: InkWell(
                            onTap: () {
                              dismiss();
                              Get.toNamed('/blackListPage');
                            },
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              child: Row(
                                spacing: 10,
                                children: [
                                  Icon(Icons.block, size: 18),
                                  Text(
                                    '黑名单管理',
                                    style: TextStyle(fontSize: 13.5),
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
              ),
            ),
          ],
        );
      },
    );
    overlay.insert(entry);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final pageBg = isDark ? const Color(0xFF0E0E10) : const Color(0xFFF5F6F8);
    final padding = MediaQuery.viewPaddingOf(context);
    const fabRadius = BorderRadius.all(Radius.circular(20));
    return SimpleScaffold(
      appBar: _buildAppBar,
      body: ColoredBox(
        color: pageBg,
        child: _followController.isOwner
            ? fabAnimWrapper(
                child: Obx(
                  () => _buildBody(_followController.followState.value),
                ),
              )
            : _childPage(),
      ),
      fab: _followController.isOwner
          ? SlideTransition(
              position: fabAnimation,
              child: Padding(
                padding: .only(
                  right: kFloatingActionButtonMargin + padding.right,
                  bottom: kFloatingActionButtonMargin + padding.bottom,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: fabRadius,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.38 : 0.14,
                        ),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: fabRadius,
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xCC22242B)
                              : Colors.white.withValues(alpha: 0.88),
                          borderRadius: fabRadius,
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.16)
                                : Colors.white.withValues(alpha: 0.96),
                            width: 0.9,
                          ),
                        ),
                        child: Material(
                          type: MaterialType.transparency,
                          child: InkWell(
                            borderRadius: fabRadius,
                            onTap: _followController.toggleOrderType,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 6,
                                children: [
                                  Icon(
                                    Icons.format_list_bulleted,
                                    size: 19,
                                    color: theme.colorScheme.primary,
                                  ),
                                  Obx(
                                    () => Text(
                                      _followController.orderType.value.title,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: theme.colorScheme.onSurface,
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
              ),
            )
          : null,
    );
  }

  PreferredSizeWidget get _buildAppBar {
    final btnStyle = IconButton.styleFrom(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    );
    return AppBar(
      title: _followController.isOwner
          ? const Text('我的关注')
          : Obx(() {
              final name = _followController.name.value;
              if (name != null) return Text('$name的关注');
              return const SizedBox.shrink();
            }),
      actions: _followController.isOwner
          ? [
              GlassAppBarButton(
                icon: Icons.add_rounded,
                iconSize: 20,
                onPressed: () => RequestUtils.createFavTag(
                  context,
                  _followController.onCreateFavTag,
                ),
              ),
              GlassAppBarButton(
                icon: Icons.sort_rounded,
                iconSize: 19,
                onPressed: () {
                  if (_followController.followState.value is! Success) {
                    return;
                  }
                  Get.to(FollowTagSortPage(controller: _followController));
                },
              ),
              GlassAppBarButton(
                icon: Icons.search_rounded,
                iconSize: 19,
                onPressed: () => Get.toNamed(
                  '/followSearch',
                  arguments: {
                    'mid': _followController.mid,
                  },
                ),
              ),
              GlassAppBarButton(
                key: _moreBtnKey,
                icon: Icons.more_vert_rounded,
                iconSize: 19,
                onPressed: () => _showFollowMoreMenu(context),
              ),
              const SizedBox(width: 6),
            ]
          : null,
    );
  }

  Widget _childPage([MemberTagItemModel? item]) => FollowChildPage(
    tag: _tag,
    controller: _followController,
    mid: _followController.mid,
    tagid: item?.tagid,
  );

  Widget _buildBody(LoadingState loadingState) {
    return switch (loadingState) {
      Loading() => m3eLoading,
      Success() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ViewSafeArea(
            child: Builder(
              builder: (context) {
                final theme = Theme.of(context);
                final isDark = theme.brightness == Brightness.dark;
                return Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.white.withValues(alpha: 0.86),
                      borderRadius: const BorderRadius.all(Radius.circular(16)),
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
                            color: theme.colorScheme.primary.withValues(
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
                          controller: _followController.tabController,
              tabs: List.generate(_followController.tabs.length, (index) {
                return Obx(() {
                  final item = _followController.tabs[index];
                  int? count = item.count;
                  if (BiliUtils.isCustomFollowTag(item.tagid)) {
                    return GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onLongPress: () {
                        Feedback.forLongPress(context);
                        _onHandleTag(index, item);
                      },
                      onSecondaryTap: PlatformUtils.isMobile
                          ? null
                          : () => _onHandleTag(index, item),
                      child: Tab(
                        child: Row(
                          children: [
                            Text(
                              '${item.name}${count != null ? '($count)' : ''} ',
                            ),
                            const Icon(Icons.menu, size: 18),
                          ],
                        ),
                      ),
                    );
                  }
                  return Tab(
                    text: '${item.name}${count != null ? '($count)' : ''}',
                  );
                });
              }),
                          onTap: (value) {
                            if (!_followController
                                .tabController!
                                .indexIsChanging) {
                              final item = _followController.tabs[value];
                              try {
                                Get.find<FollowChildController>(
                                  tag: '$_tag${item.tagid}',
                                ).animateToTop();
                              } catch (_) {}
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: tabBarView(
              controller: _followController.tabController,
              children: _followController.tabs.map(_childPage).toList(),
            ),
          ),
        ],
      ),
      Error() => _childPage(),
    };
  }

  void _onHandleTag(int index, MemberTagItemModel item) {
    showDialog(
      context: context,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        const radius = BorderRadius.all(Radius.circular(22));
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 28,
            vertical: 24,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: isDark ? 0.42 : 0.14,
                    ),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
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
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 10,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          DialogOption(
                            onPressed: () {
                              Get.back();
                              String tagName = item.name!;
                              showConfirmDialog(
                                context: context,
                                title: const Text('编辑分组名称'),
                                content: TextFormField(
                                  autofocus: true,
                                  initialValue: tagName,
                                  onChanged: (value) => tagName = value,
                                  inputFormatters: [
                                    LengthLimitingTextInputFormatter(16),
                                  ],
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                                onConfirm: () {
                                  if (tagName.isNotEmpty) {
                                    _followController.onUpdateTag(
                                      item,
                                      tagName,
                                    );
                                  }
                                },
                              );
                            },
                            child: const Text(
                              '修改名称',
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                          DialogOption(
                            onPressed: () {
                              Get.back();
                              showConfirmDialog(
                                context: context,
                                title: const Text('删除分组'),
                                content: const Text('删除后，该分组下的用户依旧保留？'),
                                onConfirm: () => _followController.onDelTag(
                                  index,
                                  item.tagid!,
                                ),
                              );
                            },
                            child: const Text(
                              '删除分组',
                              style: TextStyle(fontSize: 14),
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
        );
      },
    );
  }
}
