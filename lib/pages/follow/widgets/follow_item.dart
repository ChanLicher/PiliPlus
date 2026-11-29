import 'package:PiliPlus/common/widgets/pendant_avatar.dart';
import 'package:PiliPlus/models_new/follow/list.dart';
import 'package:PiliPlus/pages/share/view.dart' show UserModel;
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:PiliPlus/utils/request_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

class FollowItem extends StatelessWidget {
  final FollowItemModel item;
  final bool isOwner;
  final ValueChanged? afterMod;
  final ValueChanged<UserModel>? onSelect;

  const FollowItem({
    super.key,
    required this.item,
    this.afterMod,
    bool? isOwner,
    this.onSelect,
  }) : isOwner = isOwner ?? false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    Widget? followBtn;
    if (isOwner) {
      final isFollow = item.attribute != -1;
      followBtn = FilledButton.tonal(
        onPressed: () => RequestUtils.actionRelationMod(
          context: context,
          mid: item.mid,
          isFollow: isFollow,
          afterMod: afterMod,
        ),
        style: FilledButton.styleFrom(
          visualDensity: .compact,
          tapTargetSize: .shrinkWrap,
          padding: const .symmetric(horizontal: 14),
          shape: const StadiumBorder(),
          foregroundColor: isFollow
              ? colorScheme.onSurfaceVariant
              : colorScheme.primary,
          backgroundColor: isFollow
              ? (isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.black.withValues(alpha: 0.05))
              : colorScheme.primary.withValues(alpha: isDark ? 0.22 : 0.12),
        ),
        child: Text(
          '${isFollow ? '已' : ''}关注',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      );
    }
    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF191A1D).withValues(alpha: 0.94)
                : Colors.white.withValues(alpha: 0.95),
            borderRadius: const BorderRadius.all(Radius.circular(14)),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.045),
              width: 0.7,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.20 : 0.035),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            type: .transparency,
            borderRadius: const BorderRadius.all(Radius.circular(14)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                if (onSelect != null) {
                  onSelect!.call(
                    UserModel(
                      mid: item.mid,
                      name: item.uname!,
                      avatar: item.face!,
                      selected: true,
                    ),
                  );
                } else {
                  feedBack();
                  Get.toNamed('/member?mid=${item.mid}');
                }
              },
              child: Padding(
                padding: const .symmetric(horizontal: 10, vertical: 6),
                child: Row(
                  children: [
                    PendantAvatar(
                      size: 42,
                      badgeSize: 13,
                      item.face,
                      officialType: item.officialVerify?.type,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 2,
                        crossAxisAlignment: .start,
                        children: [
                          Text(
                            item.uname!,
                            maxLines: 1,
                            overflow: .ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (item.sign != null && item.sign!.isNotEmpty)
                            Text(
                              item.sign!,
                              maxLines: 1,
                              overflow: .ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: colorScheme.outline,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (followBtn != null) const SizedBox(width: 8),
                    ?followBtn,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
