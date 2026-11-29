import 'package:material_ui/material_ui.dart';

/// 沉浸光感顶栏圆形图标按钮（与全局圆形返回键样式一致，无冗余悬停提示）
class GlassAppBarButton extends StatelessWidget {
  const GlassAppBarButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.iconSize = 18,
    this.iconColor,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double iconSize;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Center(
        child: Container(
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
          child: Material(
            type: MaterialType.transparency,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              customBorder: const CircleBorder(),
              child: Center(
                child: Icon(
                  icon,
                  size: iconSize,
                  color:
                      iconColor ??
                      (isDark
                          ? Colors.white.withValues(alpha: 0.92)
                          : const Color(0xFF1A1A1C)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 沉浸光感顶栏胶囊文字按钮
class GlassAppBarTextButton extends StatelessWidget {
  const GlassAppBarTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.textColor,
    this.filled = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color? textColor;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: filled
                ? primary.withValues(alpha: isDark ? 0.24 : 0.14)
                : (isDark
                      ? const Color(0xFF1F2024).withValues(alpha: 0.90)
                      : Colors.white.withValues(alpha: 0.94)),
            borderRadius: const BorderRadius.all(Radius.circular(18)),
            border: Border.all(
              color: filled
                  ? primary.withValues(alpha: isDark ? 0.35 : 0.22)
                  : (isDark
                        ? Colors.white.withValues(alpha: 0.09)
                        : Colors.black.withValues(alpha: 0.05)),
              width: 0.7,
            ),
            boxShadow: filled
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.22 : 0.045,
                      ),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: const BorderRadius.all(Radius.circular(18)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 6,
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color:
                        textColor ??
                        (filled ? primary : theme.colorScheme.onSurface),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
