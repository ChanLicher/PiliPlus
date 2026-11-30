import 'package:PiliPlus/common/widgets/luminous_glass_card.dart';
import 'package:PiliPlus/common/widgets/video_card/video_card_transition.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/badge.dart';
import 'package:PiliPlus/common/widgets/image/image_save.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/http/search.dart';
import 'package:PiliPlus/models/common/badge_type.dart';
import 'package:PiliPlus/models_new/space/space_archive/item.dart';
import 'package:PiliPlus/models_new/video/video_detail/dimension.dart';
import 'package:PiliPlus/utils/app_scheme.dart';
import 'package:PiliPlus/utils/duration_utils.dart';
import 'package:PiliPlus/utils/id_utils.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

// 视频卡片 - 垂直布局
class VideoCardVMemberHome extends StatefulWidget {
  final SpaceArchiveItem videoItem;

  const VideoCardVMemberHome(this.videoItem, {super.key});

  @override
  State<VideoCardVMemberHome> createState() => _VideoCardVMemberHomeState();
}

class _VideoCardVMemberHomeState extends State<VideoCardVMemberHome> {
  final GlobalKey _cardKey = GlobalKey();
  bool _pushing = false;

  SpaceArchiveItem get videoItem => widget.videoItem;

  bool get _isNormalVideo =>
      videoItem.goto == 'av' &&
      videoItem.isPgc != true &&
      Pref.enableHeroCoverAnimation;

  String get _heroTag =>
      'member_home_v_${identityHashCode(this)}_${videoItem.bvid ?? videoItem.param}';

  @override
  void dispose() {
    clearPendingVideoCardTransition(_heroTag);
    super.dispose();
  }

  Future<void> onPushDetail() async {
    if (_pushing) return;
    _pushing = true;
    try {
      String? goto = videoItem.goto;
      switch (goto) {
        case 'bangumi':
          PageUtils.viewPgc(epId: .parse(videoItem.param!));
          break;

        case 'av':
          if (videoItem.isPgc == true) {
            if (videoItem.uri?.isNotEmpty == true) {
              PageUtils.viewPgcFromUri(videoItem.uri!);
            }
            return;
          }

          String? aid = videoItem.param;
          String? bvid = videoItem.bvid;
          if (aid == null && bvid == null) {
            return;
          }

          final useHero =
              _isNormalVideo && !isVideoPageTransitionActive(_heroTag);
          if (useHero) {
            prepareVideoCardTransition(
              _heroTag,
              _cardKey.currentContext ?? context,
            );
          }

          bvid ??= IdUtils.av2bv(int.parse(aid!));
          int? cid = videoItem.cid;
          Dimension? dimension;
          if (cid == null) {
            if (await SearchHttp.ab2cWithDimension(aid: aid, bvid: bvid)
                case final res?) {
              cid = res.cid;
              dimension = res.dimension;
            }
          }
          if (cid != null) {
            PageUtils.toVideoPage(
              bvid: bvid,
              cid: cid,
              cover: videoItem.cover,
              title: videoItem.title,
              dimension: dimension,
              heroTag: useHero ? _heroTag : null,
            );
          }
          break;

        default:
          if (videoItem.uri?.isNotEmpty == true) {
            PiliScheme.routePushFromUrl(videoItem.uri!);
          }
      }
    } finally {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) _pushing = false;
      });
    }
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
      aid: videoItem.param,
      bvid: videoItem.bvid,
    );
    final Widget card = LuminousGlassCard(
      margin: EdgeInsets.zero,
      hoverScale: 1.024,
      child: InkWell(
        onTap: onPushDetail,
        onLongPress: onLongPress,
        onSecondaryTap: PlatformUtils.isMobile ? null : onLongPress,
        child: Column(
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
                        borderRadius: BorderRadius.zero, // 此处应为非表情类型，且默认不需要圆角
                      ),
                      if (videoItem.duration > 0)
                        PBadge(
                          bottom: 6,
                          right: 7,
                          size: PBadgeSize.small,
                          type: PBadgeType.gray,
                          text: DurationUtils.formatDuration(
                            videoItem.duration,
                          ),
                        ),
                      if (videoItem.badges?.isNotEmpty == true)
                        PBadge(
                          text: videoItem.badges!
                              .map((e) => e.text ?? '')
                              .join('|'),
                          top: 6,
                          right: 6,
                          type: videoItem.badges!.first.text == '充电专属'
                              ? PBadgeType.error
                              : PBadgeType.primary,
                        )
                      else if (videoItem.isCooperation == true)
                        const PBadge(
                          text: '合作',
                          top: 6,
                          right: 6,
                        )
                      else if (videoItem.isSteins == true)
                        const PBadge(
                          text: '互动',
                          top: 6,
                          right: 6,
                        ),
                    ],
                  );
                },
              ),
            ),
            content(context),
          ],
        ),
      ),
    );
    if (_isNormalVideo) {
      return VideoCardHero(
        key: _cardKey,
        tag: _heroTag,
        surfaceColor: cardSurface,
        cornerRadius: 14,
        child: card,
      );
    }
    return card;
  }

  Widget content(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 5, 6, 5),
        child: Text(
          '${videoItem.title}\n',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            height: 1.38,
          ),
        ),
      ),
    );
  }
}
