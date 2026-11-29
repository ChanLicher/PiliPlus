import 'package:PiliPlus/common/widgets/glass_menu_route.dart';
import 'package:PiliPlus/common/widgets/glass_icon_button.dart';
import 'package:PiliPlus/pages/common/page_order/page_order_mixin.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart';

mixin PageOrderBtnMixin<S extends StatefulWidget, R, T> on State<S> {
  PageOrderMixin<R, T> get controller;

  Widget get pageOrderBtn => Builder(
    builder: (context) => GlassAppBarButton(
      icon: controller.pageDesc
          ? MdiIcons.sortNumericDescending
          : MdiIcons.sortNumericAscending,
      iconSize: 19,
      onPressed: () => showGlassActionMenu(
        context: context,
        minWidth: 120,
        items: [
          GlassActionMenuItem(
            label: '正序',
            selected: !controller.pageDesc,
            onTap: () {
              controller.updatePageOrder(false);
              (context as Element).markNeedsBuild();
            },
          ),
          GlassActionMenuItem(
            label: '倒序',
            selected: controller.pageDesc,
            onTap: () {
              controller.updatePageOrder(true);
              (context as Element).markNeedsBuild();
            },
          ),
        ],
      ),
    ),
  );
}
