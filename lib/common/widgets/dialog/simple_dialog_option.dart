import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

final EdgeInsets _padding = PlatformUtils.isMobile
    ? const .symmetric(horizontal: 16, vertical: 14)
    : const .symmetric(horizontal: 16, vertical: 10);

class DialogOption extends StatelessWidget {
  const DialogOption({
    super.key,
    this.onPressed,
    this.child,
  });

  final VoidCallback? onPressed;

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: const BorderRadius.all(Radius.circular(11)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: const BorderRadius.all(Radius.circular(11)),
          hoverColor: (isDark ? Colors.white : Colors.black).withValues(
            alpha: 0.08,
          ),
          splashColor: (isDark ? Colors.white : Colors.black).withValues(
            alpha: 0.12,
          ),
          onTap: onPressed,
          child: Padding(
            padding: _padding,
            child: DefaultTextStyle.merge(
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurface,
              ),
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}
