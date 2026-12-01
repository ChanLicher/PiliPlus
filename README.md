# PiliPlus 鸿蒙个人定制版

中文 | [English](README.en.md)

本仓库基于 [dev4harmony/PiliPlus](https://github.com/dev4harmony/PiliPlus)（`ohos` 分支）构建，仅记录相对鸿蒙上游分支的差异改动。基础功能、编译环境配置与常见问题请直接参考上游仓库说明。

## 效果演示

https://github.com/user-attachments/assets/8dd8fd6c-ac7b-4eb0-8071-40d6fbf17f9f

## 相对上游的差异改动

- **鸿蒙原生沉浸光感导航**：平板横屏支持保留原生悬浮底栏与「智感握姿」贴边；极简纯图标顶/底栏搭配对称渐进模糊，浮层菜单与底栏联动且切页自动回收
- **全站沉浸光感 UI 与浮层统一**：全站页面、卡片、评论区（含树状视图）、消息私信、播放页控件与弹窗全面光感化；设置与播放器二级菜单统一为行级就近锚点毛玻璃浮层与鸿蒙胶囊滑块，并加入全局悬停治理消除伪悬停与焦点误亮
- **苹果弹簧一镜到底与流畅动效**：全站视频卡片接入苹果物理弹簧一镜到底转场，打开时周围元素四向切分推开、退出时平滑合拢；播放器全屏切换同步实现周围面板平滑推开与拉回，搭配全站卡片微浮悬停与高刷惯性滚轮滚动
- **线程撕裂者加速**：移植 [Bilibili-thread-ripper](https://github.com/MrTangLuyao/Bilibili-thread-ripper)（MIT 协议）支持多线程分片下载与多节点竞速，异常自动回退直连
- **仓库与更新适配**：设置「关于」页源码链接与更新检查已切换至本仓库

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
