import 'package:PiliPlus/common/widgets/glass_menu_route.dart';
import 'package:PiliPlus/common/widgets/glass_dialog.dart';
import 'package:PiliPlus/services/thread_ripper/cdn_resolver.dart';
import 'package:PiliPlus/services/thread_ripper/range_proxy.dart';
import 'dart:ui' show FontFeature, ImageFilter, PointerDeviceKind;
import 'dart:async' show StreamSubscription, Timer;
import 'dart:convert' show utf8;
import 'dart:io' show Platform;
import 'dart:typed_data' show Uint8List;

import 'package:PiliPlus/common/widgets/button/icon_button.dart';
import 'package:PiliPlus/common/widgets/custom_icon.dart';
import 'package:PiliPlus/common/widgets/dialog/report.dart';
import 'package:PiliPlus/common/widgets/dialog/simple_dialog_option.dart';
import 'package:PiliPlus/common/widgets/marquee.dart';
import 'package:PiliPlus/common/widgets/player_bar.dart';
import 'package:PiliPlus/http/danmaku.dart';
import 'package:PiliPlus/http/danmaku_block.dart';
import 'package:PiliPlus/http/live.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/video.dart';
import 'package:PiliPlus/models/common/super_resolution_type.dart';
import 'package:PiliPlus/models/common/video/base_quality.dart';
import 'package:PiliPlus/models/common/video/cdn_type.dart';
import 'package:PiliPlus/models/common/video/video_decode_type.dart';
import 'package:PiliPlus/models/video/play/url.dart';
import 'package:PiliPlus/models_new/video/video_play_info/subtitle.dart';
import 'package:PiliPlus/pages/common/common_intro_controller.dart';
import 'package:PiliPlus/pages/danmaku/danmaku_model.dart';
import 'package:PiliPlus/pages/setting/models/play_settings.dart'
    show showPlayerVolumeDialog;
import 'package:PiliPlus/pages/setting/widgets/popup_item.dart';
import 'package:PiliPlus/pages/setting/widgets/select_dialog.dart';
import 'package:PiliPlus/pages/video/controller.dart';
import 'package:PiliPlus/pages/video/introduction/local/controller.dart';
import 'package:PiliPlus/pages/video/introduction/pgc/controller.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/controller.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/widgets/action_item.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/widgets/menu_row.dart';
import 'package:PiliPlus/pages/video/widgets/header_mixin.dart';
import 'package:PiliPlus/plugin/pl_player/controller.dart';
import 'package:PiliPlus/plugin/pl_player/models/data_source.dart';
import 'package:PiliPlus/plugin/pl_player/models/play_repeat.dart';
import 'package:PiliPlus/services/service_locator.dart';
import 'package:PiliPlus/services/shutdown_timer_service.dart'
    show shutdownTimerService, ShutdownPanel;
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/connectivity_utils.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/extension/string_ext.dart';
import 'package:PiliPlus/utils/image_utils.dart';
import 'package:PiliPlus/utils/ios/pip_helper.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/storage_utils.dart';
import 'package:PiliPlus/utils/subtitle_utils.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:PiliPlus/utils/video_utils.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:canvas_danmaku/canvas_danmaku.dart';
import 'package:collection/collection.dart';
import 'package:easy_debounce/easy_throttle.dart';
import 'package:file_picker/file_picker.dart';
import 'package:floating/floating.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart' hide showBottomSheet;
import 'package:media_kit/media_kit.dart' show Player;
import 'package:os_type/os_type.dart';

mixin TimeBatteryMixin<T extends StatefulWidget> on State<T> {
  PlPlayerController get plPlayerController;
  late final titleKey = GlobalKey();
  ContextSingleTicker? provider;
  ContextSingleTicker get effectiveProvider => provider ??= ContextSingleTicker(
    context,
    autoStart: () =>
        plPlayerController.showControls.value &&
        !plPlayerController.controlsLock.value,
  );

  bool get isPortrait;
  bool get isFullScreen;
  bool get horizontalScreen;

  Timer? _clock;
  RxString now = ''.obs;

  static final _format = DateFormat('HH:mm');

  @override
  void dispose() {
    stopClock();
    _batteryStateSub?.cancel();
    _batteryStateSub = null;
    super.dispose();
  }

  void startClock() {
    if (!_showCurrTime) return;
    if (_clock == null) {
      now.value = _format.format(DateTime.now());
      _clock ??= Timer.periodic(const Duration(seconds: 1), (Timer t) {
        if (!mounted) {
          stopClock();
          return;
        }
        now.value = _format.format(DateTime.now());
      });
    }
  }

  void stopClock() {
    _clock?.cancel();
    _clock = null;
  }

  bool _showCurrTime = false;
  void showCurrTimeIfNeeded(bool isFullScreen) {
    _showCurrTime = !isPortrait && (isFullScreen || !horizontalScreen);
    if (!_showCurrTime) {
      stopClock();
    }
  }

  late final _battery = Battery();
  late final RxnInt _batteryLevel = RxnInt();
  late final RxBool _isBatteryCharging = false.obs;
  StreamSubscription<BatteryState>? _batteryStateSub;
  late final _showBatteryLevel = Pref.showBatteryLevel;

  void _ensureBatteryStateListener() {
    if (_batteryStateSub != null) return;
    try {
      _batteryStateSub = _battery.onBatteryStateChanged.listen(
        (BatteryState state) {
          _isBatteryCharging.value = state == BatteryState.charging;
        },
        onError: (_) {},
      );
    } catch (_) {}
  }

  void getBatteryLevelIfNeeded() {
    if (!_showCurrTime || !_showBatteryLevel) return;
    _ensureBatteryStateListener();
    EasyThrottle.throttle(
      'getBatteryLevel$hashCode',
      const Duration(seconds: 30),
      () async {
        try {
          _batteryLevel.value = await _battery.batteryLevel;
        } catch (_) {}
        try {
          _isBatteryCharging.value =
              (await _battery.batteryState) == BatteryState.charging;
        } catch (_) {}
      },
    );
  }

  List<Widget>? get timeBatteryWidgets {
    if (_showCurrTime) {
      return [
        const SizedBox(width: 10),
        Obx(
          () => Text(
            now.value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
        if (_showBatteryLevel)
          Obx(
            () {
              final batteryLevel = _batteryLevel.value;
              final isCharging = _isBatteryCharging.value;
              if (batteryLevel == null) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(left: 8),
                child: _PlayerBatteryIcon(
                  level: batteryLevel,
                  isCharging: isCharging,
                ),
              );
            },
          ),
        const SizedBox(width: 4),
      ];
    }
    return null;
  }
}

class _PlayerBatteryIcon extends StatelessWidget {
  const _PlayerBatteryIcon({
    required this.level,
    this.isCharging = false,
  });

  final int level;
  final bool isCharging;

  @override
  Widget build(BuildContext context) {
    final clamped = level.clamp(0, 100);
    final fillFraction = clamped / 100.0;
    final fillColor = isCharging
        ? const Color(0xFF34C759)
        : clamped <= 20
            ? const Color(0xFFFF453A)
            : Colors.white.withValues(alpha: 0.94);

    return Tooltip(
      message: isCharging ? '$clamped% 充电中' : '$clamped%',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 22,
                height: 11.5,
                padding: const EdgeInsets.all(1.5),
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(Radius.circular(3.5)),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.78),
                    width: 1.0,
                  ),
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: fillFraction,
                    heightFactor: 1.0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: fillColor,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(1.5),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (isCharging)
                const Icon(
                  Icons.bolt_rounded,
                  size: 11.5,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Color(0x99000000),
                      blurRadius: 2,
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(width: 1),
          Container(
            width: 1.8,
            height: 4.5,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.72),
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(1.2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HeaderControl extends StatefulWidget {
  const HeaderControl({
    required this.isPortrait,
    required this.controller,
    required this.videoDetailCtr,
    required this.heroTag,
    super.key,
  });

  final bool isPortrait;
  final PlPlayerController controller;
  final VideoDetailController videoDetailCtr;
  final String heroTag;

  @override
  State<HeaderControl> createState() => HeaderControlState();

  static Future<bool> likeDanmaku(VideoDanmaku extra, int cid) async {
    if (!Accounts.main.isLogin) {
      SmartDialog.showToast('请先登录');
      return false;
    }
    final isLike = !extra.isLike;
    final res = await DanmakuHttp.danmakuLike(
      isLike: isLike,
      cid: cid,
      id: extra.id,
    );
    if (res.isSuccess) {
      extra.isLike = isLike;
      if (isLike) {
        extra.like++;
      } else {
        extra.like--;
      }
      SmartDialog.showToast('${isLike ? '' : '取消'}点赞成功');
      return true;
    } else {
      res.toast();
      if (res case Error(:final code)) {
        if (code == 65006) {
          extra.isLike = true;
          return true;
        }
        if (code == 65004) {
          extra.isLike = false;
          return true;
        }
      }
      return false;
    }
  }

  static Future<bool> deleteDanmaku(int id, int cid) async {
    final res = await DanmakuHttp.danmakuRecall(
      cid: cid,
      id: id,
    );
    if (res.isSuccess) {
      SmartDialog.showToast('删除成功');
      return true;
    } else {
      res.toast();
      return false;
    }
  }

  static Future<void> reportDanmaku(
    BuildContext context, {
    required VideoDanmaku extra,
    required PlPlayerController ctr,
  }) {
    if (Accounts.main.isLogin) {
      return autoWrapReportDialog(
        context,
        mid: () => int.parse(extra.mid),
        ReportOptions.danmakuReport,
        withContent: ReportOptions.danmakuReportCheck,
        contentRequired: ReportOptions.danmakuReportCheck,
        (reasonType, reasonDesc, banUid) {
          if (banUid) {
            final filter = ctr.filters;
            if (filter.dmUid.add(extra.mid)) {
              filter.count++;
              GStorage.localCache.put(LocalCacheKey.danmakuFilterRules, filter);
            }
            DanmakuFilterHttp.danmakuFilterAdd(filter: extra.mid, type: 2);
          }
          return DanmakuHttp.danmakuReport(
            reason: reasonType,
            cid: ctr.cid!,
            id: extra.id,
            content: reasonDesc,
          );
        },
      );
    } else {
      return SmartDialog.showToast('请先登录');
    }
  }

  static Future<void> reportLiveDanmaku(
    BuildContext context, {
    required int roomId,
    required String msg,
    required LiveDanmaku extra,
  }) {
    if (Accounts.main.isLogin) {
      return autoWrapReportDialog(
        context,
        ReportOptions.liveDanmakuReport,
        withContent: ReportOptions.liveDanmakuReportCheck,
        contentRequired: ReportOptions.liveDanmakuReportCheck,
        (reasonType, reasonDesc, banUid) {
          // if (banUid) {
          //   final filter = ctr.filters;
          //   if (filter.dmUid.add(extra.mid)) {
          //     filter.count++;
          //     GStorage.localCache.put(
          //       LocalCacheKey.danmakuFilterRules,
          //       filter,
          //     );
          //   }
          //   DanmakuFilterHttp.danmakuFilterAdd(
          //     filter: extra.mid,
          //     type: 2,
          //   );
          // }
          return LiveHttp.liveDmReport(
            roomId: roomId,
            mid: extra.mid,
            msg: msg,
            reason: ReportOptions.liveDanmakuReport['']![reasonType]!,
            reasonId: reasonType,
            dmType: extra.dmType,
            idStr: extra.id,
            ts: extra.ts,
            sign: extra.ct,
          );
        },
      );
    } else {
      return SmartDialog.showToast('请先登录');
    }
  }
}

class HeaderControlState extends State<HeaderControl>
    with HeaderMixin, TimeBatteryMixin {
  @override
  late final PlPlayerController plPlayerController = widget.controller;
  late final VideoDetailController videoDetailCtr = widget.videoDetailCtr;
  late final PlayUrlModel videoInfo = videoDetailCtr.data;
  static const TextStyle subTitleStyle = TextStyle(fontSize: 12);
  static const TextStyle titleStyle = TextStyle(fontSize: 14);

  String get heroTag => widget.heroTag;
  late final UgcIntroController ugcIntroController;
  late final PgcIntroController pgcIntroController;
  late final LocalIntroController localIntroController;
  late CommonIntroController introController = isFileSource
      ? localIntroController
      : videoDetailCtr.isUgc
      ? ugcIntroController
      : pgcIntroController;

  @override
  bool get isPortrait => widget.isPortrait;
  // 不缓存：鸿蒙上横屏适配由设备形态/内外屏自动判定，折叠切换后会变。
  @override
  bool get horizontalScreen => videoDetailCtr.horizontalScreen;

  Box setting = GStorage.setting;

  @override
  void initState() {
    super.initState();
    if (isFileSource) {
      introController = Get.find<LocalIntroController>(tag: heroTag);
    } else if (videoDetailCtr.isUgc) {
      introController = Get.find<UgcIntroController>(tag: heroTag);
    } else {
      introController = Get.find<PgcIntroController>(tag: heroTag);
    }
  }

  Widget _glassSheetCard(ThemeData theme, {EdgeInsetsGeometry? margin, required Widget child}) {
    final isDark = theme.brightness == Brightness.dark;
    const radius = BorderRadius.all(Radius.circular(20));
    Widget card = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.42 : 0.14),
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
                  ? const Color(0xFF1C1D21).withValues(alpha: 0.80)
                  : Colors.white.withValues(alpha: 0.86),
              borderRadius: radius,
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.14)
                    : Colors.white.withValues(alpha: 0.94),
                width: 0.9,
              ),
            ),
            child: Material(
              type: MaterialType.transparency,
              clipBehavior: Clip.hardEdge,
              borderRadius: radius,
              child: Theme(
                data: theme.copyWith(
                  hoverColor: (isDark ? Colors.white : Colors.black).withValues(
                    alpha: 0.08,
                  ),
                  splashColor: (isDark ? Colors.white : Colors.black)
                      .withValues(alpha: 0.12),
                  listTileTheme: theme.listTileTheme.copyWith(
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(11)),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  textButtonTheme: TextButtonThemeData(
                    style: TextButton.styleFrom(
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(11)),
                      ),
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return margin != null ? Padding(padding: margin, child: card) : card;
  }

  Widget _glassPopoverCard(
    ThemeData theme, {
    double maxHeight = 440,
    required Widget child,
  }) {
    final isDark = theme.brightness == Brightness.dark;
    const radius = BorderRadius.all(Radius.circular(18));
    const itemRadius = BorderRadius.all(Radius.circular(11));
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.14),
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
                  ? const Color(0xFF1D1E22).withValues(alpha: 0.84)
                  : Colors.white.withValues(alpha: 0.88),
              borderRadius: radius,
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.14)
                    : Colors.white.withValues(alpha: 0.94),
                width: 0.9,
              ),
            ),
            child: Material(
              type: MaterialType.transparency,
              clipBehavior: Clip.hardEdge,
              borderRadius: radius,
              child: Theme(
                data: theme.copyWith(
                  hoverColor: (isDark ? Colors.white : Colors.black).withValues(
                    alpha: 0.08,
                  ),
                  splashColor: (isDark ? Colors.white : Colors.black)
                      .withValues(alpha: 0.12),
                  listTileTheme: theme.listTileTheme.copyWith(
                    shape: const RoundedRectangleBorder(
                      borderRadius: itemRadius,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  textButtonTheme: TextButtonThemeData(
                    style: TextButton.styleFrom(
                      shape: const RoundedRectangleBorder(
                        borderRadius: itemRadius,
                      ),
                    ),
                  ),
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxHeight),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 设置面板
  void showSettingSheet() {
    showBottomSheet(
      maxWidth: 284,
      (context, setState) {
        final theme = Theme.of(context);

        final List<Widget> actionChips = [
          Obx(
            () => ActionRowLineItem(
              text: '左右翻转',
              iconData: Icons.flip,
              onTap: plPlayerController.flipX.toggle,
              selectStatus: plPlayerController.flipX.value,
            ),
          ),
          Obx(
            () => ActionRowLineItem(
              text: '上下翻转',
              iconData: CustomIcons.flip_rotate_90,
              onTap: plPlayerController.flipY.toggle,
              selectStatus: plPlayerController.flipY.value,
            ),
          ),
          if ((isFileSource &&
                  !(plPlayerController.dataSource as FileSource).isMp4) ||
              (!isFileSource && videoDetailCtr.audioUrl?.isNotEmpty == true))
            Obx(
              () {
                final onlyPlayAudio = plPlayerController.onlyPlayAudio.value;
                return ActionRowLineItem(
                  iconData: Icons.headphones,
                  onTap: () {
                    plPlayerController.onlyPlayAudio.value = !onlyPlayAudio;
                    widget.videoDetailCtr.playerInit();
                  },
                  text: '听视频',
                  selectStatus: onlyPlayAudio,
                );
              },
            ),
          if (PlatformUtils.isMobile)
            Obx(
              () => ActionRowLineItem(
                iconData: Icons.play_circle_outline,
                onTap: plPlayerController.setContinuePlayInBackground,
                text: '后台播放',
                selectStatus: plPlayerController.continuePlayInBackground.value,
              ),
            ),
        ];

        return Padding(
          padding: const EdgeInsets.all(12),
          child: _glassSheetCard(
            theme,
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 14),
              children: [
                ListTile(
                  dense: true,
                  onTap: () {
                    Get.back();
                    introController.viewLater();
                  },
                  leading: const Icon(Icons.watch_later_outlined, size: 20),
                  title: const Text('添加至「稍后再看」', style: titleStyle),
                ),
                if (videoDetailCtr.epId == null)
                  Builder(
                    builder: (itemCtx) => ListTile(
                      dense: true,
                      onTap: () => videoDetailCtr.showNoteList(
                        itemCtx,
                        anchorContext: itemCtx,
                        openToLeft: true,
                      ),
                      leading: const Icon(Icons.note_alt_outlined, size: 20),
                      title: const Text('查看笔记', style: titleStyle),
                    ),
                  ),
                if (!isFileSource)
                  Builder(
                    builder: (itemCtx) => ListTile(
                      dense: true,
                      onTap: () => videoDetailCtr.onDownload(
                        itemCtx,
                        anchorContext: itemCtx,
                        openToLeft: true,
                      ),
                      leading: const Icon(
                        MdiIcons.folderDownloadOutline,
                        size: 20,
                      ),
                      title: const Text('离线缓存', style: titleStyle),
                    ),
                  ),
                if (widget.videoDetailCtr.cover.value.isNotEmpty)
                  ListTile(
                    dense: true,
                    onTap: () {
                      Get.back();
                      ImageUtils.downloadImg([
                        widget.videoDetailCtr.cover.value,
                      ]);
                    },
                    leading: const Icon(Icons.image_outlined, size: 20),
                    title: const Text('保存封面', style: titleStyle),
                  ),
                Builder(
                  builder: (itemCtx) => ListTile(
                    dense: true,
                    onTap: () {
                      shutdownTimerService.showScheduleExitDialog(
                        itemCtx,
                        isFullScreen: isFullScreen,
                        onUpdated: () => setState(() {}),
                        openToLeft: true,
                      );
                    },
                    leading: const Icon(Icons.hourglass_top_outlined, size: 20),
                    title: const Text('定时关闭', style: titleStyle),
                    subtitle: shutdownTimerService.isActive
                        ? ShutdownPanel(
                            buildCountdownText: (text) =>
                                Text(text == null ? '已结束' : '剩余 $text'),
                            builder: (
                              context,
                              countdown,
                              onCountdown,
                              setState,
                            ) => countdown,
                          )
                        : null,
                  ),
                ),
                if (!isFileSource) ...[
                  Builder(
                    builder: (itemCtx) => ListTile(
                      dense: true,
                      onTap: () {
                        videoDetailCtr.editPlayUrl(
                          anchorContext: itemCtx,
                          openToLeft: true,
                        );
                      },
                      leading: const Icon(
                        Icons.link,
                        size: 20,
                      ),
                      title: const Text('播放地址', style: titleStyle),
                    ),
                  ),
                  ListTile(
                    dense: true,
                    onTap: () {
                      Get.back();
                      videoDetailCtr.queryVideoUrl(fromReset: true);
                    },
                    leading: const Icon(Icons.refresh_outlined, size: 20),
                    title: const Text('重载视频', style: titleStyle),
                  ),
                ],
                PopupListTile<SuperResolutionType>(
                  dense: true,
                  openToLeft: true,
                  leading: const Icon(
                    Icons.stay_current_landscape_outlined,
                    size: 20,
                  ),
                  title: const Text('超分辨率', style: titleStyle),
                  titleStyle: theme.textTheme.bodyLarge,
                  value: () {
                    final value = plPlayerController.superResolutionType.value;
                    return (value, value.label);
                  },
                  itemBuilder: (_) => enumItemBuilder(
                    SuperResolutionType.values,
                  ),
                  onSelected: (value, setState) {
                    plPlayerController.setShader(value);
                    setState();
                  },
                  descPosType: .subtitle,
                  descStyle: subTitleStyle,
                ),
                if (PlatformUtils.isMobile)
                  if (plPlayerController.videoPlayerController
                      case final player?)
                    Builder(
                      builder: (context) => ListTile(
                        dense: true,
                        leading: const Icon(Icons.volume_up, size: 20),
                        title: const Text('播放器音量'),
                        subtitle: Text(
                          '当前: ${Pref.playerVolume.toStringAsFixed(0)}%',
                        ),
                        onTap: () => showPlayerVolumeDialog(
                          context,
                          () => (context as Element).markNeedsBuild(),
                          onChanged: player.setVolume,
                          openToLeft: true,
                        ),
                      ),
                    ),
                if (!isFileSource)
                  Builder(
                    builder: (itemCtx) => ListTile(
                      dense: true,
                      title: const Text('CDN 设置', style: titleStyle),
                      leading: const Icon(MdiIcons.cloudPlusOutline, size: 20),
                      subtitle: Text(
                        '当前：${VideoUtils.cdnService.desc}，无法播放请切换',
                        style: subTitleStyle,
                      ),
                      onTap: () async {
                        final result =
                            await showAnchoredGlassPopover<CDNService>(
                              context: itemCtx,
                              openToLeft: true,
                              builder: (context) => CdnSelectDialog(
                                sample: videoInfo.dash?.video?.firstOrNull,
                              ),
                            );
                        if (result != null) {
                          Get.back();
                          VideoUtils.cdnService = result;
                          setting.put(SettingBoxKey.CDNService, result.name);
                          SmartDialog.showToast('已设置为 ${result.desc}，正在重载视频');
                          videoDetailCtr.queryVideoUrl(fromReset: true);
                        }
                      },
                    ),
                  ),
                if (!isFileSource && Pref.threadRipperEnabled)
                  Builder(
                    builder: (itemCtx) {
                      final stats = plPlayerController.ripperStats;
                      final statusSummary = stats == null
                          ? '当前未接管（直连播放）'
                          : '运行中 · ${stats.targetThreads} 线程 · ${stats.usableNodeCount}/${stats.nodes.length} 节点可用';
                      return ListTile(
                        dense: true,
                        leading: const Icon(Icons.speed_rounded, size: 20),
                        title: const Text('线程撕裂者状态', style: titleStyle),
                        subtitle: Text(statusSummary, style: subTitleStyle),
                        onTap: () {
                          Get.back();
                          showDialog(
                            context: context,
                            builder: (_) => _RipperStatsDialog(
                              plPlayerController: plPlayerController,
                            ),
                          );
                        },
                      );
                    },
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Column(
                    spacing: 8,
                    children: [
                      if (PlatformUtils.isDesktop)
                        Row(
                          spacing: 8,
                          children: [
                            Expanded(
                              child: ActionIconItem(
                                tooltip: '向左旋转',
                                onTap: () => videoDetailCtr.rotate =
                                    videoDetailCtr.calcRotate(-90),
                                iconData: Icons.rotate_left,
                              ),
                            ),
                            Expanded(
                              child: ActionIconItem(
                                tooltip: '向右旋转',
                                onTap: () => videoDetailCtr.rotate =
                                    videoDetailCtr.calcRotate(90),
                                iconData: Icons.rotate_right,
                              ),
                            ),
                          ],
                        ),
                      for (int i = 0; i < actionChips.length; i += 2)
                        Row(
                          spacing: 8,
                          children: [
                            Expanded(child: actionChips[i]),
                            if (i + 1 < actionChips.length)
                              Expanded(child: actionChips[i + 1])
                            else
                              const Spacer(),
                          ],
                        ),
                    ],
                  ),
                ),
                if (!isFileSource) ...[
                  Builder(
                    builder: (itemCtx) => ListTile(
                      dense: true,
                      onTap: () => showSetVideoQa(
                        anchorContext: itemCtx,
                        onUpdated: () => setState(() {}),
                        openToLeft: true,
                      ),
                      leading: const Icon(Icons.play_circle_outline, size: 20),
                      title: const Text('选择画质', style: titleStyle),
                      subtitle: Text(
                        '当前画质 ${videoDetailCtr.currentVideoQa.value?.desc}',
                        style: subTitleStyle,
                      ),
                    ),
                  ),
                  if (videoDetailCtr.currentAudioQa != null)
                    Builder(
                      builder: (itemCtx) => ListTile(
                        dense: true,
                        onTap: () => showSetAudioQa(
                          anchorContext: itemCtx,
                          onUpdated: () => setState(() {}),
                          openToLeft: true,
                        ),
                        leading: const Icon(Icons.album_outlined, size: 20),
                        title: const Text('选择音质', style: titleStyle),
                        subtitle: Text(
                          '当前音质 ${videoDetailCtr.currentAudioQa!.desc}',
                          style: subTitleStyle,
                        ),
                      ),
                    ),
                  Builder(
                    builder: (itemCtx) => ListTile(
                      dense: true,
                      onTap: () => showSetDecodeFormats(
                        anchorContext: itemCtx,
                        onUpdated: () => setState(() {}),
                        openToLeft: true,
                      ),
                      leading: const Icon(Icons.av_timer_outlined, size: 20),
                      title: const Text('解码格式', style: titleStyle),
                      subtitle: Text(
                        '当前解码格式 ${videoDetailCtr.currentDecodeFormats.description}',
                        style: subTitleStyle,
                      ),
                    ),
                  ),
                ],
                PopupListTile(
                  dense: true,
                  openToLeft: true,
                  leading: const Icon(Icons.repeat, size: 20),
                  title: const Text('播放顺序', style: titleStyle),
                  titleStyle: theme.textTheme.bodyLarge,
                  value: () {
                    final value = plPlayerController.playRepeat;
                    return (value, value.label);
                  },
                  itemBuilder: (_) => enumItemBuilder(PlayRepeat.values),
                  onSelected: (value, setState) {
                    plPlayerController.setPlayRepeat(value);
                    setState();
                  },
                  descPosType: .subtitle,
                  descStyle: subTitleStyle,
                ),
                Builder(
                  builder: (itemCtx) => ListTile(
                    dense: true,
                    onTap: () => showDanmakuPool(
                      anchorContext: itemCtx,
                      openToLeft: true,
                    ),
                    leading: const Icon(CustomIcons.dm_on, size: 20),
                    title: const Text('弹幕列表', style: titleStyle),
                  ),
                ),
                Builder(
                  builder: (itemCtx) => ListTile(
                    dense: true,
                    onTap: () => showSetDanmaku(
                      anchorContext: itemCtx,
                      openToLeft: true,
                    ),
                    leading: const Icon(CustomIcons.dm_settings, size: 20),
                    title: const Text('弹幕设置', style: titleStyle),
                  ),
                ),
                Builder(
                  builder: (itemCtx) => ListTile(
                    dense: true,
                    onTap: () => showSetSubtitle(
                      anchorContext: itemCtx,
                      openToLeft: true,
                    ),
                    leading: const Icon(Icons.subtitles_outlined, size: 20),
                    title: const Text('字幕设置', style: titleStyle),
                  ),
                ),
                ListTile(
                  dense: true,
                  onTap: () async {
                    Get.back();
                    try {
                      final result = await FilePicker.pickFile(
                        type: .custom,
                        allowedExtensions: SubtitleUtils.exts,
                      );
                      if (result != null) {
                        final file = result.xFile;
                        final path = file.path;
                        final name = file.name;
                        final length = videoDetailCtr.subtitles.length;
                        await videoDetailCtr.loadFileSubtitle(
                          path: path,
                          fileName: name,
                        );
                        videoDetailCtr.subtitles.add(
                          Subtitle(
                            id: null,
                            lan: '',
                            lanDoc: name.split('.').firstOrNull ?? name,
                          ),
                        );
                        await videoDetailCtr.setSubtitle(length + 1);
                      }
                    } catch (e) {
                      SmartDialog.showToast('加载失败: $e');
                    }
                  },
                  leading: const Icon(Icons.file_open_outlined, size: 20),
                  title: const Text('加载字幕', style: titleStyle),
                ),
                if (!videoDetailCtr.isFileSource &&
                    videoDetailCtr.subtitles.isNotEmpty)
                  Builder(
                    builder: (itemCtx) => ListTile(
                      dense: true,
                      onTap: () => onExportSubtitle(
                        anchorContext: itemCtx,
                        openToLeft: true,
                      ),
                      leading: const Icon(Icons.download_outlined, size: 20),
                      title: const Text('保存字幕', style: titleStyle),
                    ),
                  ),
                if (plPlayerController.videoPlayerController case final player?)
                  Builder(
                    builder: (itemCtx) => ListTile(
                      dense: true,
                      title: const Text('播放信息', style: titleStyle),
                      leading: const Icon(Icons.info_outline, size: 20),
                      onTap: () => showPlayerInfo(
                        itemCtx,
                        player: player,
                        openToLeft: true,
                      ),
                    ),
                  ),
                ListTile(
                  dense: true,
                  onTap: () {
                    if (!Accounts.main.isLogin) {
                      SmartDialog.showToast('账号未登录');
                      return;
                    }
                    Get.back();
                    PageUtils.reportVideo(videoDetailCtr.aid);
                  },
                  leading: const Icon(Icons.error_outline, size: 20),
                  title: const Text('举报', style: titleStyle),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Future<void> showPlayerInfo(
    BuildContext context, {
    required Player player,
    bool openToLeft = false,
  }) async {
    // 鸿蒙 media_kit fork 的 getProperty 为异步
    final hwdec = await player.getProperty('hwdec-current');
    final volume = (await player.getProperty('volume')).subLength(3);
    showAnchoredGlassPopover(
      context: context,
      openToLeft: openToLeft,
      minWidth: 300,
      maxWidth: 380,
      builder: (context) {
        final state = player.state;
        final colorScheme = ColorScheme.of(context);
        return GlassAlertDialog(
          title: const Text('播放信息'),
          contentPadding: const EdgeInsets.fromLTRB(6, 12, 6, 0),
          content: Material(
            type: MaterialType.transparency,
            child: ListTileTheme(
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(11)),
              ),
              contentPadding: const .symmetric(horizontal: 12),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    ListTile(
                      dense: true,
                      title: const Text("Resolution"),
                      subtitle: Text('${state.width}x${state.height}'),
                      onTap: () => Utils.copyText(
                        'Resolution\n${state.width}x${state.height}',
                      ),
                    ),
                    ListTile(
                      dense: true,
                      title: const Text("VideoParams"),
                      subtitle: Text(state.videoParams.toString()),
                      onTap: () =>
                          Utils.copyText('VideoParams\n${state.videoParams}'),
                    ),
                    ListTile(
                      dense: true,
                      title: const Text("AudioParams"),
                      subtitle: Text(state.audioParams.toString()),
                      onTap: () =>
                          Utils.copyText('AudioParams\n${state.audioParams}'),
                    ),
                    ListTile(
                      dense: true,
                      title: const Text("Media"),
                      subtitle: Text(state.playlist.toString()),
                      onTap: () => Utils.copyText('Media\n${state.playlist}'),
                    ),
                    ListTile(
                      dense: true,
                      title: const Text("AudioTrack"),
                      subtitle: Text(state.track.audio.toString()),
                      onTap: () =>
                          Utils.copyText('AudioTrack\n${state.track.audio}'),
                    ),
                    ListTile(
                      dense: true,
                      title: const Text("VideoTrack"),
                      subtitle: Text(state.track.video.toString()),
                      onTap: () =>
                          Utils.copyText('VideoTrack\n${state.track.video}'),
                    ),
                    ListTile(
                      dense: true,
                      title: const Text("rate"),
                      subtitle: Text(state.rate.toString()),
                      onTap: () => Utils.copyText('rate\n${state.rate}'),
                    ),
                    ListTile(
                      dense: true,
                      title: const Text("Volume"),
                      subtitle: Text(volume),
                      onTap: () => Utils.copyText('Volume\n$volume'),
                    ),
                    ListTile(
                      dense: true,
                      title: const Text('hwdec'),
                      subtitle: Text(hwdec),
                      onTap: () => Utils.copyText('hwdec\n$hwdec'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: Get.back,
              child: Text(
                '确定',
                style: TextStyle(color: colorScheme.outline),
              ),
            ),
          ],
        );
      },
    );
  }

  /// 选择画质
  void showSetVideoQa({
    BuildContext? anchorContext,
    VoidCallback? onUpdated,
    bool openToLeft = false,
  }) {
    if (videoInfo.dash == null) {
      SmartDialog.showToast('当前视频不支持选择画质');
      return;
    }
    final VideoQuality? currentVideoQa = videoDetailCtr.currentVideoQa.value;
    if (currentVideoQa == null) return;

    final List<FormatItem> videoFormat = videoInfo.supportFormats!;
    final availableQa = videoInfo.dash!.video!.availableVideoQualities;

    Widget buildBody(BuildContext ctx) {
      final theme = Theme.of(ctx);
      final isDark = theme.brightness == Brightness.dark;
      return _glassPopoverCard(
        theme,
        maxHeight: 420,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 36,
                child: GestureDetector(
                  onTap: () => SmartDialog.showToast(
                    '标灰画质需要bilibili会员（已是会员？请关闭无痕模式）；4k和杜比视界播放效果可能不佳',
                  ),
                  child: Row(
                    spacing: 6,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('选择画质', style: titleStyle),
                      Icon(
                        Icons.info_outline,
                        size: 16,
                        color: theme.colorScheme.outline,
                      ),
                    ],
                  ),
                ),
              ),
              ...videoFormat.map((item) {
                final isCurr = currentVideoQa.code == item.quality;
                return ListTile(
                  dense: true,
                  selected: isCurr,
                  selectedTileColor: theme.colorScheme.primary.withValues(
                    alpha: isDark ? 0.22 : 0.12,
                  ),
                  onTap: () async {
                    if (isCurr) {
                      return;
                    }
                    Navigator.pop(ctx);
                    final int quality = item.quality!;
                    final newQa = VideoQuality.fromCode(quality);
                    videoDetailCtr
                      ..plPlayerController.cacheVideoQa = newQa.code
                      ..currentVideoQa.value = newQa
                      ..updatePlayer();
                    onUpdated?.call();

                    SmartDialog.showToast("画质已变为：${newQa.desc}");

                    // update
                    if (!plPlayerController.tempPlayerConf) {
                      setting.put(
                        await ConnectivityUtils.isWiFi
                            ? SettingBoxKey.defaultVideoQa
                            : SettingBoxKey.defaultVideoQaCellular,
                        quality,
                      );
                    }
                  },
                  // 可能包含会员解锁画质
                  enabled: availableQa.contains(item.quality),
                  title: Text(
                    item.newDesc!,
                    style: TextStyle(
                      fontWeight: isCurr ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  trailing: isCurr
                      ? Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: theme.colorScheme.primary,
                        )
                      : Text(
                          item.format!,
                          style: subTitleStyle,
                        ),
                );
              }),
            ],
          ),
        ),
      );
    }

    if (anchorContext != null) {
      showAnchoredGlassPopover<void>(
        context: anchorContext,
        openToLeft: openToLeft,
        minWidth: 260,
        maxWidth: 340,
        builder: (ctx) {
          final overrideTheme = this.theme;
          if (overrideTheme != null) {
            return Theme(
              data: overrideTheme,
              child: Builder(builder: buildBody),
            );
          }
          return buildBody(ctx);
        },
      );
    } else {
      showBottomSheet(
        (ctx, _) => Padding(
          padding: const EdgeInsets.all(12),
          child: buildBody(ctx),
        ),
      );
    }
  }

  /// 选择音质
  void showSetAudioQa({
    BuildContext? anchorContext,
    VoidCallback? onUpdated,
    bool openToLeft = false,
  }) {
    final AudioQuality currentAudioQa = videoDetailCtr.currentAudioQa!;
    final List<AudioItem> audio = videoInfo.dash!.audio!;

    Widget buildBody(BuildContext ctx) {
      final theme = Theme.of(ctx);
      final isDark = theme.brightness == Brightness.dark;
      return _glassPopoverCard(
        theme,
        maxHeight: 420,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(
                height: 36,
                child: Center(
                  child: Text('选择音质', style: titleStyle),
                ),
              ),
              ...audio.map((item) {
                final isCurr = currentAudioQa.code == item.id;
                return ListTile(
                  dense: true,
                  selected: isCurr,
                  selectedTileColor: theme.colorScheme.primary.withValues(
                    alpha: isDark ? 0.22 : 0.12,
                  ),
                  onTap: () async {
                    if (isCurr) {
                      return;
                    }
                    Navigator.pop(ctx);
                    final int quality = item.id;
                    final newQa = AudioQuality.fromCode(quality);
                    videoDetailCtr
                      ..plPlayerController.cacheAudioQa = newQa.code
                      ..currentAudioQa = newQa
                      ..updatePlayer();
                    onUpdated?.call();

                    SmartDialog.showToast("音质已变为：${newQa.desc}");

                    // update
                    if (!plPlayerController.tempPlayerConf) {
                      setting.put(
                        await ConnectivityUtils.isWiFi
                            ? SettingBoxKey.defaultAudioQa
                            : SettingBoxKey.defaultAudioQaCellular,
                        quality,
                      );
                    }
                  },
                  title: Text(
                    item.quality,
                    style: TextStyle(
                      fontWeight: isCurr ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    item.codecs!,
                    style: subTitleStyle,
                  ),
                  trailing: isCurr
                      ? Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: theme.colorScheme.primary,
                        )
                      : null,
                );
              }),
            ],
          ),
        ),
      );
    }

    if (anchorContext != null) {
      showAnchoredGlassPopover<void>(
        context: anchorContext,
        openToLeft: openToLeft,
        minWidth: 260,
        maxWidth: 340,
        builder: (ctx) {
          final overrideTheme = this.theme;
          if (overrideTheme != null) {
            return Theme(
              data: overrideTheme,
              child: Builder(builder: buildBody),
            );
          }
          return buildBody(ctx);
        },
      );
    } else {
      showBottomSheet(
        (ctx, _) => Padding(
          padding: const EdgeInsets.all(12),
          child: buildBody(ctx),
        ),
      );
    }
  }

  // 选择解码格式
  void showSetDecodeFormats({
    BuildContext? anchorContext,
    VoidCallback? onUpdated,
    bool openToLeft = false,
  }) {
    final firstCode = videoDetailCtr.firstVideo.quality.code;
    // 当前视频可用的解码格式
    final videoFormat = videoInfo.supportFormats!;

    final list = videoFormat.firstWhere((e) => e.quality == firstCode).codecs;
    if (list == null) {
      SmartDialog.showToast('当前视频不支持选择解码格式');
      return;
    }

    // 当前选中的解码格式
    final curCodecs = videoDetailCtr.currentDecodeFormats.codes;

    Widget buildBody(BuildContext ctx) {
      final theme = Theme.of(ctx);
      final isDark = theme.brightness == Brightness.dark;
      final colorScheme = theme.colorScheme;
      return _glassPopoverCard(
        theme,
        maxHeight: 420,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(
                height: 36,
                child: Center(
                  child: Text('选择解码格式', style: titleStyle),
                ),
              ),
              ...list.map((item) {
                final format = VideoDecodeFormatType.fromString(item);
                final isCurr = curCodecs.any(item.startsWith);
                return ListTile(
                  dense: true,
                  selected: isCurr,
                  selectedTileColor: colorScheme.primary.withValues(
                    alpha: isDark ? 0.22 : 0.12,
                  ),
                  onTap: () {
                    if (isCurr) return;
                    Navigator.pop(ctx);
                    videoDetailCtr
                      ..currentDecodeFormats = format
                      ..updatePlayer();
                    onUpdated?.call();
                    SmartDialog.showToast("解码已变为：${format.name}");
                  },
                  title: Text(
                    format.description,
                    style: TextStyle(
                      fontWeight: isCurr ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(item, style: subTitleStyle),
                  trailing: isCurr
                      ? Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: colorScheme.primary,
                        )
                      : null,
                );
              }),
            ],
          ),
        ),
      );
    }

    if (anchorContext != null) {
      showAnchoredGlassPopover<void>(
        context: anchorContext,
        openToLeft: openToLeft,
        minWidth: 260,
        maxWidth: 340,
        builder: (ctx) {
          final overrideTheme = this.theme;
          if (overrideTheme != null) {
            return Theme(
              data: overrideTheme,
              child: Builder(builder: buildBody),
            );
          }
          return buildBody(ctx);
        },
      );
    } else {
      showBottomSheet(
        (ctx, _) => Padding(
          padding: const EdgeInsets.all(12),
          child: buildBody(ctx),
        ),
      );
    }
  }

  void onExportSubtitle({
    BuildContext? anchorContext,
    bool openToLeft = false,
  }) {
    showAnchoredGlassPopover(
      context: anchorContext ?? context,
      openToLeft: openToLeft,
      minWidth: 260,
      maxWidth: 340,
      builder: (context) {
        SubtitleFormat format = .vtt;
        final subtitles = videoDetailCtr.subtitles;
        final secondary = ColorScheme.of(context).secondary;
        return GlassSimpleDialog(
          clipBehavior: .hardEdge,
          contentPadding: const .only(bottom: 12),
          titlePadding: const .fromLTRB(20, 20, 20, 12),
          title: Row(
            children: [
              const Expanded(child: Text('保存字幕')),
              const Text('格式: ', style: TextStyle(fontSize: 14)),
              Builder(
                builder: (fmtCtx) => Material(
                  type: MaterialType.transparency,
                  borderRadius: const BorderRadius.all(Radius.circular(10)),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                    onTap: () => showGlassActionMenu(
                      context: fmtCtx,
                      replaceActive: false,
                      minWidth: 112,
                      maxWidth: 160,
                      items: SubtitleFormat.values
                          .map(
                            (e) => GlassActionMenuItem(
                              label: e.label,
                              selected: e == format,
                              onTap: () {
                                format = e;
                                if (fmtCtx.mounted) {
                                  (fmtCtx as Element).markNeedsBuild();
                                }
                              },
                            ),
                          )
                          .toList(),
                    ),
                    child: Padding(
                      padding: const .symmetric(horizontal: 6, vertical: 5),
                      child: Text.rich(
                        style: .new(fontSize: 14, color: secondary),
                        TextSpan(
                          children: [
                            TextSpan(text: format.label),
                            WidgetSpan(
                              alignment: .middle,
                              child: Icon(
                                size: 14,
                                MdiIcons.unfoldMoreHorizontal,
                                color: secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          children: List.generate(subtitles.length, (i) {
            final item = subtitles[i];
            return DialogOption(
              onPressed: () async {
                Get.back();
                final url = item.subtitleUrl;
                if (url == null || url.isEmpty) return;
                try {
                  final Uint8List bytes;
                  switch (format) {
                    case .vtt || .srt:
                      var subtitle = format == .vtt
                          ? videoDetailCtr.vttSubtitles[i]?.id
                          : null;
                      if (subtitle == null) {
                        final res = await VideoHttp.getSubtitles(
                          url,
                          format: format,
                        );
                        if (res == null) return;
                        subtitle = res;
                        if (format == .vtt) {
                          videoDetailCtr.vttSubtitles[i] = (
                            isData: true,
                            id: res,
                          );
                        }
                      }
                      bytes = utf8.encode(subtitle);
                    case .json:
                      final res = await SubtitleUtils.getSubtitle(url);
                      if (res == null) return;
                      bytes = res;
                  }
                  final videoDetail = introController.videoDetail.value;
                  final name =
                      '${videoDetail.title}-${videoDetail.owner?.name}(${videoDetail.owner?.mid})-${videoDetailCtr.bvid}-${videoDetailCtr.cid.value}-${item.lanDoc}.${format.name}'
                          .replaceAll(
                            Platform.isWindows ? RegExp(r'[<>:/\\|?*"]') : '/',
                            '_',
                          );
                  // Reserved characters may not be used in file names. See: https://docs.microsoft.com/en-us/windows/win32/fileio/naming-a-file#naming-conventions
                  StorageUtils.saveBytes2File(name: name, bytes: bytes);
                } catch (e, s) {
                  Utils.reportError(e, s);
                  SmartDialog.showToast(e.toString());
                }
              },
              child: Text(item.lanDoc ?? item.lan),
            );
          }),
        );
      },
    );
  }

  double get subtitleFontScale => plPlayerController.subtitleFontScale;
  double get subtitleFontScaleFS => plPlayerController.subtitleFontScaleFS;
  int get subtitlePaddingH => plPlayerController.subtitlePaddingH;
  int get subtitlePaddingB => plPlayerController.subtitlePaddingB;
  double get subtitleBgOpacity => plPlayerController.subtitleBgOpacity;
  double get subtitleStrokeWidth => plPlayerController.subtitleStrokeWidth;
  int get subtitleFontWeight => plPlayerController.subtitleFontWeight;

  /// 字幕设置
  void showSetSubtitle({
    BuildContext? anchorContext,
    bool openToLeft = false,
  }) {
    Widget buildBody(
      BuildContext context,
      StateSetter setState, {
      required bool isPopover,
    }) {
        final theme = Theme.of(context);
        final sliderTheme = theme.sliderTheme;

        void updateStrokeWidth(double val) {
          plPlayerController
            ..subtitleStrokeWidth = val
            ..updateSubtitleStyle();
          setState(() {});
        }

        void updateOpacity(double val) {
          plPlayerController
            ..subtitleBgOpacity = DoubleExt(val).toPrecision(2)
            ..updateSubtitleStyle();
          setState(() {});
        }

        void updateBottomPadding(double val) {
          plPlayerController
            ..subtitlePaddingB = val.round()
            ..updateSubtitleStyle();
          setState(() {});
        }

        void updateHorizontalPadding(double val) {
          plPlayerController
            ..subtitlePaddingH = val.round()
            ..updateSubtitleStyle();
          setState(() {});
        }

        void updateFontScaleFS(double val) {
          plPlayerController
            ..subtitleFontScaleFS = val
            ..updateSubtitleStyle();
          setState(() {});
        }

        void updateFontScale(double val) {
          plPlayerController
            ..subtitleFontScale = val
            ..updateSubtitleStyle();
          setState(() {});
        }

        void updateFontWeight(double val) {
          plPlayerController
            ..subtitleFontWeight = val.toInt()
            ..updateSubtitleStyle();
          setState(() {});
        }

        final content = Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: ListView(
            shrinkWrap: isPopover,
            padding: const EdgeInsets.only(bottom: 12),
                children: [
                  const SizedBox(
                    height: 45,
                    child: Center(child: Text('字幕设置', style: titleStyle)),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '字体大小 ${(subtitleFontScale * 100).toStringAsFixed(1)}%',
                      ),
                      resetBtn(theme, '100.0%', () => updateFontScale(1.0)),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      top: 0,
                      bottom: 6,
                      left: 10,
                      right: 10,
                    ),
                    child: SliderTheme(
                      data: sliderTheme,
                      child: Slider(
                        min: 0.5,
                        max: 2.5,
                        value: subtitleFontScale,
                        divisions: 20,
                        label:
                            '${(subtitleFontScale * 100).toStringAsFixed(1)}%',
                        onChanged: updateFontScale,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '全屏字体大小 ${(subtitleFontScaleFS * 100).toStringAsFixed(1)}%',
                      ),
                      resetBtn(theme, '150.0%', () => updateFontScaleFS(1.5)),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      top: 0,
                      bottom: 6,
                      left: 10,
                      right: 10,
                    ),
                    child: SliderTheme(
                      data: sliderTheme,
                      child: Slider(
                        min: 0.5,
                        max: 2.5,
                        value: subtitleFontScaleFS,
                        divisions: 20,
                        label:
                            '${(subtitleFontScaleFS * 100).toStringAsFixed(1)}%',
                        onChanged: updateFontScaleFS,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('字体粗细 ${subtitleFontWeight + 1}（可能无法精确调节）'),
                      resetBtn(theme, 6, () => updateFontWeight(5)),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      top: 0,
                      bottom: 6,
                      left: 10,
                      right: 10,
                    ),
                    child: SliderTheme(
                      data: sliderTheme,
                      child: Slider(
                        min: 0,
                        max: 8,
                        value: subtitleFontWeight.toDouble(),
                        divisions: 8,
                        label: '${subtitleFontWeight + 1}',
                        onChanged: updateFontWeight,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('描边粗细 $subtitleStrokeWidth'),
                      resetBtn(theme, 2.0, () => updateStrokeWidth(2.0)),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      top: 0,
                      bottom: 6,
                      left: 10,
                      right: 10,
                    ),
                    child: SliderTheme(
                      data: sliderTheme,
                      child: Slider(
                        min: 0,
                        max: 5,
                        value: subtitleStrokeWidth,
                        divisions: 10,
                        label: '$subtitleStrokeWidth',
                        onChanged: updateStrokeWidth,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('左右边距 $subtitlePaddingH'),
                      resetBtn(theme, 24, () => updateHorizontalPadding(24)),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      top: 0,
                      bottom: 6,
                      left: 10,
                      right: 10,
                    ),
                    child: SliderTheme(
                      data: sliderTheme,
                      child: Slider(
                        min: 0,
                        max: 100,
                        value: subtitlePaddingH.toDouble(),
                        divisions: 100,
                        label: '$subtitlePaddingH',
                        onChanged: updateHorizontalPadding,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('底部边距 $subtitlePaddingB'),
                      resetBtn(theme, 24, () => updateBottomPadding(24)),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      top: 0,
                      bottom: 6,
                      left: 10,
                      right: 10,
                    ),
                    child: SliderTheme(
                      data: sliderTheme,
                      child: Slider(
                        min: 0,
                        max: 200,
                        value: subtitlePaddingB.toDouble(),
                        divisions: 200,
                        label: '$subtitlePaddingB',
                        onChanged: updateBottomPadding,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('背景不透明度 ${(subtitleBgOpacity * 100).toInt()}%'),
                      resetBtn(theme, '67%', () => updateOpacity(0.67)),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      top: 0,
                      bottom: 6,
                      left: 10,
                      right: 10,
                    ),
                    child: SliderTheme(
                      data: sliderTheme,
                      child: Slider(
                        min: 0,
                        max: 1,
                        value: subtitleBgOpacity,
                        onChanged: updateOpacity,
                      ),
                    ),
                  ),
                ],
              ),
            );
        if (isPopover) {
          return _glassPopoverCard(theme, maxHeight: 460, child: content);
        }
        return Padding(
          padding: const EdgeInsets.all(12),
          child: _glassSheetCard(theme, child: content),
        );
    }

    final Future<void>? future = anchorContext != null
        ? showAnchoredGlassPopover<void>(
            context: anchorContext,
            openToLeft: openToLeft,
            minWidth: 300,
            maxWidth: 380,
            builder: (_) => StatefulBuilder(
              builder: (ctx, setState) {
                final overrideTheme = this.theme;
                if (overrideTheme != null) {
                  return Theme(
                    data: overrideTheme,
                    child: Builder(
                      builder: (themedCtx) =>
                          buildBody(themedCtx, setState, isPopover: true),
                    ),
                  );
                }
                return buildBody(ctx, setState, isPopover: true);
              },
            ),
          )
        : showBottomSheet(
            padding: () => isFullScreen ? const .only(bottom: 70) : .zero,
            (context, setState) =>
                buildBody(context, setState, isPopover: false),
          );

    future?.whenComplete(plPlayerController.putSubtitleSettings);
  }

  void showDanmakuPool({
    BuildContext? anchorContext,
    bool openToLeft = false,
  }) {
    final ctr = plPlayerController.danmakuController;
    if (ctr == null) return;

    Widget buildBody(
      BuildContext context,
      StateSetter setState, {
      required bool isPopover,
    }) {
      final theme = Theme.of(context);
      final body = Column(
        mainAxisSize: isPopover ? MainAxisSize.min : MainAxisSize.max,
        children: [
          Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: theme.colorScheme.outline.withValues(alpha: 0.1),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('弹幕列表', style: titleStyle),
                iconButton(
                  onPressed: () => setState(() {}),
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          ),
          Flexible(
            child: Material(
              type: .transparency,
              clipBehavior: .hardEdge,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: CustomScrollView(
                  shrinkWrap: isPopover,
                  slivers: [
                    ?_buildDanmakuList(ctr.staticDanmaku.nonNulls.toList()),
                    ?_buildDanmakuList(
                      ctr.scrollDanmaku.expand((e) => e).toList(),
                    ),
                    ?_buildDanmakuList(ctr.specialDanmaku.toList()),
                    const SliverToBoxAdapter(child: SizedBox(height: 10)),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
      if (isPopover) {
        return _glassPopoverCard(theme, maxHeight: 420, child: body);
      }
      return _glassSheetCard(
        theme,
        margin: const EdgeInsets.all(12),
        child: body,
      );
    }

    if (anchorContext != null) {
      showAnchoredGlassPopover<void>(
        context: anchorContext,
        openToLeft: openToLeft,
        minWidth: 300,
        maxWidth: 380,
        builder: (_) => StatefulBuilder(
          builder: (ctx, setState) {
            final overrideTheme = this.theme;
            if (overrideTheme != null) {
              return Theme(
                data: overrideTheme,
                child: Builder(
                  builder: (themedCtx) =>
                      buildBody(themedCtx, setState, isPopover: true),
                ),
              );
            }
            return buildBody(ctx, setState, isPopover: true);
          },
        ),
      );
    } else {
      showBottomSheet(
        (context, setState) => buildBody(context, setState, isPopover: false),
      );
    }
  }

  Widget? _buildDanmakuList(List<DanmakuItem<DanmakuExtra>> list) {
    if (list.isEmpty) return null;

    return SliverList.builder(
      itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];
        final extra = item.content.extra! as VideoDanmaku;
        return ListTile(
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14),
          onLongPress: () => Utils.copyText(item.content.text),
          title: Text(
            item.content.text,
            style: const TextStyle(fontSize: 14),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Builder(
                builder: (context) => Stack(
                  clipBehavior: Clip.none,
                  children: [
                    iconButton(
                      onPressed: () async {
                        if (await HeaderControl.likeDanmaku(
                              extra,
                              plPlayerController.cid!,
                            ) &&
                            context.mounted) {
                          (context as Element).markNeedsBuild();
                        }
                      },
                      icon: extra.isLike
                          ? const Icon(CustomIcons.player_dm_tip_like_solid)
                          : const Icon(CustomIcons.player_dm_tip_like),
                    ),
                    if (extra.like > 0)
                      Positioned(
                        left: 24.5,
                        top: 1.5,
                        child: Text(
                          extra.like.toString(),
                          style: const TextStyle(
                            fontSize: 10.5,
                            letterSpacing: 0,
                            // fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (item.content.selfSend)
                iconButton(
                  onPressed: () => HeaderControl.deleteDanmaku(
                    extra.id,
                    plPlayerController.cid!,
                  ).then((_) => item.expired = true),
                  icon: const Icon(CustomIcons.player_dm_tip_recall),
                )
              else
                iconButton(
                  onPressed: () => HeaderControl.reportDanmaku(
                    context,
                    extra: extra,
                    ctr: plPlayerController,
                  ),
                  icon: const Icon(CustomIcons.player_dm_tip_back),
                ),
            ],
          ),
        );
      },
    );
  }

  late final isFileSource = videoDetailCtr.isFileSource;

  static const btnWidth = 40.0;
  static const btnHeight = 34.0;
  static final btnStyle = ButtonStyle(
    padding: const WidgetStatePropertyAll(.zero),
    shape: const WidgetStatePropertyAll(StadiumBorder()),
    overlayColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.pressed)) {
        return Colors.white.withValues(alpha: 0.24);
      }
      if (states.contains(WidgetState.hovered)) {
        return Colors.white.withValues(alpha: 0.16);
      }
      return Colors.transparent;
    }),
  );

  @override
  Widget build(BuildContext context) {
    final isFullScreen = this.isFullScreen;
    final isLarge =
        MediaQuery.sizeOf(context).shortestSide >= 600 || isFullScreen;
    final double btnWidth = isLarge ? 46.0 : 40.0;
    final double btnHeight = isLarge ? 40.0 : 34.0;
    final isFSOrPip = isFullScreen || plPlayerController.isDesktopPip;
    final showFSActionItem =
        !isFileSource && plPlayerController.showFSActionItem && isFSOrPip;
    showCurrTimeIfNeeded(isFullScreen);

    Widget? title;
    if (introController.videoDetail.value.title != null &&
        (isFullScreen ||
            ((!horizontalScreen || plPlayerController.isDesktopPip) &&
                !isPortrait))) {
      title = Padding(
        key: titleKey,
        padding: isPortrait
            ? EdgeInsets.zero
            : const EdgeInsets.only(right: 10),
        child: Obx(
          () {
            final videoDetail = introController.videoDetail.value;
            final String title;
            if (isFileSource || videoDetail.videos == 1) {
              title = videoDetail.title!;
            } else {
              title =
                  videoDetail.pages
                      ?.firstWhereOrNull(
                        (e) => e.cid == videoDetailCtr.cid.value,
                      )
                      ?.part ??
                  videoDetail.title!;
            }
            return MarqueeText(
              title,
              spacing: 30,
              velocity: 30,
              strutStyle: const StrutStyle(fontSize: 16, leading: 0),
              style: const TextStyle(color: Colors.white, fontSize: 16),
              provider: effectiveProvider,
            );
          },
        ),
      );
      if (introController.isShowOnlineTotal) {
        title = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            title,
            Obx(
              () => Text(
                '${introController.total.value}人正在看',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        );
      }
    }

    Widget buildGlassCapsule(Widget child) => MouseRegion(
      onHover: (event) {
        if (event.kind == PointerDeviceKind.mouse) {
          plPlayerController.setControlsHovered(true);
        }
      },
      onExit: (_) => plPlayerController.setControlsHovered(false),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(22)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: isLarge ? 6 : 4,
              vertical: isLarge ? 3 : 2,
            ),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.36),
              borderRadius: const BorderRadius.all(Radius.circular(22)),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
                width: 0.8,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );

    return AppBar(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      primary: false,
      automaticallyImplyLeading: false,
      toolbarHeight: showFSActionItem ? (isLarge ? 124 : 112) : (isLarge ? 58 : null),
      flexibleSpace: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: buildGlassCapsule(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: btnWidth,
                          height: btnHeight,
                          child: IconButton(
                            style: btnStyle,
                            icon: Icon(
                              FontAwesomeIcons.arrowLeft,
                              size: isLarge ? 18 : 15,
                              color: Colors.white,
                            ),
                            onPressed: () => plPlayerController
                                .onPopInvokedWithResult(false, null),
                          ),
                        ),
                        if (!plPlayerController.isDesktopPip &&
                            (!isFullScreen || !isPortrait))
                          SizedBox(
                            width: btnWidth,
                            height: btnHeight,
                            child: IconButton(
                              style: btnStyle,
                              icon: const Icon(
                                FontAwesomeIcons.house,
                                size: 15,
                                color: Colors.white,
                              ),
                              onPressed: plPlayerController.onCloseAll,
                            ),
                          ),
                        if (title != null) ...[
                          const SizedBox(width: 4),
                          Flexible(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: title,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                buildGlassCapsule(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                // show current datetime
                ...?timeBatteryWidgets,
                if (PlatformUtils.isDesktop && !plPlayerController.isDesktopPip)
                  Obx(() {
                    final isAlwaysOnTop =
                        plPlayerController.isAlwaysOnTop.value;
                    return SizedBox(
                      width: btnWidth,
                      height: btnHeight,
                      child: IconButton(
                        style: btnStyle,
                        onPressed: () =>
                            plPlayerController.setAlwaysOnTop(!isAlwaysOnTop),
                        icon: isAlwaysOnTop
                            ? const Icon(
                                size: 19,
                                Icons.push_pin,
                                color: Colors.white,
                              )
                            : const Icon(
                                size: 19,
                                Icons.push_pin_outlined,
                                color: Colors.white,
                              ),
                      ),
                    );
                  }),
                if (!isFileSource) ...[
                  if (!isFSOrPip) ...[
                    if (videoDetailCtr.isUgc)
                      SizedBox(
                        width: btnWidth,
                        height: btnHeight,
                        child: IconButton(
                          style: btnStyle,
                          onPressed: videoDetailCtr.toAudioPage,
                          icon: const Icon(
                            Icons.headphones_outlined,
                            size: 19,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    SizedBox(
                      width: btnWidth,
                      height: btnHeight,
                      child: IconButton(
                        style: btnStyle,
                        onPressed: videoDetailCtr.onCast,
                        icon: const Icon(
                          Icons.cast,
                          size: 19,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                  if (kDebugMode || plPlayerController.enableSponsorBlock)
                    SizedBox(
                      width: btnWidth,
                      height: btnHeight,
                      child: IconButton(
                        style: btnStyle,
                        onPressed: () => videoDetailCtr.onBlock(context),
                        icon: Icon(
                          CustomIcons.shield_play_arrow,
                          size: isLarge ? 23 : 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
                if (plPlayerController.enableBlock)
                  Obx(
                    () => videoDetailCtr.segmentProgressList.isNotEmpty
                        ? SizedBox(
                            width: btnWidth,
                            height: btnHeight,
                            child: IconButton(
                              style: btnStyle,
                              onPressed: videoDetailCtr.showSBDetail,
                              icon: const Icon(
                                MdiIcons.advertisements,
                                size: 19,
                                color: Colors.white,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                if (!isPortrait || isFullScreen || PlatformUtils.isDesktop) ...[
                  SizedBox(
                    width: btnWidth,
                    height: btnHeight,
                    child: IconButton(
                      style: btnStyle,
                      onPressed: videoDetailCtr.showShootDanmakuSheet,
                      icon: const Icon(
                        Icons.comment_outlined,
                        size: 19,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: btnWidth,
                    height: btnHeight,
                    child: Obx(
                      () {
                        final enableShowDanmaku =
                            plPlayerController.enableShowDanmaku.value;
                        return IconButton(
                          style: btnStyle,
                          onPressed: () {
                            final newVal = !enableShowDanmaku;
                            plPlayerController.enableShowDanmaku.value = newVal;
                            if (!plPlayerController.tempPlayerConf) {
                              setting.put(
                                SettingBoxKey.enableShowDanmaku,
                                newVal,
                              );
                            }
                          },
                          icon: enableShowDanmaku
                              ? const Icon(
                                  size: 20,
                                  CustomIcons.dm_on,
                                  color: Colors.white,
                                )
                              : const Icon(
                                  size: 20,
                                  CustomIcons.dm_off,
                                  color: Colors.white,
                                ),
                        );
                      },
                    ),
                  ),
                ],
                SizedBox(
                  width: btnWidth,
                  height: btnHeight,
                  child: IconButton(
                    style: btnStyle,
                    onPressed: showSetDanmaku,
                    icon: Icon(
                      size: isLarge ? 23 : 20,
                      CustomIcons.dm_settings,
                      color: Colors.white,
                    ),
                  ),
                ),
                if (Platform.isAndroid ||
                    OS.isHarmony ||
                    (Platform.isIOS && IOSPipHelper.isAvailable) ||
                    (PlatformUtils.isDesktop && !isFullScreen))
                  SizedBox(
                    width: btnWidth,
                    height: btnHeight,
                    child: IconButton(
                      style: btnStyle,
                      onPressed: () async {
                        if (PlatformUtils.isDesktop && !OS.isHarmony) {
                          plPlayerController.toggleDesktopPip();
                          return;
                        }
                        if (Platform.isIOS) {
                          plPlayerController.enterPip();
                          return;
                        }
                        if (await Floating().isPipAvailable) {
                          if (context.mounted &&
                              !videoPlayerServiceHandler!
                                  .enableBackgroundPlay) {
                            final theme = Theme.of(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Column(
                                  children: [
                                    const Row(
                                      children: [
                                        Icon(
                                          Icons.check,
                                          color: Colors.green,
                                        ),
                                        SizedBox(width: 10),
                                        Text(
                                          '画中画',
                                          style: TextStyle(
                                            fontSize: 15,
                                            height: 1.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    const Text(
                                      '建议开启【后台音频服务】\n'
                                      '避免画中画没有暂停按钮',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        height: 1.5,
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        TextButton(
                                          style: ButtonStyle(
                                            foregroundColor:
                                                WidgetStatePropertyAll(
                                                  theme
                                                      .snackBarTheme
                                                      .actionTextColor,
                                                ),
                                          ),
                                          onPressed: () {
                                            plPlayerController
                                                .setBackgroundPlay(true);
                                            SmartDialog.showToast(
                                              "请重新载入本页面刷新",
                                            );
                                          },
                                          child: const Text('启用后台音频服务'),
                                        ),
                                        const SizedBox(width: 10),
                                        TextButton(
                                          style: ButtonStyle(
                                            foregroundColor:
                                                WidgetStatePropertyAll(
                                                  theme
                                                      .snackBarTheme
                                                      .actionTextColor,
                                                ),
                                          ),
                                          onPressed: () {},
                                          child: const Text('不启用'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                duration: const Duration(seconds: 2),
                                showCloseIcon: true,
                              ),
                            );
                            await Future.delayed(const Duration(seconds: 3));
                          }
                          if (!context.mounted) return;
                          final status = await plPlayerController.enterPip();
                          if (OS.isHarmony &&
                              status == PiPStatus.unavailable) {
                            // 系统小窗（自由窗口）内画中画无法启动，插件会拒绝
                            SmartDialog.showToast('当前处于系统小窗，无法进入画中画');
                          }
                        }
                      },
                      icon: Icon(
                        Icons.picture_in_picture_outlined,
                        size: isLarge ? 22 : 19,
                        color: Colors.white,
                      ),
                    ),
                  ),
                SizedBox(
                  width: btnWidth,
                  height: btnHeight,
                  child: IconButton(
                    style: btnStyle,
                    onPressed: showSettingSheet,
                    icon: Icon(
                      Icons.more_vert_outlined,
                      size: isLarge ? 23 : 19,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
                ),
              ],
            ),
          ),
          if (showFSActionItem)
            Row(
              mainAxisAlignment: .end,
              crossAxisAlignment: .start,
              children: [
                SizedBox(
                  width: btnWidth,
                  height: btnHeight,
                  child: Obx(
                    () => ActionItem(
                      expand: false,
                      icon: const Icon(
                        FontAwesomeIcons.thumbsUp,
                        color: Colors.white,
                      ),
                      selectIcon: const Icon(FontAwesomeIcons.solidThumbsUp),
                      selectStatus: introController.hasLike.value,
                      semanticsLabel: '点赞',
                      animation: introController.tripleAnimation,
                      onStartTriple: () {
                        plPlayerController.tripling = true;
                        introController.onStartTriple();
                      },
                      onCancelTriple: ([bool isTapUp = false]) {
                        plPlayerController
                          ..tripling = false
                          ..hideTaskControls();
                        introController.onCancelTriple(isTapUp);
                      },
                    ),
                  ),
                ),
                SizedBox(
                  width: btnWidth,
                  height: btnHeight,
                  child: Obx(
                    () => ActionItem(
                      expand: false,
                      animation: introController.tripleAnimation,
                      icon: const Icon(
                        FontAwesomeIcons.b,
                        color: Colors.white,
                      ),
                      selectIcon: const Icon(FontAwesomeIcons.b),
                      onTap: introController.actionCoinVideo,
                      selectStatus: introController.hasCoin,
                      semanticsLabel: '投币',
                    ),
                  ),
                ),
                SizedBox(
                  width: btnWidth,
                  height: btnHeight,
                  child: Obx(
                    () => ActionItem(
                      expand: false,
                      animation: introController.tripleAnimation,
                      icon: const Icon(
                        FontAwesomeIcons.star,
                        color: Colors.white,
                      ),
                      selectIcon: const Icon(FontAwesomeIcons.solidStar),
                      onTap: () => introController.showFavBottomSheet(context),
                      onLongPress: () => introController.showFavBottomSheet(
                        context,
                        isLongPress: true,
                      ),
                      selectStatus: introController.hasFav.value,
                      semanticsLabel: '收藏',
                    ),
                  ),
                ),
                SizedBox(
                  width: btnWidth,
                  height: btnHeight,
                  child: ActionItem(
                    expand: false,
                    icon: const Icon(CustomIcons.download, color: Colors.white),
                    onTap: () => videoDetailCtr.onDownload(context),
                    text: '缓存',
                    semanticsLabel: '缓存',
                  ),
                ),
                SizedBox(
                  width: btnWidth,
                  height: btnHeight,
                  child: ActionItem(
                    expand: false,
                    icon: const Icon(
                      FontAwesomeIcons.shareFromSquare,
                      color: Colors.white,
                    ),
                    onTap: () => introController.actionShareVideo(context),
                    semanticsLabel: '分享',
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _RipperStatsDialog extends StatefulWidget {
  const _RipperStatsDialog({required this.plPlayerController});

  final PlPlayerController plPlayerController;

  @override
  State<_RipperStatsDialog> createState() => _RipperStatsDialogState();
}

class _RipperStatsDialogState extends State<_RipperStatsDialog> {
  Timer? _timer;
  RipperStatsSnapshot? _stats;

  @override
  void initState() {
    super.initState();
    _stats = widget.plPlayerController.ripperStats;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _stats = widget.plPlayerController.ripperStats;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  static String _fmtSpeed(double bps) {
    if (bps <= 0) return '-';
    if (bps >= 1024 * 1024) {
      return '${(bps / (1024 * 1024)).toStringAsFixed(2)} MB/s';
    }
    return '${(bps / 1024).toStringAsFixed(0)} KB/s';
  }

  static String _fmtBytes(int bytes) {
    if (bytes <= 0) return '0 MB';
    if (bytes >= 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  static String _routeLabel(RipperStatsSnapshot s) {
    if (s.hasCustomHosts) return '自定义节点';
    return s.overseas ? '海外节点' : '大陆节点';
  }

  static (Color, String) _nodeBadge(RipperNodeStats n) {
    return switch (n.status) {
      RipperNodeStatus.active => (
        const Color(0xFF34C759),
        _fmtSpeed(n.speedBps),
      ),
      RipperNodeStatus.idle => (const Color(0xFF8E8E93), '待测'),
      RipperNodeStatus.cooldown => (
        const Color(0xFFFF9F0A),
        '冷却 ${n.cooldownSeconds}s',
      ),
      RipperNodeStatus.banned => (const Color(0xFFFF453A), '已拉黑'),
    };
  }

  String _buildDiagnosticText(RipperStatsSnapshot s) {
    final buf = StringBuffer()
      ..writeln('线程撕裂者实时状态')
      ..writeln(
        '线路: ${_routeLabel(s)} | 线程: ${s.activeRequests}/${s.targetThreads} (${s.autoConcurrency ? "自动" : "固定"})',
      )
      ..writeln(
        '实时总速: ${_fmtSpeed(s.totalBps)} | 单连均速: ${_fmtSpeed(s.connectionBps)} | 首包: ${s.headMs > 0 ? "${s.headMs.round()} ms" : "-"} | 已加速: ${_fmtBytes(s.totalBytes)}',
      )
      ..writeln('节点状态 (${s.usableNodeCount}/${s.nodes.length} 可用):');
    for (final n in s.nodes) {
      final (_, badge) = _nodeBadge(n);
      final failPart = n.failures > 0 ? ' (失败${n.failures})' : '';
      buf.writeln('- ${n.host}: $badge$failPart');
    }
    return buf.toString().trimRight();
  }

  Widget _metricPill(ThemeData theme, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: const BorderRadius.all(Radius.circular(10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: theme.colorScheme.outline,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stats = _stats;
    return GlassAlertDialog(
      title: const Text('线程撕裂者状态'),
      content: SizedBox(
        width: 340,
        child: stats == null
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  '当前视频未启用多线程代理（直连播放或本地缓存）。',
                  style: TextStyle(
                    fontSize: 13,
                    color: theme.colorScheme.outline,
                  ),
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _metricPill(theme, '实时总速', _fmtSpeed(stats.totalBps)),
                      _metricPill(
                        theme,
                        stats.autoConcurrency ? '并发 (自动)' : '并发 (固定)',
                        '${stats.activeRequests} / ${stats.targetThreads}',
                      ),
                      _metricPill(theme, '单连均速', _fmtSpeed(stats.connectionBps)),
                      _metricPill(
                        theme,
                        '首包延迟',
                        stats.headMs > 0 ? '${stats.headMs.round()} ms' : '-',
                      ),
                      _metricPill(theme, '已加速流量', _fmtBytes(stats.totalBytes)),
                      _metricPill(theme, '线路模式', _routeLabel(stats)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'CDN 节点（可用 ${stats.usableNodeCount} / 共 ${stats.nodes.length}）',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 240),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: stats.nodes.length,
                      separatorBuilder: (_, _) => Divider(
                        height: 1,
                        color: theme.colorScheme.outline.withValues(alpha: 0.12),
                      ),
                      itemBuilder: (_, index) {
                        final node = stats.nodes[index];
                        final (dotColor, badgeText) = _nodeBadge(node);
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: dotColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  node.host,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                node.failures > 0
                                    ? '$badgeText · 错${node.failures}'
                                    : badgeText,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: dotColor,
                                  fontWeight: FontWeight.w500,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
      actions: [
        if (stats != null)
          TextButton(
            onPressed: () => Utils.copyText(_buildDiagnosticText(stats)),
            child: const Text('复制诊断'),
          ),
        TextButton(
          onPressed: Get.back,
          child: const Text('关闭'),
        ),
      ],
    );
  }
}
