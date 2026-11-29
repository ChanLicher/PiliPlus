import 'package:PiliPlus/common/widgets/glass_icon_button.dart';
import 'package:PiliPlus/pages/common/multi_select/base.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class MultiSelectAppBarWidget extends StatelessWidget
    implements PreferredSizeWidget {
  final MultiSelectBase ctr;
  final bool? visible;
  final AppBar child;
  final List<Widget>? actions;

  const MultiSelectAppBarWidget({
    super.key,
    required this.ctr,
    this.visible,
    this.actions,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (visible ?? ctr.enableMultiSelect.value) {
      final style = TextButton.styleFrom(visualDensity: VisualDensity.compact);
      final theme = Theme.of(context);
      final colorScheme = theme.colorScheme;
      final isDark = theme.brightness == Brightness.dark;
      return AppBar(
        bottom: child.bottom,
        leading: IconButton(
          onPressed: ctr.handleSelect,
          icon: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF1F2024).withValues(alpha: 0.90)
                  : Colors.white.withValues(alpha: 0.94),
              shape: BoxShape.circle,
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.09)
                    : Colors.black.withValues(alpha: 0.05),
                width: 0.7,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.close_rounded,
              size: 18,
              color: isDark
                  ? Colors.white.withValues(alpha: 0.92)
                  : const Color(0xFF1A1A1C),
            ),
          ),
        ),
        title: Obx(
          () => Text(
            '已选: ${ctr.checkedCount}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        actions: [
          GlassAppBarTextButton(
            label: '全选',
            onPressed: () => ctr.handleSelect(checked: true),
          ),
          ...?actions,
          GlassAppBarTextButton(
            label: '移除',
            textColor: colorScheme.error,
            onPressed: () {
              if (ctr.checkedCount == 0) return;
              ctr.onRemove();
            },
          ),
          const SizedBox(width: 8),
        ],
      );
    }
    return child;
  }

  @override
  Size get preferredSize => child.preferredSize;
}
