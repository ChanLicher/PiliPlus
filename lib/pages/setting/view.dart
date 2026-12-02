import 'dart:ui' show ImageFilter;

import 'package:PiliPlus/common/widgets/custom_icon.dart';
import 'package:PiliPlus/common/widgets/flutter/list_tile.dart';
import 'package:PiliPlus/common/widgets/view_safe_area.dart';
import 'package:PiliPlus/http/login.dart';
import 'package:PiliPlus/models/common/setting_type.dart';
import 'package:PiliPlus/pages/about/view.dart';
import 'package:PiliPlus/pages/experimental/view.dart';
import 'package:PiliPlus/pages/login/controller.dart';
import 'package:PiliPlus/common/widgets/video_card/video_card_transition.dart'
    show AppleSpringCurve;
import 'package:PiliPlus/pages/setting/common_setting.dart';
import 'package:PiliPlus/pages/setting/settings_third_pane.dart';
import 'package:PiliPlus/pages/setting/widgets/multi_select_dialog.dart';
import 'package:PiliPlus/pages/webdav/view.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/accounts/account.dart';
import 'package:PiliPlus/utils/extension/size_ext.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:material_ui/material_ui.dart' hide ListTile;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';

class _SettingsModel {
  final SettingType type;
  final String? subtitle;
  final Icon icon;

  const _SettingsModel({
    required this.type,
    this.subtitle,
    required this.icon,
  });
}

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  late SettingType _type = .privacySetting;
  bool _portraitCategorySelected = false;
  final RxBool _noAccount = Accounts.account.isEmpty.obs;
  final SettingsThirdPaneController _thirdPaneController =
      SettingsThirdPaneController();
  static final Curve _paneCurve = AppleSpringCurve(
    response: 0.40,
    dampingRatio: 0.90,
    durationSeconds: 0.40,
  );
  late bool _isPortrait;
  late ThemeData theme;

  static const List<_SettingsModel> _items = [
    _SettingsModel(
      type: .privacySetting,
      subtitle: '账号、黑名单',
      icon: Icon(Icons.privacy_tip_outlined),
    ),
    _SettingsModel(
      type: .recommendSetting,
      subtitle: '推荐来源（web/app）、刷新保留内容、过滤器',
      icon: Icon(Icons.explore_outlined),
    ),
    _SettingsModel(
      type: .videoSetting,
      subtitle: '画质、音质、解码、缓冲、音频输出等',
      icon: Icon(Icons.video_settings_outlined),
    ),
    _SettingsModel(
      type: .playSetting,
      subtitle: '双击/长按、全屏、后台播放、弹幕、字幕、底部进度条等',
      icon: Icon(Icons.touch_app_outlined),
    ),
    _SettingsModel(
      type: .dmSetting,
      subtitle: '点击弹幕、弹幕行高、彩色弹幕、合并弹幕',
      icon: Icon(CustomIcons.dm_settings),
    ),
    _SettingsModel(
      type: .replySetting,
      subtitle: '过滤、屏蔽、记录、默认展示等',
      icon: Icon(Icons.comment_outlined),
    ),
    _SettingsModel(
      type: .dynSetting,
      subtitle: '过滤、屏蔽、默认展示等',
      icon: Icon(CustomIcons.motion_photos_on_outlined),
    ),
    _SettingsModel(
      type: .styleSetting,
      subtitle: '横屏适配（平板）、侧栏、列宽、首页、动态红点、主题、字号、图片、帧率等',
      icon: Icon(Icons.style_outlined),
    ),
    _SettingsModel(
      type: .extraSetting,
      subtitle: '震动、搜索、收藏、ai、评论、动态、代理、更新检查等',
      icon: Icon(Icons.extension_outlined),
    ),
    _SettingsModel(
      type: SettingType.experimentalSetting,
      subtitle: '沉浸光感导航栏、状态栏回顶、接续、后台下载等',
      icon: Icon(Icons.science_outlined),
    ),
    _SettingsModel(
      type: .webdavSetting,
      icon: Icon(MdiIcons.databaseCogOutline),
    ),
    _SettingsModel(
      type: .about,
      icon: Icon(Icons.info_outline),
    ),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    theme = Theme.of(context);
    _isPortrait = MediaQuery.sizeOf(context).isPortrait;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = theme.brightness == Brightness.dark;
    final pageBg = isDark ? const Color(0xFF0E0E10) : const Color(0xFFF5F6F8);
    final dividerColor = (isDark ? Colors.white : Colors.black).withValues(
      alpha: 0.08,
    );
    return ListenableBuilder(
      listenable: _thirdPaneController,
      builder: (context, _) {
        final bool thirdOpen = _thirdPaneController.isOpen;
        final bool portraitStage1 =
            _isPortrait && _portraitCategorySelected && !thirdOpen;
        final bool portraitStage2 = _isPortrait && thirdOpen;
        final bool canPopRoot = !thirdOpen && !(_isPortrait && _portraitCategorySelected);
        return PopScope(
          canPop: canPopRoot,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            if (thirdOpen) {
              _thirdPaneController.close();
            } else if (_isPortrait && _portraitCategorySelected) {
              setState(() {
                _portraitCategorySelected = false;
              });
            }
          },
          child: SimpleScaffold(
            appBar: AppBar(
              title: Text(
                (_isPortrait && !_portraitCategorySelected && !thirdOpen)
                    ? '设置'
                    : _type.title,
              ),
            ),
            body: ColoredBox(
              color: pageBg,
              child: ViewSafeArea(
                child: SettingsThirdPaneScope(
                  controller: _thirdPaneController,
                  activeTitle: thirdOpen
                      ? _thirdPaneController.sourceItemTitle
                      : null,
                  portraitSecondIconOnly: portraitStage2,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final totalW = constraints.maxWidth;
                      const double railW = 62.0;
                      final double firstW;
                      final double secondW;
                      final double thirdW;
                      if (_isPortrait) {
                        if (portraitStage2) {
                          firstW = 0.0;
                          secondW = railW;
                          thirdW = (totalW - railW - 1).clamp(0.0, totalW);
                        } else if (portraitStage1) {
                          firstW = railW;
                          secondW = (totalW - railW - 1).clamp(0.0, totalW);
                          thirdW = 0.0;
                        } else {
                          firstW = totalW;
                          secondW = 0.0;
                          thirdW = 0.0;
                        }
                      } else {
                        firstW = thirdOpen
                            ? (totalW * 0.20).clamp(210.0, 260.0)
                            : totalW * 0.40;
                        final double remainW = (totalW - firstW - 2).clamp(
                          0.0,
                          totalW,
                        );
                        secondW = thirdOpen
                            ? (remainW * 0.50).clamp(260.0, remainW)
                            : (totalW - firstW - 1).clamp(0.0, totalW);
                        thirdW = thirdOpen
                            ? (remainW - secondW).clamp(260.0, remainW)
                            : 0.0;
                      }
                      const animDuration = Duration(milliseconds: 400);
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AnimatedContainer(
                            duration: animDuration,
                            curve: _paneCurve,
                            width: firstW,
                            child: ClipRect(
                              child: firstW <= 1
                                  ? const SizedBox.shrink()
                                  : _buildList(
                                      theme,
                                      compact: !_isPortrait && thirdOpen,
                                      iconOnly: portraitStage1,
                                    ),
                            ),
                          ),
                          if (firstW > 1 && secondW > 1)
                            VerticalDivider(
                              width: 1,
                              color: dividerColor,
                            ),
                          AnimatedContainer(
                            duration: animDuration,
                            curve: _paneCurve,
                            width: secondW,
                            child: ClipRect(
                              child: secondW <= 1
                                  ? const SizedBox.shrink()
                                  : switch (_type) {
                                      .webdavSetting => const WebDavSettingPage(
                                        showAppBar: false,
                                      ),
                                      .experimentalSetting =>
                                        const ExperimentalPage(
                                          showAppBar: false,
                                        ),
                                      .about => const AboutPage(
                                        showAppBar: false,
                                      ),
                                      _ => CommonSetting(
                                        settingType: _type,
                                        showAppBar: false,
                                      ),
                                    },
                            ),
                          ),
                          if (thirdOpen && secondW > 1)
                            VerticalDivider(
                              width: 1,
                              color: dividerColor,
                            ),
                          AnimatedContainer(
                            duration: animDuration,
                            curve: _paneCurve,
                            width: thirdW,
                            child: ClipRect(
                              child: thirdOpen
                                  ? SettingsThirdPaneHost(
                                      controller: _thirdPaneController,
                                      paneWidth: thirdW,
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _thirdPaneController.dispose();
    _noAccount.close();
    super.dispose();
  }

  void _toPage(SettingType type) {
    if (_thirdPaneController.isOpen) {
      _thirdPaneController.close();
    }
    _type = type;
    if (_isPortrait) {
      _portraitCategorySelected = true;
    }
    setState(() {});
  }

  Widget _buildGlassGroup(
    bool isDark,
    List<Widget> children, {
    bool compact = false,
  }) {
    const radius = BorderRadius.all(Radius.circular(20));
    final dividerColor = (isDark ? Colors.white : Colors.black).withValues(
      alpha: 0.06,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(compact ? 8 : 14, 0, compact ? 8 : 14, 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.white.withValues(alpha: 0.86),
          borderRadius: radius,
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.11)
                : Colors.white.withValues(alpha: 0.95),
            width: 0.85,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.045),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Material(
            type: MaterialType.transparency,
            child: Theme(
              data: Theme.of(context).copyWith(
                hoverColor: (isDark ? Colors.white : Colors.black).withValues(
                  alpha: 0.06,
                ),
                splashColor: (isDark ? Colors.white : Colors.black).withValues(
                  alpha: 0.10,
                ),
                listTileTheme: Theme.of(context).listTileTheme.copyWith(
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < children.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: 1,
                          indent: 46,
                          endIndent: 12,
                          color: dividerColor,
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 1),
                        child: children[i],
                      ),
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

  Color? _getTileColor(ThemeData theme, SettingType type) {
    if ((_isPortrait && !_portraitCategorySelected) || type != _type) {
      return null;
    }
    final isDark = theme.brightness == Brightness.dark;
    return theme.colorScheme.primary.withValues(alpha: isDark ? 0.18 : 0.11);
  }

  Widget _buildIconOnlyTile({
    required ThemeData theme,
    required bool isDark,
    required String tooltip,
    required Widget icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        onTap: onTap,
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: selected
              ? BoxDecoration(
                  color: theme.colorScheme.primary.withValues(
                    alpha: isDark ? 0.18 : 0.11,
                  ),
                  borderRadius: const BorderRadius.all(Radius.circular(14)),
                )
              : null,
          child: IconTheme.merge(
            data: IconThemeData(
              color: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
            child: icon,
          ),
        ),
      ),
    );
  }

  Widget _buildList(
    ThemeData theme, {
    bool compact = false,
    bool iconOnly = false,
  }) {
    final isDark = theme.brightness == Brightness.dark;
    final padding = MediaQuery.viewPaddingOf(context);
    if (iconOnly) {
      return ListView(
        padding: EdgeInsets.only(top: 8, bottom: padding.bottom + 100),
        children: [
          _buildGlassGroup(
            isDark,
            [
              _buildIconOnlyTile(
                theme: theme,
                isDark: isDark,
                tooltip: '搜索设置',
                icon: const Icon(Icons.search, size: 20),
                selected: false,
                onTap: () => Get.toNamed('/settingsSearch'),
              ),
              ..._items
                  .take(_items.length - 1)
                  .map(
                    (item) => _buildIconOnlyTile(
                      theme: theme,
                      isDark: isDark,
                      tooltip: item.type.title,
                      icon: item.icon,
                      selected: item.type == _type,
                      onTap: () => _toPage(item.type),
                    ),
                  ),
            ],
            compact: true,
          ),
          _buildGlassGroup(
            isDark,
            [
              _buildIconOnlyTile(
                theme: theme,
                isDark: isDark,
                tooltip: '切换账号',
                icon: const Icon(Icons.switch_account_outlined),
                selected: false,
                onTap: () => LoginPageController.switchAccountDialog(context),
              ),
              Obx(
                () => _noAccount.value
                    ? const SizedBox.shrink()
                    : _buildIconOnlyTile(
                        theme: theme,
                        isDark: isDark,
                        tooltip: '退出登录',
                        icon: const Icon(Icons.logout_outlined),
                        selected: false,
                        onTap: () => _logoutDialog(context),
                      ),
              ),
              _buildIconOnlyTile(
                theme: theme,
                isDark: isDark,
                tooltip: _items.last.type.title,
                icon: _items.last.icon,
                selected: _items.last.type == _type,
                onTap: () => _toPage(_items.last.type),
              ),
            ],
            compact: true,
          ),
        ],
      );
    }

    TextStyle titleStyle = compact
        ? theme.textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w500)
        : theme.textTheme.titleMedium!;
    TextStyle subTitleStyle = theme.textTheme.labelMedium!.copyWith(
      color: theme.colorScheme.outline,
    );
    final tilePadding = compact
        ? const EdgeInsets.symmetric(horizontal: 10, vertical: 2)
        : null;
    return ListView(
      padding: EdgeInsets.only(top: 8, bottom: padding.bottom + 100),
      children: [
        _buildSearchItem(theme),
        _buildGlassGroup(
          isDark,
          _items
              .take(_items.length - 1)
              .map(
                (item) => ListTile(
                  dense: compact,
                  contentPadding: tilePadding,
                  horizontalTitleGap: compact ? 8 : null,
                  tileColor: _getTileColor(theme, item.type),
                  onTap: () => _toPage(item.type),
                  leading: item.icon,
                  title: Text(
                    item.type.title,
                    style: titleStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: (compact || item.subtitle == null)
                      ? null
                      : Text(item.subtitle!, style: subTitleStyle),
                ),
              )
              .toList(),
          compact: compact,
        ),
        _buildGlassGroup(
          isDark,
          [
            ListTile(
              dense: compact,
              contentPadding: tilePadding,
              horizontalTitleGap: compact ? 8 : null,
              onTap: () => LoginPageController.switchAccountDialog(context),
              leading: const Icon(Icons.switch_account_outlined),
              title: Text(
                '切换账号',
                style: titleStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Obx(
              () => _noAccount.value
                  ? const SizedBox.shrink()
                  : ListTile(
                      dense: compact,
                      contentPadding: tilePadding,
                      horizontalTitleGap: compact ? 8 : null,
                      leading: const Icon(Icons.logout_outlined),
                      onTap: () => _logoutDialog(context),
                      title: Text(
                        '退出登录',
                        style: titleStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
            ),
            ListTile(
              dense: compact,
              contentPadding: tilePadding,
              horizontalTitleGap: compact ? 8 : null,
              tileColor: _getTileColor(theme, _items.last.type),
              onTap: () => _toPage(_items.last.type),
              leading: _items.last.icon,
              title: Text(
                _items.last.type.title,
                style: titleStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          compact: compact,
        ),
      ],
    );
  }

  Future<void> _removeAccounts(Set<LoginAccount> accounts) async {
    await Accounts.deleteAll(accounts);
    if (mounted) _noAccount.value = Accounts.account.isEmpty;
  }

  static Future<LoginAccount?> _logoutWrapper(LoginAccount account) async {
    try {
      final res = await LoginHttp.logout(account);
      return res.isSuccess ? account : null;
    } catch (e, s) {
      Utils.reportError(e, s);
      return null;
    }
  }

  Future<void> _logoutDialog(BuildContext context) async {
    final result = await showDialog<Set<LoginAccount>>(
      context: context,
      builder: (context) => MultiSelectDialog<LoginAccount>(
        title: '选择要登出的账号uid',
        initValues: const Iterable.empty(),
        values: {
          for (final i in Accounts.account.values) i: i.mid.toString(),
        },
      ),
    );
    if (!context.mounted || result == null || result.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) {
        final isDark = theme.brightness == Brightness.dark;
        const radius = BorderRadius.all(Radius.circular(22));
        final subtleBtnStyle = TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          backgroundColor: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.04),
        );
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 28,
            vertical: 24,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: isDark ? 0.42 : 0.14,
                    ),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xCC1E1F24)
                          : Colors.white.withValues(alpha: 0.88),
                      borderRadius: radius,
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.14)
                            : Colors.white.withValues(alpha: 0.95),
                        width: 0.9,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '提示',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            "确认要退出以下账号登录吗\n\n${result.map((i) => i.mid).join('\n')}",
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            spacing: 8,
                            children: [
                              TextButton(
                                style: subtleBtnStyle,
                                onPressed: Get.back,
                                child: Text(
                                  '点错了',
                                  style: TextStyle(
                                    color: theme.colorScheme.outline,
                                  ),
                                ),
                              ),
                              TextButton(
                                style: subtleBtnStyle,
                                onPressed: () {
                                  Get.back();
                                  _removeAccounts(result);
                                },
                                child: Text(
                                  '仅登出',
                                  style: TextStyle(
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ),
                              TextButton(
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(12),
                                    ),
                                  ),
                                  backgroundColor: theme.colorScheme.primary
                                      .withValues(alpha: isDark ? 0.22 : 0.12),
                                ),
                                onPressed: () async {
                                  SmartDialog.showLoading();
                                  final res = await Future.wait(
                                    result.map(_logoutWrapper),
                                  );
                                  SmartDialog.dismiss();
                                  final logoutAccounts = res.nonNulls.toSet();
                                  if (logoutAccounts.isEmpty) {
                                    SmartDialog.showToast('所选账号均退出登录失败');
                                  } else {
                                    Get.back();
                                    _removeAccounts(logoutAccounts);
                                    if (logoutAccounts.length !=
                                        result.length) {
                                      result.removeWhere(
                                        logoutAccounts.contains,
                                      );
                                      SmartDialog.showToast(
                                        '账号 ${result.map((i) => i.mid).join(",")} 退出登录失败',
                                      );
                                    }
                                  }
                                },
                                child: Text(
                                  '确认',
                                  style: TextStyle(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchItem(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    const radius = BorderRadius.all(Radius.circular(18));
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.white.withValues(alpha: 0.86),
          borderRadius: radius,
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.11)
                : Colors.white.withValues(alpha: 0.95),
            width: 0.85,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.20 : 0.04),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => Get.toNamed('/settingsSearch'),
            borderRadius: radius,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      size: 18,
                      applyTextScaling: true,
                      Icons.search,
                      color: theme.colorScheme.outline,
                    ),
                    Text(
                      ' 搜索设置',
                      style: TextStyle(
                        height: 1,
                        color: theme.colorScheme.outline,
                      ),
                      strutStyle: const StrutStyle(height: 1, leading: 0),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
