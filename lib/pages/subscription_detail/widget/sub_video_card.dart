import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/luminous_glass_card.dart';
import 'package:PiliPlus/common/widgets/video_card/video_card_transition.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/common/widgets/badge.dart';
import 'package:PiliPlus/common/widgets/image/image_save.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/stat/stat.dart';
import 'package:PiliPlus/http/search.dart';
import 'package:PiliPlus/models/common/badge_type.dart';
import 'package:PiliPlus/models/common/stat_type.dart';
import 'package:PiliPlus/models_new/sub/sub_detail/media.dart';
import 'package:PiliPlus/utils/date_utils.dart';
import 'package:PiliPlus/utils/duration_utils.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

// 收藏视频卡片 - 水平布局
class SubVideoCardH extends StatefulWidget {
  final SubDetailItemModel videoItem;
  final int? searchType;

  const SubVideoCardH({
    super.key,
    required this.videoItem,
    this.searchType,
  });

  @override
  State<SubVideoCardH> createState() => _SubVideoCardHState();
}

class _SubVideoCardHState extends State<SubVideoCardH> {
  final GlobalKey _cardKey = GlobalKey();
  bool _pushing = false;

  SubDetailItemModel get videoItem => widget.videoItem;

  bool get _enableHero => Pref.enableHeroCoverAnimation;

  String get _heroTag =>
      'sub_video_h_${identityHashCode(this)}_${videoItem.bvid ?? videoItem.id}';

  @override
  void dispose() {
    clearPendingVideoCardTransition(_heroTag);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardSurface = isDark
        ? const Color(0xFF191A1D)
        : const Color(0xFFFFFFFF);
    void onLongPress() => imageSaveDialog(
      title: videoItem.title,
      cover: videoItem.cover,
      bvid: videoItem.bvid,
    );
    final Widget card = LuminousGlassCard(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () async {
          if (_pushing) return;
          _pushing = true;
          try {
            final useHero =
                _enableHero && !isVideoPageTransitionActive(_heroTag);
            if (useHero) {
              prepareVideoCardTransition(
                _heroTag,
                _cardKey.currentContext ?? context,
              );
            }
            final res = await SearchHttp.ab2cWithDimension(
              bvid: videoItem.bvid,
            );
            final cid = res?.cid;
            if (cid != null) {
              PageUtils.toVideoPage(
                bvid: videoItem.bvid,
                cid: cid,
                cover: videoItem.cover,
                title: videoItem.title,
                dimension: res!.dimension,
                heroTag: useHero ? _heroTag : null,
              );
            }
          } finally {
            Future.delayed(const Duration(milliseconds: 500), () {
              if (mounted) _pushing = false;
            });
          }
        },
        onLongPress: onLongPress,
        onSecondaryTap: PlatformUtils.isMobile ? null : onLongPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 6,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: Style.aspectRatio,
                child: LayoutBuilder(
                  builder: (context, boxConstraints) {
                    double maxWidth = boxConstraints.maxWidth;
                    double maxHeight = boxConstraints.maxHeight;
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        NetworkImgLayer(
                          src: videoItem.cover,
                          width: maxWidth,
                          height: maxHeight,
                        ),
                        PBadge(
                          text: DurationUtils.formatDuration(
                            videoItem.duration,
                          ),
                          right: 6.0,
                          bottom: 6.0,
                          type: PBadgeType.gray,
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              content(context),
            ],
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Style.safeSpace,
        vertical: 3.5,
      ),
      child: _enableHero
          ? VideoCardHero(
              key: _cardKey,
              tag: _heroTag,
              surfaceColor: cardSurface,
              cornerRadius: 14,
              child: card,
            )
          : card,
    );
  }

  Widget content(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              videoItem.title!,
              textAlign: TextAlign.start,
              style: const TextStyle(
                letterSpacing: 0.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            DateFormatUtils.dateFormat(videoItem.pubtime),
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          const SizedBox(height: 3),
          Row(
            spacing: 8,
            children: [
              StatWidget(
                type: StatType.play,
                value: videoItem.cntInfo?.play,
              ),
              StatWidget(
                type: StatType.danmaku,
                value: videoItem.cntInfo?.danmaku,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
