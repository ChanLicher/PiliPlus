import 'dart:typed_data';
import 'dart:ui' show ImageFilter;

import 'package:PiliPlus/common/widgets/dialog/dialog.dart';
import 'package:PiliPlus/common/widgets/dialog/export_import.dart';
import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/view_sliver_safe_area.dart';
import 'package:PiliPlus/grpc/bilibili/main/community/reply/v1.pb.dart'
    show ReplyInfo;
import 'package:PiliPlus/pages/article/view.dart';
import 'package:PiliPlus/pages/video/reply/widgets/reply_item_grpc.dart';
import 'package:PiliPlus/pages/video/reply_reply/view.dart';
import 'package:PiliPlus/utils/app_scheme.dart';
import 'package:PiliPlus/utils/bili_utils.dart';
import 'package:PiliPlus/utils/id_utils.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/reply_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:PiliPlus/utils/waterfall.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class MyReply extends StatefulWidget {
  const MyReply({super.key});

  @override
  State<MyReply> createState() => _MyReplyState();

  static Map<String, Uint8List> json2ReplyProto(List<dynamic> list) => {
    for (var e in list)
      e['id'].toString(): (ReplyInfo.create()..mergeFromProto3Json(e))
          .writeToBuffer(),
  };
}

class _MyReplyState extends State<MyReply> with DynMixin {
  final List<ReplyInfo> _replies = <ReplyInfo>[];

  @override
  void initState() {
    super.initState();
    _initReply();
  }

  void _initReply() {
    _replies
      ..assignAll(GStorage.reply!.values.map(ReplyInfo.fromBuffer))
      ..sort((a, b) => b.ctime.compareTo(a.ctime)); // rpid not aligned;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageBg = isDark ? const Color(0xFF0E0E10) : const Color(0xFFF5F6F8);
    final actionStyle = IconButton.styleFrom(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    );
    return SimpleScaffold(
      appBar: AppBar(
        title: const Text('我的评论'),
        actions: [
          if (kDebugMode) ...[
            IconButton(
              style: actionStyle,
              onPressed: () => showConfirmDialog(
                context: context,
                title: const Text('Clear Local Storage?'),
                onConfirm: () {
                  GStorage.reply!.clear();
                  _replies.clear();
                  setState(() {});
                },
              ),
              icon: const Icon(Icons.clear_all),
            ),
            IconButton(
              style: actionStyle,
              onPressed: () => setState(_initReply),
              icon: const Icon(Icons.refresh),
            ),
          ],
          IconButton(
            style: actionStyle,
            onPressed: _showExportDialog,
            icon: const Icon(Icons.file_upload_outlined),
          ),
          IconButton(
            style: actionStyle,
            onPressed: _showImportDialog,
            icon: const Icon(Icons.file_download_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ColoredBox(
        color: pageBg,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            _replies.isNotEmpty
                ? ViewSliverSafeArea(
                    sliver: SliverMasonryGrid(
                      crossAxisSpacing: 4,
                      gridDelegate: dynGridDelegate,
                      delegate: SliverChildBuilderDelegate(
                        childCount: _replies.length,
                        (context, index) => ReplyItemGrpc(
                          replyLevel: 0,
                          needDivider: false,
                          replyItem: _replies[index],
                          replyReply: _replyReply,
                          onDelete: (_, _) => _onDelete(index),
                          onCheckReply: _onCheckReply,
                        ),
                      ),
                    ),
                  )
                : const HttpError(),
          ],
        ),
      ),
    );
  }

  void _replyReply(ReplyInfo replyInfo, int? rpid) {
    int? rootRpId, secondRpId;
    final id = replyInfo.id.toInt();
    if (replyInfo.hasRoot()) {
      rootRpId = replyInfo.root.toInt();
      secondRpId = id;
    } else {
      rootRpId = id;
    }
    final type = replyInfo.type.toInt();
    switch (type) {
      case 1:
        PiliScheme.videoPush(
          replyInfo.oid.toInt(),
          null,
          rootRpId: rootRpId,
          secondRpId: secondRpId,
        );
      case 12:
        ArticlePage.toArticlePage(
          id: replyInfo.oid.toString(),
          type: .read,
          rootRpId: rootRpId,
          secondRpId: secondRpId,
        );
      case _:
        if (BiliUtils.isDynOrArticle(type)) {
          PageUtils.pushDynFromId(
            rid: replyInfo.oid.toString(),
            type: type,
            rootRpId: rootRpId,
            secondRpId: secondRpId,
          );
        } else {
          // TODO:
          VideoReplyReplyPanel.toReply(
            oid: replyInfo.oid.toInt(),
            rootId: rootRpId,
            rpId: secondRpId,
            type: type,
          );
        }
    }
  }

  void _onDelete(int index) {
    _replies.removeAt(index);
    setState(() {});
  }

  void _onCheckReply(ReplyInfo replyInfo) {
    final oid = replyInfo.oid.toInt();
    ReplyUtils.onCheckReply(
      replyInfo: replyInfo,
      biliSendCommAntifraud: Pref.biliSendCommAntifraud,
      sourceId: switch (oid) {
        1 => IdUtils.av2bv(oid),
        _ => oid.toString(),
      },
      isManual: true,
    );
  }

  String _onExport() {
    return Utils.jsonEncoder.convert(
      _replies.map((e) => e.toProto3Json()).toList(),
    );
  }

  void _showGlassOptionDialog(
    List<({String label, IconData icon, VoidCallback onTap})> items,
  ) {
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
            constraints: const BoxConstraints(maxWidth: 320),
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
                    child: Material(
                      type: MaterialType.transparency,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final item in items)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 2,
                                ),
                                child: InkWell(
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(12),
                                  ),
                                  onTap: () {
                                    Get.back();
                                    item.onTap();
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                    child: Row(
                                      spacing: 10,
                                      children: [
                                        Icon(item.icon, size: 19),
                                        Text(
                                          item.label,
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                      ],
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
        );
      },
    );
  }

  void _showExportDialog() => _showGlassOptionDialog([
    (
      label: '导出至剪贴板',
      icon: Icons.content_copy_rounded,
      onTap: () => exportToClipBoard(onExport: _onExport),
    ),
    (
      label: '导出文件至本地',
      icon: Icons.save_alt_rounded,
      onTap: () => exportToLocalFile(
        onExport: _onExport,
        localFileName: () => 'reply',
      ),
    ),
  ]);

  Future<void> _onImport(List<dynamic> list) async {
    await GStorage.reply!.putAll(MyReply.json2ReplyProto(list));
    if (mounted) {
      _initReply();
      setState(() {});
    }
  }

  void _showImportDialog() => _showGlassOptionDialog([
    (
      label: '从剪贴板导入',
      icon: Icons.content_paste_rounded,
      onTap: () => importFromClipBoard<List<dynamic>>(
        context,
        title: '评论',
        onExport: _onExport,
        onImport: _onImport,
        showConfirmDialog: false,
      ),
    ),
    (
      label: '从本地文件导入',
      icon: Icons.folder_open_rounded,
      onTap: () => importFromLocalFile<List<dynamic>>(onImport: _onImport),
    ),
  ]);
}
