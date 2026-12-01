import 'package:PiliPlus/common/widgets/glass_icon_button.dart';
import 'package:PiliPlus/common/widgets/pair.dart';
import 'package:PiliPlus/common/widgets/reorder_mixin.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/pages/setting/settings_third_pane.dart';
import 'package:PiliPlus/models/common/enum_with_label.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class BarSetPage extends StatefulWidget {
  const BarSetPage({super.key, this.args});

  final Map<String, dynamic>? args;

  @override
  State<BarSetPage> createState() => _BarSetPageState();
}

class _BarSetPageState extends State<BarSetPage> with ReorderMixin {
  late final String key;
  late final String title;
  late final List<Pair<EnumWithLabel, bool>> list;
  late EdgeInsets padding;

  @override
  void initState() {
    super.initState();
    final Map<String, dynamic> args = widget.args ?? Get.arguments;
    key = args['key'];
    title = args['title'];
    final List? cache = GStorage.setting.get(key);
    list = (args['defaultBars'] as List<EnumWithLabel>)
        .map((e) => Pair(first: e, second: cache?.contains(e.index) ?? true))
        .toList();
    if (cache != null && cache.isNotEmpty) {
      final cacheIndex = {for (int i = 0; i < cache.length; i++) cache[i]: i};
      list.sort((a, b) {
        final indexA = cacheIndex[a.first.index] ?? cacheIndex.length;
        final indexB = cacheIndex[b.first.index] ?? cacheIndex.length;
        return indexA.compareTo(indexB);
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final viewPad = MediaQuery.viewPaddingOf(context);
    padding = .only(top: 10, right: viewPad.right + 34, bottom: viewPad.bottom);
  }

  void saveEdit() {
    GStorage.setting.put(
      key,
      list.where((e) => e.second).map((e) => e.first.index).toList(),
    );
    SmartDialog.showToast('保存成功，下次启动时生效');
  }

  void onReset() {
    Navigator.of(context).maybePop();
    GStorage.setting.delete(key);
    SmartDialog.showToast('重置成功，下次启动时生效');
  }

  void onReorderItem(int oldIndex, int newIndex) {
    list.insert(newIndex, list.removeAt(oldIndex));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inThirdPane = SettingsThirdPaneScope.maybeOf(context) != null;
    final listWidget = ReorderableListView(
      padding: EdgeInsets.fromLTRB(12, inThirdPane ? 4 : 8, 12, 16),
      onReorderItem: onReorderItem,
      proxyDecorator: proxyDecorator,
      footer: inThirdPane
          ? null
          : Padding(
              padding: padding,
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '*长按拖动排序',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
              ),
            ),
        children: list
            .map(
              (e) => Padding(
                key: ValueKey(e.hashCode),
                padding: const EdgeInsets.only(bottom: 8),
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
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(14)),
                    child: Material(
                      type: MaterialType.transparency,
                      child: CheckboxListTile(
                        value: e.second,
                        onChanged: (bool? value) {
                          e.second = value!;
                          setState(() {});
                        },
                        title: Text(e.first.label),
                        secondary: const Icon(Icons.drag_indicator_rounded),
                      ),
                    ),
                  ),
                ),
              ),
            )
            .toList(),
    );
    return SimpleScaffold(
      appBar: inThirdPane
          ? null
          : AppBar(
              title: Text('$title编辑'),
              actions: [
                GlassAppBarTextButton(label: '重置', onPressed: onReset),
                GlassAppBarTextButton(
                  label: '保存',
                  filled: true,
                  onPressed: saveEdit,
                ),
                const SizedBox(width: 8),
              ],
            ),
      body: inThirdPane
          ? Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 10, 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '*长按拖动排序',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Theme.of(context).colorScheme.outline,
                          ),
                        ),
                      ),
                      GlassAppBarTextButton(label: '重置', onPressed: onReset),
                      const SizedBox(width: 6),
                      GlassAppBarTextButton(
                        label: '保存',
                        filled: true,
                        onPressed: saveEdit,
                      ),
                    ],
                  ),
                ),
                Expanded(child: listWidget),
              ],
            )
          : listWidget,
    );
  }
}