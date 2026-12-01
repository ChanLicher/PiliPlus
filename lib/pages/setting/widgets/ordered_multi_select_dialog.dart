import 'package:PiliPlus/common/widgets/glass_menu_route.dart';
import 'package:PiliPlus/pages/setting/settings_third_pane.dart';
import 'dart:ui';
import 'package:PiliPlus/pages/setting/widgets/checkbox_num_list_tile.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

class OrderedMultiSelectDialog<T> extends StatefulWidget {
  final Iterable<T> initValues;
  final Widget title;
  final Map<T, String> values;

  const OrderedMultiSelectDialog({
    super.key,
    required this.initValues,
    required this.values,
    required this.title,
  });

  @override
  State<OrderedMultiSelectDialog<T>> createState() =>
      _OrderedMultiSelectDialogState<T>();
}

class _OrderedMultiSelectDialogState<T>
    extends State<OrderedMultiSelectDialog<T>> {
  late Map<T, int> _tempValues;

  @override
  void initState() {
    super.initState();
    _tempValues = {for (final (i, j) in widget.initValues.indexed) j: i + 1};
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final anchored = AnchoredPopoverScope.isAnchored(context);
    final thirdPane = SettingsThirdPaneScope.maybeOf(context);
    final String? titleStr = widget.title is Text
        ? (widget.title as Text).data
        : null;
    final hideTitle =
        thirdPane != null && thirdPane.matchesSourceTitle(titleStr);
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
                      child: DefaultTextStyle(
                        style: theme.textTheme.titleMedium!.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                        child: widget.title,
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
                                final order = _tempValues[i.key];
                                final isChecked = order != null;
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
                                        if (order == null) {
                                          _tempValues[i.key] =
                                              _tempValues.length + 1;
                                          thirdPane?.setLiveResult(
                                            _tempValues.keys.toList(),
                                          );
                                          (context as Element).markNeedsBuild();
                                        } else {
                                          final pos = _tempValues.remove(
                                            i.key,
                                          )!;
                                          if (pos == _tempValues.length + 1) {
                                            (context as Element)
                                                .markNeedsBuild();
                                            thirdPane?.setLiveResult(_tempValues.keys.toList());
                                          } else {
                                            _tempValues.updateAll(
                                              (key, value) => value > pos
                                                  ? value - 1
                                                  : value,
                                            );
                                            thirdPane?.setLiveResult(_tempValues.keys.toList());
                                            setState(() {});
                                          }
                                        }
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
                                            Container(
                                              width: 20,
                                              height: 20,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                color: isChecked
                                                    ? theme.colorScheme.primary
                                                    : Colors.transparent,
                                                borderRadius:
                                                    const BorderRadius.all(
                                                      Radius.circular(6),
                                                    ),
                                                border: Border.all(
                                                  color: isChecked
                                                      ? theme
                                                            .colorScheme
                                                            .primary
                                                      : theme
                                                            .colorScheme
                                                            .outline,
                                                  width: 1.5,
                                                ),
                                              ),
                                              child: isChecked
                                                  ? Text(
                                                      '$order',
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: theme
                                                            .colorScheme
                                                            .onPrimary,
                                                      ),
                                                    )
                                                  : null,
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
                            onPressed: () {
                              assert(
                                _tempValues.values.isSorted(Comparable.compare),
                              );
                              Navigator.of(context).pop(
                                _tempValues.keys.toList(),
                              );
                            },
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
