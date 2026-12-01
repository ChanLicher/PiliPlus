import 'dart:io' show Platform;
import 'dart:math' as math;
import 'dart:ui' show FontFeature;

import 'package:PiliPlus/common/widgets/custom_icon.dart';
import 'package:PiliPlus/common/widgets/extra_hittest_stack.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/pages/setting/settings_third_pane.dart';
import 'package:PiliPlus/models_new/live/live_superchat/item.dart';
import 'package:PiliPlus/pages/live_room/superchat/superchat_card.dart';
import 'package:PiliPlus/plugin/pl_player/utils/fullscreen.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:material_ui/material_ui.dart';

const kFullScreenSCWidth = 255.0;

class FullScreenSc extends StatefulWidget {
  const FullScreenSc({super.key});

  @override
  State<FullScreenSc> createState() => _FullScreenScState();
}

class _FullScreenScState extends State<FullScreenSc> {
  var _width = Pref.fullScreenSCWidth;
  var _enable = Pref.enableFullScreenSC;
  var _opacity = Pref.fullScreenSCOpacity;
  var _scale = Pref.fullScreenSCScale;

  final _randomSC = SuperChatItem.random;
  late ColorScheme _colorScheme;

  @override
  void initState() {
    super.initState();
    if (Platform.isAndroid) {
      landscapeLeftMode();
    } else if (Platform.isIOS) {
      landscapeRightMode();
    }
  }

  bool _inThirdPane = false;

  @override
  void dispose() {
    if (!_inThirdPane && PlatformUtils.isMobile) {
      if (Pref.horizontalScreen) {
        fullMode();
      } else {
        portraitUpMode();
      }
    }
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _colorScheme = ColorScheme.of(context);
  }

  void _onReset() {
    _scale = 1.0;
    _opacity = 1.0;
    _enable = true;
    _width = kFullScreenSCWidth;
    GStorage.setting.deleteAll({
      SettingBoxKey.enableFullScreenSC,
      SettingBoxKey.fullScreenSCWidth,
      SettingBoxKey.fullScreenSCOpacity,
      SettingBoxKey.fullScreenSCScale,
    });
    setState(() {});
  }

  void _onEnableChanged([_]) {
    _enable = !_enable;
    setState(() {});
    GStorage.setting.put(SettingBoxKey.enableFullScreenSC, _enable);
  }

  void _onOpacityChanged(double value) {
    _opacity = value.toPrecision(2);
    setState(() {});
  }

  void _onOpacityChangeEnd(double value) {
    GStorage.setting.put(SettingBoxKey.fullScreenSCOpacity, _opacity);
  }

  void _onScaleChanged(double value) {
    _scale = value.toPrecision(2);
    setState(() {});
  }

  void _onScaleChangeEnd(double value) {
    GStorage.setting.put(SettingBoxKey.fullScreenSCScale, _scale);
  }

  @override
  Widget build(BuildContext context) {
    final inThirdPane = SettingsThirdPaneScope.maybeOf(context) != null;
    _inThirdPane = inThirdPane;
    final controls = Column(
      mainAxisSize: .min,
      children: [
        if (inThirdPane)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: _onReset, child: const Text('重置')),
            ],
          ),
        Row(
          children: [
            const SizedBox(width: 56, child: Text('不透明度')),
            const SizedBox(width: 8),
            Expanded(
              child: Slider(
                min: 0.1,
                max: 1.0,
                padding: .zero,
                value: _opacity,
                onChanged: _onOpacityChanged,
                onChangeEnd: _onOpacityChangeEnd,
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 38,
              child: Text(
                _opacity.toStringAsFixed(2),
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _colorScheme.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const SizedBox(width: 56, child: Text('缩放')),
            const SizedBox(width: 8),
            Expanded(
              child: Slider(
                min: 0.1,
                max: 1.0,
                padding: .zero,
                value: _scale,
                onChanged: _onScaleChanged,
                onChangeEnd: _onScaleChangeEnd,
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 38,
              child: Text(
                _scale.toStringAsFixed(2),
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _colorScheme.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ],
    );

    if (inThirdPane) {
      return SimpleScaffold(
        body: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              controls,
              const SizedBox(height: 16),
              Expanded(
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Opacity(
                    opacity: _opacity,
                    child: Transform.scale(
                      scale: _scale,
                      alignment: Alignment.bottomLeft,
                      child: _buildSC,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SimpleScaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('全屏 SuperChat 设置'),
            Transform.scale(
              scale: 0.8,
              alignment: .centerRight,
              child: Switch(
                value: _enable,
                onChanged: _onEnableChanged,
              ),
            ),
          ],
        ),
        actions: [TextButton(onPressed: _onReset, child: const Text('重置'))],
      ),
      body: SafeArea(
        top: false,
        child: SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 10,
            thumbSize: const WidgetStatePropertyAll(Size(4, 25)),
          ),
          child: Stack(
            children: [
              if (_enable)
                Padding(
                  padding: const .only(right: 17, left: 25, bottom: 25),
                  child: Opacity(
                    opacity: _opacity,
                    child: Transform.scale(
                      scale: _scale,
                      alignment: .bottomLeft,
                      child: _buildSC,
                    ),
                  ),
                ),
              Positioned(
                top: 0,
                right: 0,
                left: 0,
                child: Align(
                  alignment: .topRight,
                  child: Container(
                    padding: const .symmetric(horizontal: 16),
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: controls,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget get _buildSC {
    return Align(
      alignment: .bottomLeft,
      child: ExtraHitTestStack(
        clipBehavior: .none,
        children: [
          SizedBox(
            width: _width,
            child: IgnorePointer(
              child: SuperChatCard(
                item: _randomSC,
                persistentSC: true,
              ),
            ),
          ),
          Positioned(
            top: 0,
            bottom: 0,
            right: -17,
            width: 34,
            child: MouseRegion(
              cursor: SystemMouseCursors.resizeRight,
              child: GestureDetector(
                behavior: .opaque,
                onHorizontalDragUpdate: _onHorizontalDragUpdate,
                onHorizontalDragEnd: _onHorizontalDragEnd,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: .circle,
                    color: _colorScheme.secondaryContainer.withValues(
                      alpha: .8,
                    ),
                  ),
                  child: Icon(
                    size: 18,
                    CustomIcons.open_in_full_rotate_45,
                    color: _colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    _width = math.max(25.0, _width + details.delta.dx);
    setState(() {});
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    GStorage.setting.put(SettingBoxKey.fullScreenSCWidth, _width);
  }
}
