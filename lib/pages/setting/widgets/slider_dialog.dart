import 'package:PiliPlus/common/widgets/glass_menu_route.dart';
import 'package:PiliPlus/pages/setting/settings_third_pane.dart';
import 'dart:ui' show FontFeature, ImageFilter;
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:material_ui/material_ui.dart';

class SliderDialog extends StatefulWidget {
  const SliderDialog({
    super.key,
    required this.value,
    required this.title,
    required this.min,
    required this.max,
    this.divisions,
    this.suffix = '',
    this.precise = 1,
  });

  final double value;
  final Widget title;
  final double min;
  final double max;
  final int? divisions;
  final String suffix;
  final int precise;

  @override
  State<SliderDialog> createState() => _SliderDialogState();
}

class _SliderDialogState extends State<SliderDialog> {
  late double _tempValue;

  @override
  void initState() {
    super.initState();
    _tempValue = widget.value;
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
    final content = ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: anchored ? double.infinity : 380,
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
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!hideTitle)
                      DefaultTextStyle(
                        style: theme.textTheme.titleMedium!.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                        child: widget.title,
                      ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 40,
                      child: Row(
                        children: [
                          Expanded(
                            child: Slider(
                              padding: EdgeInsets.zero,
                              value: _tempValue,
                              min: widget.min,
                              max: widget.max,
                              divisions: widget.divisions,
                              label:
                                  '${_tempValue.toStringAsFixed(widget.precise)}${widget.suffix}',
                              onChanged: (double value) {
                                final next = value.toPrecision(widget.precise);
                                setState(() {
                                  _tempValue = next;
                                });
                                thirdPane?.setLiveResult(next);
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 46),
                            child: Text(
                              '${_tempValue.toStringAsFixed(widget.precise)}${widget.suffix}',
                              textAlign: TextAlign.end,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: theme.colorScheme.primary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (thirdPane == null) ...[
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: Navigator.of(context).pop,
                            child: Text(
                              '取消',
                              style: TextStyle(
                                color: theme.colorScheme.outline,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: () => Navigator.pop(context, _tempValue),
                            child: const Text('确定'),
                          ),
                        ],
                      ),
                    ] else
                      const SizedBox(height: 4),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    if (anchored) {
      return Material(
        type: MaterialType.transparency,
        child: content,
      );
    }
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: content,
    );
  }
}
