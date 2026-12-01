import 'package:PiliPlus/common/widgets/glass_menu_route.dart';
import 'package:PiliPlus/pages/setting/settings_third_pane.dart';
import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

class MultiSelectDialog<T> extends StatefulWidget {
  final Iterable<T> initValues;
  final String title;
  final Map<T, String> values;

  const MultiSelectDialog({
    super.key,
    required this.initValues,
    required this.values,
    required this.title,
  });

  @override
  State<MultiSelectDialog<T>> createState() => _MultiSelectDialogState<T>();
}

class _MultiSelectDialogState<T> extends State<MultiSelectDialog<T>> {
  late Set<T> _tempValues;

  @override
  void initState() {
    super.initState();
    _tempValues = widget.initValues.toSet();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final anchored = AnchoredPopoverScope.isAnchored(context);
    final thirdPane = SettingsThirdPaneScope.maybeOf(context);
    final hideTitle =
        thirdPane != null && thirdPane.matchesSourceTitle(widget.title);
    final card = ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: anchored ? double.infinity : 400,
          maxHeight: anchored ? double.infinity : 540,
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(22)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1C1D21).withValues(alpha: 0.88)
                    : Colors.white.withValues(alpha: 0.90),
                borderRadius: const BorderRadius.all(Radius.circular(22)),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.10)
                      : Colors.black.withValues(alpha: 0.06),
                  width: 0.8,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!hideTitle)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                      child: Text(
                        widget.title,
                        style: theme.textTheme.titleMedium!.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 8),
                  Flexible(
                    child: Material(
                      type: MaterialType.transparency,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: widget.values.entries.map((i) {
                            return Builder(
                              builder: (context) {
                                final isChecked = _tempValues.contains(i.key);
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
                                      onTap: () {
                                        isChecked
                                            ? _tempValues.remove(i.key)
                                            : _tempValues.add(i.key);
                                        thirdPane?.setLiveResult(
                                          Set<T>.of(_tempValues),
                                        );
                                        (context as Element).markNeedsBuild();
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 10,
                                        ),
                                        decoration: isChecked
                                            ? BoxDecoration(
                                                color: theme.colorScheme.primary
                                                    .withValues(
                                                      alpha: isDark
                                                          ? 0.20
                                                          : 0.11,
                                                    ),
                                                borderRadius:
                                                    const BorderRadius.all(
                                                      Radius.circular(11),
                                                    ),
                                              )
                                            : null,
                                        child: Row(
                                          children: [
                                            Icon(
                                              isChecked
                                                  ? Icons.check_box_rounded
                                                  : Icons
                                                        .check_box_outline_blank_rounded,
                                              size: 19,
                                              color: isChecked
                                                  ? theme.colorScheme.primary
                                                  : theme.colorScheme.outline,
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                i.value,
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: isChecked
                                                      ? FontWeight.w600
                                                      : FontWeight.w500,
                                                  color: isChecked
                                                      ? theme
                                                            .colorScheme
                                                            .primary
                                                      : theme
                                                            .colorScheme
                                                            .onSurface,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                  if (thirdPane == null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(
                              '取消',
                              style: TextStyle(
                                color: theme.colorScheme.outline,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: () =>
                                Navigator.of(context).pop(_tempValues),
                            child: const Text('确定'),
                          ),
                        ],
                      ),
                    )
                  else
                    const SizedBox(height: 10),
                ],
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
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: card,
    );
  }
}
