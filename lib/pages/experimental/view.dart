import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/pages/setting/models/experimental_settings.dart';
import 'package:material_ui/material_ui.dart';

class ExperimentalPage extends StatefulWidget {
  const ExperimentalPage({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  State<ExperimentalPage> createState() => _ExperimentalPageState();
}

class _ExperimentalPageState extends State<ExperimentalPage> {
  final settings = experimentalSettings;

  @override
  Widget build(BuildContext context) {
    final showAppBar = widget.showAppBar;
    final padding = MediaQuery.viewPaddingOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SimpleScaffold(
      appBar: showAppBar ? AppBar(title: const Text('试验性功能')) : null,
      body: ListView.builder(
        padding: EdgeInsets.only(
          top: 8,
          left: (showAppBar ? padding.left : 0) + 12,
          right: (showAppBar ? padding.right : 0) + 12,
          bottom: padding.bottom + 100,
        ),
        itemCount: settings.length,
        itemBuilder: (context, index) => RepaintBoundary(
          child: Padding(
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
              child: Material(
                type: MaterialType.transparency,
                borderRadius: const BorderRadius.all(Radius.circular(14)),
                clipBehavior: Clip.antiAlias,
                child: Theme(
                  data: Theme.of(context).copyWith(
                    hoverColor: (isDark ? Colors.white : Colors.black)
                        .withValues(alpha: 0.06),
                    splashColor: (isDark ? Colors.white : Colors.black)
                        .withValues(alpha: 0.10),
                    listTileTheme: Theme.of(context).listTileTheme.copyWith(
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(14)),
                      ),
                    ),
                  ),
                  child: settings[index].widget,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
