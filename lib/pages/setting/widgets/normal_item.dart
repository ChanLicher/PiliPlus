import 'package:PiliPlus/common/widgets/flutter/list_tile.dart';
import 'package:PiliPlus/pages/setting/settings_third_pane.dart';
import 'package:material_ui/material_ui.dart' hide ListTile;

class NormalItem extends StatefulWidget {
  final String? title;
  final ValueGetter<String>? getTitle;
  final String? subtitle;
  final ValueGetter<String>? getSubtitle;
  final Widget? leading;
  final Widget Function(ThemeData theme)? getTrailing;
  final void Function(BuildContext context, VoidCallback setState)? onTap;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? titleStyle;

  const NormalItem({
    this.title,
    this.getTitle,
    this.subtitle,
    this.getSubtitle,
    this.leading,
    this.getTrailing,
    this.onTap,
    this.contentPadding,
    this.titleStyle,
    super.key,
  }) : assert(title != null || getTitle != null);

  @override
  State<NormalItem> createState() => _NormalItemState();
}

class _NormalItemState extends State<NormalItem> {
  @override
  Widget build(BuildContext context) {
    late final theme = Theme.of(context);
    Widget? subtitle;
    if ((widget.subtitle ?? widget.getSubtitle?.call()) case final text?) {
      subtitle = Text(
        text,
        style: theme.textTheme.labelMedium!.copyWith(
          color: theme.colorScheme.outline,
        ),
      );
    }
    final thirdPane = SettingsThirdPaneScope.maybeOf(context);
    final iconOnly = SettingsThirdPaneScope.isSecondIconOnly(context);
    final itemTitle = widget.title ?? widget.getTitle!();
    final isDark = theme.brightness == Brightness.dark;
    final isSelected =
        thirdPane != null && thirdPane.isActiveTitle(itemTitle);
    if (iconOnly) {
      return Tooltip(
        message: itemTitle,
        child: InkWell(
          borderRadius: const BorderRadius.all(Radius.circular(14)),
          onTap: widget.onTap == null
              ? null
              : () {
                  if (isSelected) {
                    thirdPane.close();
                  } else {
                    thirdPane?.setSourceItemTitle(itemTitle);
                    widget.onTap!(context, refresh);
                  }
                },
          child: Container(
            height: 46,
            alignment: Alignment.center,
            decoration: isSelected
                ? BoxDecoration(
                    color: theme.colorScheme.primary.withValues(
                      alpha: isDark ? 0.18 : 0.11,
                    ),
                    borderRadius: const BorderRadius.all(Radius.circular(14)),
                  )
                : null,
            child: IconTheme.merge(
              data: IconThemeData(
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
              ),
              child: widget.leading ?? const Icon(Icons.tune_rounded),
            ),
          ),
        ),
      );
    }
    return ListTile(
      tileColor: isSelected
          ? theme.colorScheme.primary.withValues(alpha: isDark ? 0.18 : 0.11)
          : null,
      contentPadding: widget.contentPadding,
      onTap: widget.onTap == null
          ? null
          : () {
              SettingsThirdPaneScope.maybeOf(
                context,
              )?.setSourceItemTitle(widget.title ?? widget.getTitle!());
              widget.onTap!(context, refresh);
            },
      title: Text(
        widget.title ?? widget.getTitle!(),
        style: widget.titleStyle ?? theme.textTheme.titleMedium!,
      ),
      subtitle: subtitle,
      leading: widget.leading,
      trailing: widget.getTrailing?.call(theme),
    );
  }

  void refresh() {
    if (mounted) {
      setState(() {});
    }
  }
}
