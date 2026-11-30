# PiliPlus 鸿蒙个人定制版

中文 | [English](README.en.md)

本仓库基于 [dev4harmony/PiliPlus](https://github.com/dev4harmony/PiliPlus)（`ohos` 分支）构建，仅记录相对鸿蒙上游分支的差异改动。基础功能、编译环境配置与常见问题请直接参考上游仓库说明。

## 效果演示

https://github.com/user-attachments/assets/f3a47837-5c62-49f5-ae59-ccce2b8b492a

## 相对上游的差异改动

- **鸿蒙原生沉浸光感导航**
  - 平板等横屏场景支持保留原生悬浮底栏，支持单手「智感握姿」自动贴边与回中，底栏胶囊宽度随按钮自适应并贴合悬停反馈
  - 极简纯图标顶/底栏（图标视觉比例统一），宽屏合并为单行光感顶栏，顶底栏下方均带对称渐进模糊衬底
  - 原生底栏与浮层菜单路由深度联动：打开三点菜单不误隐底栏，切 Tab、跳页或返回时自动回收浮层绝不残留
- **全站沉浸光感界面、就近锚点浮层与悬停治理**
  - 全站统一无色偏中性底色与通透光感卡片，完整覆盖首页全分类、搜索与结果页、视频详情与评论区（含楼中楼线性/树状视图）、动态、“我的”页（观看记录/收藏夹/稍后再看/离线缓存）、个人空间全部分区、关注列表、消息通知中心（含私信对话气泡、玻璃输入栏与消息设置）、分段信息、空降助手及全部设置子页
  - 设置页与播放器三点二级菜单全面统一为行级左对齐就近锚点毛玻璃浮层（支持选项、滑块、输入框与嵌套子菜单），全局接入鸿蒙沉浸光感胶囊滑块与 `11px` 悬浮胶囊选项，所有弹窗与菜单内外质感一致
  - 播放器顶栏采用双胶囊悬浮毛玻璃分段布局并自适应屏幕尺寸，鼠标悬停时暂停自动隐藏；内置全局 `HoverGuard` 虚拟光标停泊与焦点策略治理，彻底消除切页、关弹窗与键鼠/触屏混用时的伪悬停及焦点误亮
- **一镜到底径向推开转场与全屏流体动效**
  - 全站视频卡片（涵盖首页、热门、排行、搜索及 UP 主主页、订阅详情、相关推荐、观看记录、收藏夹、稍后再看、动态、“我的”页）全面接入苹果物理弹簧曲线一镜到底转场，打开视频时下层页面以被点击卡片为原点向外径向推开、退出时平滑收回并即刻响应滚轮滑动
  - 播放器全屏切换采用阻尼曲线贴边平滑展开：进入全屏时播放器流畅扩大并将下方简介与右侧评论/相关区推出视口，退出全屏时反向拉回，全程锁定面板尺寸零重排卡顿
  - 全站卡片（含历史记录、我的收藏各分类与 UP 主主页）统一柔和入场动画、按压回弹与仅鼠标触发的零闪帧微浮悬停，搭配高刷平滑惯性鼠标滚轮滚动
- **线程撕裂者（多线程多节点下载加速）**
  - 移植 [Bilibili-thread-ripper](https://github.com/MrTangLuyao/Bilibili-thread-ripper)（MIT 协议）实现多线程分片下载与多节点竞速，支持自动/手动并发与自定义节点，异常自动回退直连
- **仓库与更新检查适配**
  - 设置「关于」页源码链接与更新检查已切换至本仓库，保留上游仓库链接与版本号同步

## 下载

可在右侧 [Releases](../../releases) 下载构建产物，或参考 [dev4harmony/PiliPlus](https://github.com/dev4harmony/PiliPlus) 自行编译。

## 声明

此项目（PiliPlus）仅用于个人学习与测试，请于下载后 24 小时内删除。所用 API 皆从官方网站收集，不提供任何破解内容。

- 原作者：[guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- 上游作者：[orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)

## 引用与致谢

- [dev4harmony/PiliPlus](https://github.com/dev4harmony/PiliPlus)（鸿蒙版上游仓库）及 [dev4harmony/flutter-dev](https://github.com/orgs/dev4harmony/teams/flutter-dev) 成员
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)（PiliPlus 主线上游）
- [lemonteaau/PiliPlus](https://github.com/lemonteaau/PiliPlus)（纯 Dart 线程撕裂者播放代理实现参考）
- [MrTangLuyao/Bilibili-thread-ripper](https://github.com/MrTangLuyao/Bilibili-thread-ripper)（线程撕裂者原项目，MIT License）
- [ErBW_s](https://github.com/ErBWs)（`media_kit` 鸿蒙适配者）
- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- 以及所有开发者和贡献者
