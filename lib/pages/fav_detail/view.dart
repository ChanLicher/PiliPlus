import 'dart:ui' show ImageFilter;

import 'package:PiliPlus/common/widgets/button/icon_button.dart';
import 'package:PiliPlus/common/widgets/dialog/dialog.dart';
import 'package:PiliPlus/common/widgets/flutter/pop_scope.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/http/fav.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models/common/fav_order_type.dart';
import 'package:PiliPlus/models_new/fav/fav_detail/data.dart';
import 'package:PiliPlus/models_new/fav/fav_detail/media.dart';
import 'package:PiliPlus/models_new/fav/fav_folder/list.dart';
import 'package:PiliPlus/pages/common/page_order/page_order_btn_mixin.dart';
import 'package:PiliPlus/pages/dynamics_repost/view.dart';
import 'package:PiliPlus/pages/fav_detail/controller.dart';
import 'package:PiliPlus/pages/fav_detail/widget/fav_video_card.dart';
import 'package:PiliPlus/utils/bili_utils.dart';
import 'package:PiliPlus/utils/grid.dart';
import 'package:PiliPlus/utils/request_utils.dart';
import 'package:PiliPlus/utils/share_utils.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class FavDetailPage extends StatefulWidget {
  const FavDetailPage({super.key});

  @override
  State<FavDetailPage> createState() => _FavDetailPageState();
}

class _FavDetailPageState extends State<FavDetailPage>
    with
        GridMixin,
        PageOrderBtnMixin<FavDetailPage, FavDetailData, FavDetailItemModel> {
  @override
  late final FavDetailController controller;
  late String mediaId;
  final GlobalKey _sortBtnKey = GlobalKey();
  final GlobalKey _moreBtnKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    mediaId = Get.parameters['mediaId']!;
    controller = Get.put(
      FavDetailController(),
      tag: Utils.makeHeroTag(mediaId),
    );
  }

  late EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    padding = MediaQuery.viewPaddingOf(context);
    return Obx(
      () {
        final enableMultiSelect = controller.enableMultiSelect.value;
        return popScope(
          canPop: !enableMultiSelect,
          onPopInvokedWithResult: (didPop, result) {
            if (enableMultiSelect) {
              controller.handleSelect();
            }
          },
          child: Builder(
            builder: (context) {
              final isDark = theme.brightness == Brightness.dark;
              final pageBg = isDark
                  ? const Color(0xFF0E0E10)
                  : const Color(0xFFF5F6F8);
              const fabRadius = BorderRadius.all(Radius.circular(20));
              return SimpleScaffold(
                fabSideLocked: true,
                fab: Padding(
                  padding: EdgeInsets.only(
                    right: kFloatingActionButtonMargin + padding.right,
                    bottom: kFloatingActionButtonMargin + padding.bottom,
                  ),
                  child: Obx(
                    () => controller.folderInfo.value.mediaCount > 0
                        ? AnimatedSlide(
                            offset: controller.isPlayAll.value
                                ? Offset.zero
                                : const Offset(0.75, 0),
                            duration: const Duration(milliseconds: 120),
                            child: GestureDetector(
                              onHorizontalDragDown: (details) =>
                                  controller.dx = details.localPosition.dx,
                              onHorizontalDragStart: (details) =>
                                  controller.setIsPlayAll(
                                    details.localPosition.dx < controller.dx,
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
                                    filter: ImageFilter.blur(
                                      sigmaX: 20,
                                      sigmaY: 20,
                                    ),
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? const Color(0xCC22242B)
                                            : Colors.white.withValues(
                                                alpha: 0.88,
                                              ),
                                        borderRadius: fabRadius,
                                        border: Border.all(
                                          color: isDark
                                              ? Colors.white.withValues(
                                                  alpha: 0.16,
                                                )
                                              : Colors.white.withValues(
                                                  alpha: 0.96,
                                                ),
                                          width: 0.9,
                                        ),
                                      ),
                                      child: Material(
                                        type: MaterialType.transparency,
                                        child: InkWell(
                                          borderRadius: fabRadius,
                                          onTap: () {
                                            if (controller.isPlayAll.value) {
                                              controller.toViewPlayAll();
                                            } else {
                                              controller.setIsPlayAll(true);
                                            }
                                          },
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
                                                  Icons.playlist_play_rounded,
                                                  size: 21,
                                                  color:
                                                      theme.colorScheme.primary,
                                                ),
                                                Text(
                                                  '播放全部',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                    color: theme
                                                        .colorScheme.onSurface,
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
                        : const SizedBox.shrink(),
                  ),
                ),
                body: ColoredBox(
                  color: pageBg,
                  child: refreshIndicator(
              onRefresh: controller.onRefresh,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                controller: controller.scrollController,
                slivers: [
                  _buildHeader(enableMultiSelect, theme),
                  SliverPadding(
                    padding: EdgeInsets.only(
                      left: padding.left,
                      right: padding.right,
                      bottom: padding.bottom + 100,
                    ),
                    sliver: Obx(
                      () => _buildBody(
                        enableMultiSelect,
                        theme,
                        controller.loadingState.value,
                      ),
                    ),
                  ),
                ],
              ),
            ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildHeader(bool enableMultiSelect, ThemeData theme) {
    return SliverAppBar.medium(
      leadingWidth: enableMultiSelect ? 125 : null,
      leading: enableMultiSelect
          ? Row(
              mainAxisSize: .min,
              children: [
                IconButton(
                  tooltip: '取消',
                  onPressed: controller.handleSelect,
                  icon: const Icon(Icons.close_outlined),
                ),
                Obx(
                  () {
                    return Text(
                      '已选: ${controller.checkedCount}',
                      style: const TextStyle(fontSize: 15),
                    );
                  },
                ),
              ],
            )
          : null,
      expandedHeight: kToolbarHeight + 127,
      pinned: true,
      title: enableMultiSelect
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.folderInfo.value.title,
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  '共${controller.folderInfo.value.mediaCount}条视频',
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
      actions: enableMultiSelect ? _selectActions(theme) : _actions(theme),
      flexibleSpace: _flexibleSpace(theme),
    );
  }

  void _showGlassMenu({
    required BuildContext context,
    required GlobalKey anchorKey,
    required List<
      ({String? label, bool selected, Color? color, VoidCallback? onTap})
    >
    items,
  }) {
    final box = anchorKey.currentContext?.findRenderObject() as RenderBox?;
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
        final t = Theme.of(ctx);
        final isDark = t.brightness == Brightness.dark;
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
                                if (item.label == null)
                                  Divider(
                                    height: 8,
                                    indent: 12,
                                    endIndent: 12,
                                    color:
                                        (isDark ? Colors.white : Colors.black)
                                            .withValues(alpha: 0.08),
                                  )
                                else
                                  InkWell(
                                    onTap: () {
                                      dismiss();
                                      item.onTap?.call();
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 10,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.label!,
                                              style: TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: item.selected
                                                    ? FontWeight.w600
                                                    : FontWeight.w400,
                                                color:
                                                    item.color ??
                                                    (item.selected
                                                        ? t.colorScheme.primary
                                                        : t
                                                              .colorScheme
                                                              .onSurface),
                                              ),
                                            ),
                                          ),
                                          if (item.selected)
                                            Icon(
                                              Icons.check_rounded,
                                              size: 16,
                                              color: t.colorScheme.primary,
                                            ),
                                        ],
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

  List<Widget> _actions(ThemeData theme) {
    final btnStyle = IconButton.styleFrom(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    );
    return [
      IconButton(
        style: btnStyle,
        onPressed: () {
          final folderInfo = controller.folderInfo.value;
          Get.toNamed(
            '/favSearch',
            arguments: {
              'type': 0,
              'mediaId': int.parse(mediaId),
              'title': folderInfo.title,
              'count': folderInfo.mediaCount,
              'isOwner': controller.isOwner,
            },
          );
        },
        icon: const Icon(Icons.search_outlined),
      ),
      Obx(() {
        final attr = controller.folderInfo.value.attr;
        return attr == -1 || !BiliUtils.isPublicFav(attr)
            ? const SizedBox.shrink()
            : IconButton(
                style: btnStyle,
                iconSize: 22,
                onPressed: () => ShareUtils.shareText(
                  'https://www.bilibili.com/medialist/detail/ml${controller.mediaId}',
                ),
                icon: const Icon(Icons.share),
              );
      }),
      pageOrderBtn,
      IconButton(
        key: _sortBtnKey,
        style: btnStyle,
        onPressed: () => _showGlassMenu(
          context: context,
          anchorKey: _sortBtnKey,
          items: FavOrderType.values
              .map(
                (e) => (
                  label: e.label,
                  selected: controller.order.value == e,
                  color: null,
                  onTap: () => controller
                    ..order.value = e
                    ..onReload(),
                ),
              )
              .toList(),
        ),
        icon: const Icon(Icons.sort),
      ),
      if (controller.account.isLogin)
        IconButton(
          key: _moreBtnKey,
          style: btnStyle,
          onPressed: () {
            final isOwner = controller.isOwner;
            final folderInfo = controller.folderInfo.value;
            _showGlassMenu(
              context: context,
              anchorKey: _moreBtnKey,
              items: [
                if (isOwner) ...[
                  (
                    label: '排序',
                    selected: false,
                    color: null,
                    onTap: controller.onSort,
                  ),
                  (
                    label: '编辑信息',
                    selected: false,
                    color: null,
                    onTap: () =>
                        Get.toNamed(
                          '/createFav',
                          parameters: {'mediaId': mediaId},
                        )?.then((res) {
                          if (res is FavFolderInfo) {
                            controller.folderInfo.value = res;
                          }
                        }),
                  ),
                ] else
                  (
                    label: '${folderInfo.favState == 1 ? '取消' : ''}收藏',
                    selected: false,
                    color: null,
                    onTap: () => controller.onFav(folderInfo.favState == 1),
                  ),
                if (BiliUtils.isPublicFav(folderInfo.attr))
                  (
                    label: '分享至动态',
                    selected: false,
                    color: null,
                    onTap: () => showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      useSafeArea: true,
                      builder: (context) => RepostPanel(
                        rid: controller.mediaId,
                        dynType: 4300,
                        pic: folderInfo.cover,
                        title: folderInfo.title,
                        uname: folderInfo.upper?.name,
                      ),
                    ),
                  ),
                if (isOwner) ...[
                  (
                    label: '清除失效内容',
                    selected: false,
                    color: null,
                    onTap: controller.cleanFav,
                  ),
                  if (!BiliUtils.isDefaultFav(folderInfo.attr)) ...[
                    (label: null, selected: false, color: null, onTap: null),
                    (
                      label: '删除',
                      selected: false,
                      color: theme.colorScheme.error,
                      onTap: () => showConfirmDialog(
                        context: context,
                        title: const Text('确定删除该收藏夹?'),
                        onConfirm: () =>
                            FavHttp.deleteFolder(mediaIds: mediaId).then((res) {
                              if (res.isSuccess) {
                                SmartDialog.showToast('删除成功');
                                Get.back(result: true);
                              } else {
                                res.toast();
                              }
                            }),
                      ),
                    ),
                  ],
                ],
              ],
            );
          },
          icon: const Icon(Icons.more_vert),
        ),
      const SizedBox(width: 8),
    ];
  }

  List<Widget> _selectActions(ThemeData theme) {
    final btnStyle = TextButton.styleFrom(visualDensity: .compact);
    final textStyle = TextStyle(color: theme.colorScheme.onSurfaceVariant);
    return [
      TextButton(
        style: btnStyle,
        onPressed: () => controller.handleSelect(checked: true),
        child: const Text('全选'),
      ),
      TextButton(
        style: btnStyle,
        onPressed: () => RequestUtils.onCopyOrMove<FavDetailItemModel>(
          context: context,
          isCopy: true,
          ctr: controller,
          mediaId: controller.mediaId,
          mid: controller.account.mid,
        ),
        child: Text('复制', style: textStyle),
      ),
      TextButton(
        style: btnStyle,
        onPressed: () => RequestUtils.onCopyOrMove<FavDetailItemModel>(
          context: context,
          isCopy: false,
          ctr: controller,
          mediaId: controller.mediaId,
          mid: controller.account.mid,
        ),
        child: Text('移动', style: textStyle),
      ),
      TextButton(
        style: btnStyle,
        onPressed: controller.onRemove,
        child: Text(
          '删除',
          style: TextStyle(color: theme.colorScheme.error),
        ),
      ),
      const SizedBox(width: 10),
    ];
  }

  Widget _flexibleSpace(ThemeData theme) {
    final style = TextStyle(
      height: 1,
      fontSize: 12.5,
      color: theme.colorScheme.outline,
    );
    return FlexibleSpaceBar(
      background: Padding(
        padding: EdgeInsets.only(
          top: kToolbarHeight + padding.top + 10,
          left: 12 + padding.left,
          right: 12,
          bottom: 7,
        ),
        child: SizedBox(
          height: 110,
          child: Obx(
            () {
              final folderInfo = controller.folderInfo.value;
              return Row(
                spacing: 12,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Hero(
                        tag: controller.heroTag,
                        child: NetworkImgLayer(
                          width: 176,
                          height: 110,
                          src: folderInfo.cover,
                        ),
                      ),
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Obx(() {
                          if (controller.isOwner ||
                              controller.loadingState.value is! Success) {
                            return const SizedBox.shrink();
                          }
                          bool isFav = folderInfo.favState == 1;
                          return iconButton(
                            size: 28,
                            iconSize: 18,
                            tooltip: '${isFav ? '取消' : ''}收藏',
                            onPressed: () => controller.onFav(isFav),
                            icon: isFav
                                ? const Icon(Icons.favorite)
                                : const Icon(Icons.favorite_border),
                            bgColor: isFav
                                ? theme.colorScheme.secondaryContainer
                                : theme.colorScheme.onInverseSurface,
                            iconColor: isFav
                                ? theme.colorScheme.onSecondaryContainer
                                : theme.colorScheme.onSurfaceVariant,
                          );
                        }),
                      ),
                    ],
                  ),
                  if (folderInfo.title.isNotEmpty)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              folderInfo.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: theme.textTheme.titleMedium!.fontSize,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Get.toNamed(
                              '/member?mid=${folderInfo.upper!.mid}',
                            ),
                            child: Text(
                              folderInfo.upper!.name!,
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (folderInfo.intro?.isNotEmpty == true) ...[
                            Text(
                              folderInfo.intro!,
                              style: style,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                          ],
                          Text(
                            '共${folderInfo.mediaCount}条视频 · '
                            '${BiliUtils.isPublicFavText(folderInfo.attr)}',
                            style: style,
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    bool enableMultiSelect,
    ThemeData theme,
    LoadingState<List<FavDetailItemModel>?> loadingState,
  ) {
    return switch (loadingState) {
      Loading() => gridSkeleton,
      Success(:final response) =>
        response != null && response.isNotEmpty
            ? SliverGrid.builder(
                gridDelegate: gridDelegate,
                itemBuilder: (context, index) {
                  if (index == response.length) {
                    controller.onLoadMore();
                    return Container(
                      height: 60,
                      alignment: Alignment.center,
                      child: Text(
                        controller.isEnd ? '没有更多了' : '加载中...',
                        style: TextStyle(
                          color: theme.colorScheme.outline,
                          fontSize: 13,
                        ),
                      ),
                    );
                  }
                  FavDetailItemModel item = response[index];
                  return FavVideoCardH(
                    item: item,
                    index: index,
                    ctr: controller,
                  );
                },
                itemCount: response.length + 1,
              )
            : HttpError(onReload: controller.onReload),
      Error(:final errMsg) => HttpError(
        errMsg: errMsg,
        onReload: controller.onReload,
      ),
    };
  }
}
