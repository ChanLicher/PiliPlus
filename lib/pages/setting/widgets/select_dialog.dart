import 'package:PiliPlus/common/widgets/glass_menu_route.dart';
import 'package:PiliPlus/pages/setting/settings_third_pane.dart';
import 'dart:ui' show ImageFilter;
import 'dart:async';

import 'package:PiliPlus/http/browser_ua.dart';
import 'package:PiliPlus/http/constants.dart';
import 'package:PiliPlus/http/video.dart';
import 'package:PiliPlus/models/common/video/base_quality.dart';
import 'package:PiliPlus/models/common/video/cdn_type.dart';
import 'package:PiliPlus/models/common/video/video_type.dart';
import 'package:PiliPlus/models/video/play/url.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/video_utils.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';

class SelectDialog<T> extends StatelessWidget {
  final T? value;
  final String title;
  final List<(T, String)> values;
  final Widget? Function(BuildContext context, int index, T value)?
  subtitleBuilder;
  final bool toggleable;

  const SelectDialog({
    super.key,
    this.value,
    required this.values,
    required this.title,
    this.subtitleBuilder,
    this.toggleable = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final titleMedium = theme.textTheme.titleMedium!;
    const dialogRadius = BorderRadius.all(Radius.circular(22));
    final anchored = AnchoredPopoverScope.isAnchored(context);
    final thirdPane = SettingsThirdPaneScope.maybeOf(context);
    final hideTitle =
        thirdPane != null && thirdPane.matchesSourceTitle(title);
    final card = ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: anchored
              ? double.infinity
              : (subtitleBuilder != null ? 360 : 320),
          maxHeight: anchored
              ? double.infinity
              : MediaQuery.sizeOf(context).height * 0.72,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: dialogRadius,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.44 : 0.16),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: dialogRadius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1D1E22).withValues(alpha: 0.82)
                      : Colors.white.withValues(alpha: 0.88),
                  borderRadius: dialogRadius,
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.14)
                        : Colors.white.withValues(alpha: 0.94),
                    width: 0.9,
                  ),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!hideTitle)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                          child: Text(
                            title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      else
                        const SizedBox(height: 8),
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: List.generate(
                              values.length,
                              (index) {
                                final item = values[index];
                                final isSelected = item.$1 == value;
                                final sub = subtitleBuilder?.call(
                                  context,
                                  index,
                                  item.$1,
                                );
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 1.5,
                                  ),
                                  child: Material(
                                    type: MaterialType.transparency,
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(11),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: InkWell(
                                      borderRadius: const BorderRadius.all(
                                        Radius.circular(11),
                                      ),
                                      hoverColor:
                                          (isDark ? Colors.white : Colors.black)
                                              .withValues(alpha: 0.08),
                                      splashColor:
                                          (isDark ? Colors.white : Colors.black)
                                              .withValues(alpha: 0.12),
                                      onTap: () => Navigator.of(context).pop(
                                        toggleable && isSelected
                                            ? null
                                            : item.$1,
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 10,
                                        ),
                                        decoration: isSelected
                                            ? BoxDecoration(
                                                color: theme.colorScheme.primary
                                                    .withValues(
                                                      alpha: isDark
                                                          ? 0.22
                                                          : 0.12,
                                                    ),
                                                borderRadius:
                                                    const BorderRadius.all(
                                                      Radius.circular(11),
                                                    ),
                                              )
                                            : null,
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    item.$2,
                                                    style: titleMedium.copyWith(
                                                      fontSize: 14,
                                                      fontWeight: isSelected
                                                          ? FontWeight.w600
                                                          : FontWeight.w500,
                                                      color: isSelected
                                                          ? theme
                                                                .colorScheme
                                                                .primary
                                                          : theme
                                                                .colorScheme
                                                                .onSurface,
                                                    ),
                                                  ),
                                                  if (sub != null) ...[
                                                    const SizedBox(height: 2),
                                                    DefaultTextStyle.merge(
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color: theme
                                                            .colorScheme
                                                            .outline,
                                                      ),
                                                      child: sub,
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                            if (isSelected)
                                              Icon(
                                                Icons.check_rounded,
                                                size: 18,
                                                color:
                                                    theme.colorScheme.primary,
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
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
      );
    if (anchored) {
      return Material(
        type: MaterialType.transparency,
        child: card,
      );
    }
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: card,
    );
  }
}

class CdnSelectDialog extends StatefulWidget {
  final BaseItem? sample;

  const CdnSelectDialog({
    super.key,
    this.sample,
  });

  @override
  State<CdnSelectDialog> createState() => _CdnSelectDialogState();
}

class _CdnSelectDialogState extends State<CdnSelectDialog> {
  late final List<ValueNotifier<String?>> _cdnResList;
  late final List<CancelToken?> _tokens;
  late final bool _cdnSpeedTest;

  @override
  void initState() {
    _cdnSpeedTest = Pref.cdnSpeedTest;
    if (_cdnSpeedTest) {
      _dio =
          Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
              ),
            )
            ..options.headers = {
              'user-agent': BrowserUa.pc,
              'referer': HttpString.baseUrl,
            };
      final length = CDNService.values.length;
      _cdnResList = List.generate(
        length,
        (_) => ValueNotifier<String?>(null),
      );
      _tokens = List.generate(length, (_) => CancelToken());
      _startSpeedTest();
    }
    super.initState();
  }

  @override
  void dispose() {
    if (_cdnSpeedTest) {
      for (final e in _tokens) {
        e?.cancel();
      }
      for (final notifier in _cdnResList) {
        notifier.dispose();
      }
      _dio.close(force: true);
    }
    super.dispose();
  }

  Future<BaseItem> _getSampleUrl() async {
    final result = await VideoHttp.videoUrl(
      cid: 196018899,
      bvid: 'BV1fK4y1t7hj',
      qn: VideoQuality.high1080.code,
      tryLook: false,
      videoType: VideoType.ugc,
    );
    final item = result.dataOrNull?.dash?.video?.first;
    if (item == null) throw Exception('无法获取视频流');
    return item;
  }

  Future<void> _startSpeedTest() async {
    try {
      final videoItem = widget.sample ?? await _getSampleUrl();
      await _testAllCdnServices(videoItem);
    } catch (e) {
      if (kDebugMode) debugPrint('CDN speed test failed: $e');
    }
  }

  Future<void> _testAllCdnServices(BaseItem videoItem) async {
    for (final item in CDNService.values) {
      if (!mounted) break;
      await _testSingleCdn(item, videoItem);
    }
  }

  Future<void> _testSingleCdn(CDNService item, BaseItem videoItem) async {
    try {
      final cdnUrl = VideoUtils.getCdnUrl(
        videoItem.playUrls,
        defaultCDNService: item,
      );
      await _measureDownloadSpeed(cdnUrl, item.index);
    } catch (e) {
      _handleSpeedTestError(e, item.index);
    }
  }

  late final Dio _dio;

  Future<void> _measureDownloadSpeed(String url, int index) async {
    const maxSize = 8 * 1024 * 1024;
    const timeoutUs = 15 * Duration.microsecondsPerSecond;
    int downloaded = 0;

    final cancelToken = _tokens[index];
    // 单调时钟：DateTime.now() 会被 NTP 校时 / 时区调整干扰
    final watch = Stopwatch()..start();
    // 首包时刻与首包时已收到的字节数：把建连与首包等待排除在速率的分母之外，
    // 否则 TTFB 会被算进耗时，系统性低估吞吐
    int? firstByteUs;
    int firstByteBytes = 0;

    void onClose() {
      cancelToken?.cancel();
      _tokens[index] = null;
    }

    await _dio.get(
      url,
      cancelToken: cancelToken,
      onReceiveProgress: (count, total) {
        // onClose 之后仍可能收到若干回调，此时结果已定，不要用更差的窗口覆盖
        if (!mounted || _tokens[index] == null) {
          return;
        }

        final elapsedUs = watch.elapsedMicroseconds;
        if (firstByteUs == null && count > 0) {
          firstByteUs = elapsedUs;
          firstByteBytes = count;
        }

        downloaded = count;

        if (elapsedUs > timeoutUs) {
          onClose();
          if (downloaded > 0) {
            _updateSpeedResult(
              index,
              downloaded: downloaded,
              elapsedUs: elapsedUs,
              firstByteUs: firstByteUs,
              firstByteBytes: firstByteBytes,
              truncated: true,
            );
            downloaded = 0;
          } else {
            throw TimeoutException('测速超时');
          }
        } else if (downloaded >= maxSize) {
          onClose();
          _updateSpeedResult(
            index,
            downloaded: downloaded,
            elapsedUs: elapsedUs,
            firstByteUs: firstByteUs,
            firstByteBytes: firstByteBytes,
            truncated: false,
          );
          downloaded = 0;
        }
      },
    );
  }

  void _updateSpeedResult(
    int index, {
    required int downloaded,
    required int elapsedUs,
    required int? firstByteUs,
    required int firstByteBytes,
    required bool truncated,
  }) {
    // 优先用「首包之后」的窗口计算；样本不足时回退到整段请求
    var bytes = downloaded - firstByteBytes;
    var windowUs = firstByteUs == null ? 0 : elapsedUs - firstByteUs;
    if (bytes <= 0 || windowUs <= 0) {
      bytes = downloaded;
      windowUs = elapsedUs;
    }
    if (bytes <= 0 || windowUs <= 0) return;

    // 字节 / 微秒 == MB/s（1000 进制）
    final speed = (bytes / windowUs).toStringAsPrecision(3);
    final buffer = StringBuffer('${speed}MB/s');
    if (firstByteUs != null) {
      buffer.write(' · 首包${(firstByteUs / 1000).toStringAsFixed(0)}ms');
    }
    if (truncated) {
      buffer.write(' · 超时截断');
    }
    _cdnResList[index].value = buffer.toString();
  }

  void _handleSpeedTestError(dynamic error, int index) {
    _tokens
      ..[index]?.cancel()
      ..[index] = null;
    final item = _cdnResList[index];
    if (item.value != null) return;

    if (kDebugMode) debugPrint('CDN speed test error: $error');
    if (!mounted) return;
    String message;
    if (error is DioException) {
      final statusCode = error.response?.statusCode;
      if (statusCode != null && 400 <= statusCode && statusCode < 500) {
        message = '此视频可能无法替换为该CDN';
      } else {
        message = error.toString();
      }
    } else {
      message = error.toString();
    }
    if (message.isEmpty) {
      message = '测速失败';
    }
    item.value = message;
  }

  @override
  Widget build(BuildContext context) {
    return SelectDialog<CDNService>(
      title: 'CDN 设置',
      values: CDNService.values.map((i) => (i, i.desc)).toList(),
      value: VideoUtils.cdnService,
      subtitleBuilder: _cdnSpeedTest
          ? (context, index, type) {
              final item = _cdnResList[index];
              return ValueListenableBuilder(
                valueListenable: item,
                builder: (context, value, _) {
                  return Text(
                    value ?? '---',
                    style: const TextStyle(fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  );
                },
              );
            }
          : null,
    );
  }
}
