import 'package:PiliPlus/common/widgets/luminous_glass_card.dart';
import 'package:PiliPlus/common/widgets/glass_icon_button.dart';
import 'dart:math';

import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/button/icon_button.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/progress_bar/segment_progress_bar.dart';
import 'package:PiliPlus/pages/common/slide/common_slide_page.dart';
import 'package:PiliPlus/pages/video/controller.dart';
import 'package:PiliPlus/plugin/pl_player/controller.dart';
import 'package:PiliPlus/utils/duration_utils.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/utils/scroll_offset_helper.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class ViewPointsPage extends CommonSlidePage {
  const ViewPointsPage({
    super.key,
    super.enableSlide,
    required this.videoDetailController,
    required this.plPlayerController,
  });

  final VideoDetailController videoDetailController;
  final PlPlayerController? plPlayerController;

  @override
  State<ViewPointsPage> createState() => _ViewPointsPageState();
}

class _ViewPointsPageState extends State<ViewPointsPage>
    with SingleTickerProviderStateMixin, CommonSlideMixin, ScrollOffsetMixin {
  VideoDetailController get videoDetailController =>
      widget.videoDetailController;
  PlPlayerController? get plPlayerController => widget.plPlayerController;

  @override
  final scrollController = ScrollController();

  @override
  late final int itemIndex;
  @override
  int get itemCount => videoDetailController.viewPointList.length;

  ColorScheme get colorScheme => theme.colorScheme;

  @override
  void initState() {
    super.initState();
    final posInSeconds =
        videoDetailController.plPlayerController.position.value;
    itemIndex = max(
      0,
      videoDetailController.viewPointList.indexWhere((e) {
        if (e.from != null && e.to != null) {
          return posInSeconds >= e.from! && posInSeconds < e.to!;
        }
        return false;
      }),
    );
    if (itemIndex > 0) {
      WidgetsBinding.instance.addPostFrameCallback(jumpToCurrent);
    }
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget buildPage() {
    final isDark = theme.brightness == Brightness.dark;
    return SimpleScaffold(
      appBar: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: (isDark ? Colors.white : Colors.black).withValues(
                alpha: isDark ? 0.08 : 0.05,
              ),
            ),
          ),
        ),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                '分段信息',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              '分段进度条',
              style: TextStyle(
                fontSize: 13.5,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 4),
            Obx(
              () => Transform.scale(
                alignment: .centerLeft,
                scale: 0.78,
                child: Switch(
                  value: videoDetailController.showVP.value,
                  onChanged: videoDetailController.showVP.call,
                ),
              ),
            ),
            GlassAppBarButton(
              icon: Icons.close_rounded,
              iconSize: 18,
              onPressed: Get.back,
            ),
          ],
        ),
      ),
      body: enableSlide ? slideList() : buildList(),
    );
  }

  @override
  Widget buildList() {
    return CustomScrollView(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.only(
            top: 7,
            bottom: MediaQuery.viewPaddingOf(context).bottom + 100,
          ),
          sliver: SliverFixedExtentList.builder(
            itemExtent: 118,
            itemCount: videoDetailController.viewPointList.length,
            itemBuilder: (context, index) {
              final segment = videoDetailController.viewPointList[index];
              return _buildItem(segment, itemIndex == index);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildItem(ViewPointSegment segment, bool isCurr) {
    final isDark = theme.brightness == Brightness.dark;
    return LuminousGlassCard(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      hoverScale: 1.014,
      child: InkWell(
        onTap: segment.from != null
            ? () {
                Get.back();
                plPlayerController?.seekTo(Duration(seconds: segment.from!));
              }
            : null,
        child: Container(
          decoration: isCurr
              ? BoxDecoration(
                  color: colorScheme.primary.withValues(
                    alpha: isDark ? 0.14 : 0.08,
                  ),
                )
              : null,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          child: Row(
            crossAxisAlignment: .start,
            children: [
              NetworkImgLayer(
                src: segment.url,
                width: 154,
                height: 96,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  spacing: 8,
                  mainAxisSize: .min,
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      segment.title ?? '',
                      maxLines: 2,
                      overflow: .ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isCurr ? FontWeight.w600 : FontWeight.w500,
                        color: isCurr
                            ? colorScheme.primary
                            : colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      '${segment.from != null ? DurationUtils.formatDuration(segment.from) : ''} - '
                      '${segment.to != null ? DurationUtils.formatDuration(segment.to) : ''}',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: colorScheme.outline,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
