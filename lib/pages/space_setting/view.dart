import 'dart:math';

import 'package:PiliPlus/common/widgets/loading_widget/loading_widget.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models_new/space_setting/privacy.dart';
import 'package:PiliPlus/pages/space_setting/controller.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class SpaceSettingPage extends StatefulWidget {
  const SpaceSettingPage({super.key});

  @override
  State<SpaceSettingPage> createState() => _SpaceSettingPageState();
}

class _SpaceSettingPageState extends State<SpaceSettingPage> {
  final _controller = Get.put(SpaceSettingController());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SimpleScaffold(
      appBar: AppBar(title: const Text('空间设置')),
      body: Obx(() => _buildBody(theme, _controller.loadingState.value)),
    );
  }

  @override
  void dispose() {
    _controller.onMod();
    super.dispose();
  }

  Widget _buildBody(ThemeData theme, LoadingState<Privacy?> loadingState) {
    return switch (loadingState) {
      Loading() => const SizedBox.shrink(),
      Success<Privacy?>(:final response) =>
        response == null
            ? scrollErrorWidget(onReload: _controller.onReload)
            : Builder(
                builder: (context) {
                  final padding = MediaQuery.viewPaddingOf(context);
                  final isDark = theme.brightness == Brightness.dark;
                  final divider = Divider(
                    height: 0.5,
                    indent: 16,
                    endIndent: 16,
                    color: (isDark ? Colors.white : Colors.black).withValues(
                      alpha: isDark ? 0.08 : 0.06,
                    ),
                  );
                  Widget buildGroup(List<SpaceSettingModel> items) {
                    if (items.isEmpty) return const SizedBox.shrink();
                    return Padding(
                      padding: EdgeInsets.fromLTRB(
                        max(12, padding.left),
                        0,
                        max(12, padding.right),
                        12,
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF191A1D).withValues(alpha: 0.94)
                              : Colors.white.withValues(alpha: 0.95),
                          borderRadius: const BorderRadius.all(
                            Radius.circular(16),
                          ),
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.08)
                                : Colors.black.withValues(alpha: 0.045),
                            width: 0.7,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: isDark ? 0.20 : 0.035,
                              ),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: const BorderRadius.all(
                            Radius.circular(16),
                          ),
                          child: Material(
                            type: MaterialType.transparency,
                            child: Theme(
                              data: theme.copyWith(
                                hoverColor:
                                    (isDark ? Colors.white : Colors.black)
                                        .withValues(alpha: 0.06),
                                splashColor:
                                    (isDark ? Colors.white : Colors.black)
                                        .withValues(alpha: 0.10),
                                listTileTheme: theme.listTileTheme.copyWith(
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(11),
                                    ),
                                  ),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(5),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    for (int i = 0; i < items.length; i++) ...[
                                      if (i > 0) divider,
                                      _item(items[i]),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  return ListView(
                    padding: EdgeInsets.only(
                      top: 10,
                      bottom: padding.bottom + 100,
                    ),
                    children: [
                      buildGroup(response.list1),
                      buildGroup(response.list2),
                      buildGroup(response.list3),
                    ],
                  );
                },
              ),
      Error(:final errMsg) => scrollErrorWidget(
        errMsg: errMsg,
        onReload: _controller.onReload,
      ),
    };
  }

  Widget _item(SpaceSettingModel item) {
    return Builder(
      builder: (context) {
        void onChanged([bool? value]) {
          _controller.hasMod ??= true;

          value ??= !item.boolVal;
          item.value = item.isReverse
              ? value
                    ? 0
                    : 1
              : value
              ? 1
              : 0;
          (context as Element).markNeedsBuild();
        }

        return ListTile(
          dense: true,
          onTap: onChanged,
          title: Text(
            item.name,
            style: const TextStyle(fontSize: 14),
          ),
          trailing: Transform.scale(
            alignment: Alignment.centerRight,
            scale: 0.8,
            child: Switch(
              value: item.boolVal,
              onChanged: onChanged,
            ),
          ),
        );
      },
    );
  }
}
