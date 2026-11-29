import 'dart:ui';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/pages/webdav/webdav.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';

class WebDavSettingPage extends StatefulWidget {
  const WebDavSettingPage({
    super.key,
    this.showAppBar = true,
  });

  final bool showAppBar;

  @override
  State<WebDavSettingPage> createState() => _WebDavSettingPageState();
}

class _WebDavSettingPageState extends State<WebDavSettingPage> {
  final _uriCtr = TextEditingController(text: Pref.webdavUri);
  final _usernameCtr = TextEditingController(text: Pref.webdavUsername);
  final _passwordCtr = TextEditingController(text: Pref.webdavPassword);
  final _directoryCtr = TextEditingController(text: Pref.webdavDirectory);
  bool _obscureText = true;

  @override
  void dispose() {
    _uriCtr.dispose();
    _usernameCtr.dispose();
    _passwordCtr.dispose();
    _directoryCtr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showAppBar = widget.showAppBar;
    final padding = MediaQuery.viewPaddingOf(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final inputBorder = OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(14)),
      borderSide: BorderSide(
        color: isDark
            ? Colors.white.withValues(alpha: 0.12)
            : Colors.black.withValues(alpha: 0.10),
        width: 0.9,
      ),
    );
    final focusedBorder = OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(14)),
      borderSide: BorderSide(
        color: theme.colorScheme.primary,
        width: 1.4,
      ),
    );
    final fillColor = isDark
        ? Colors.white.withValues(alpha: 0.04)
        : Colors.black.withValues(alpha: 0.025);

    return SimpleScaffold(
      appBar: showAppBar ? AppBar(title: const Text('WebDAV 设置')) : null,
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          ListView(
            padding: padding.copyWith(
              top: 12,
              left: 14 + (showAppBar ? padding.left : 0),
              right: 14 + (showAppBar ? padding.right : 0),
              bottom: padding.bottom + 110,
            ),
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF191A1D).withValues(alpha: 0.94)
                      : Colors.white.withValues(alpha: 0.95),
                  borderRadius: const BorderRadius.all(Radius.circular(18)),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.black.withValues(alpha: 0.045),
                    width: 0.7,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.22 : 0.04,
                      ),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextField(
                        controller: _uriCtr,
                        decoration: InputDecoration(
                          labelText: '地址',
                          filled: true,
                          fillColor: fillColor,
                          border: inputBorder,
                          enabledBorder: inputBorder,
                          focusedBorder: focusedBorder,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _usernameCtr,
                        decoration: InputDecoration(
                          labelText: '用户',
                          filled: true,
                          fillColor: fillColor,
                          border: inputBorder,
                          enabledBorder: inputBorder,
                          focusedBorder: focusedBorder,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _passwordCtr,
                        autofillHints: const [AutofillHints.password],
                        decoration: InputDecoration(
                          labelText: '密码',
                          filled: true,
                          fillColor: fillColor,
                          border: inputBorder,
                          enabledBorder: inputBorder,
                          focusedBorder: focusedBorder,
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => _obscureText = !_obscureText),
                            icon: _obscureText
                                ? const Icon(Icons.visibility_rounded)
                                : const Icon(Icons.visibility_off_rounded),
                          ),
                        ),
                        obscureText: _obscureText,
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _directoryCtr,
                        decoration: InputDecoration(
                          labelText: '路径',
                          filled: true,
                          fillColor: fillColor,
                          border: inputBorder,
                          enabledBorder: inputBorder,
                          focusedBorder: focusedBorder,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonal(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(14)),
                        ),
                      ),
                      onPressed: WebDav().backup,
                      child: const Text('备份设置'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.tonal(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(14)),
                        ),
                      ),
                      onPressed: WebDav().restore,
                      child: const Text('恢复设置'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            right:
                kFloatingActionButtonMargin + (showAppBar ? padding.right : 0),
            bottom: kFloatingActionButtonMargin + padding.bottom,
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(24)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(
                      alpha: isDark ? 0.85 : 0.92,
                    ),
                    borderRadius: const BorderRadius.all(Radius.circular(24)),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.22),
                      width: 0.8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.primary.withValues(
                          alpha: 0.30,
                        ),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      borderRadius: const BorderRadius.all(Radius.circular(24)),
                      onTap: () async {
                        await GStorage.setting.putAll({
                          SettingBoxKey.webdavUri: _uriCtr.text,
                          SettingBoxKey.webdavUsername: _usernameCtr.text,
                          SettingBoxKey.webdavPassword: _passwordCtr.text,
                          SettingBoxKey.webdavDirectory: _directoryCtr.text,
                        });
                        if (_uriCtr.text.isEmpty) {
                          return;
                        }
                        try {
                          final res = await WebDav().init();
                          if (res.first) {
                            SmartDialog.showToast('配置成功');
                          } else {
                            SmartDialog.showToast('配置失败: ${res.second}');
                          }
                        } catch (e) {
                          SmartDialog.showToast('配置失败: ${e.toString()}');
                          return;
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.save_rounded,
                              size: 19,
                              color: theme.colorScheme.onPrimary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '保存配置',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: theme.colorScheme.onPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
