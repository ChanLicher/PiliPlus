# PiliPlus HarmonyOS Custom Fork

[中文](README.md) | English

This repository is a personal fork based on the `ohos` branch of [dev4harmony/PiliPlus](https://github.com/dev4harmony/PiliPlus). Only the differences from the HarmonyOS upstream branch are listed below; for general features, build setup, and troubleshooting, please refer to the upstream repository.

## Demo

https://github.com/user-attachments/assets/f3a47837-5c62-49f5-ae59-ccce2b8b492a

## Differences from Upstream

- **Native HarmonyOS Immersive Light Navigation**
  - Keeps the native floating bottom navigation bar in landscape mode on tablets, with smart one-handed holding-side reachability, automatic re-centering, and dynamic capsule width matched to button hover feedback
  - Minimalist icon-only top and bottom bars with balanced visual sizing, merged into a single glass header row on wide screens with symmetric progressive blur underneath
  - Coordinated popup menu routing with the native shell bars: opening 3-dot menus never hides the bottom bar, and switching tabs, navigating, or pressing Back automatically dismisses all floating overlays
- **App-Wide Immersive Light UI, Anchored Popovers & Hover Hygiene**
  - Unified neutral tint-free surface and luminous glass cards across Home tabs, Search & Results, Video Detail & Comments (including both linear and threaded reply views), Dynamics, Mine (History / Favorites / Watch Later / Offline Downloads), User Space tabs, Following list, Notifications & Direct Message Chat (glass bubbles, frosted input dock, and message settings), Video Chapters, SponsorBlock, and all Settings sub-pages
  - Unified row-anchored frosted-glass popovers across Settings and Player 3-dot sub-menus (supporting options, sliders, text inputs, and nested sub-menus), paired with HarmonyOS Next luminous capsule sliders and `11px` floating pill items
  - Segmented dual-capsule glass player top bar with screen-adaptive controls that pause auto-hiding while hovered, plus global `HoverGuard` cursor parking and focus-highlight governance to eliminate phantom hover or focus highlights on tab switches, popup dismissals, and touch/mouse switching
- **Radial Push-Out One-Shot Transitions & Fluid Fullscreen Motion**
  - Physics-based Apple spring zoom-in/zoom-out transitions across video cards app-wide (including Home, Hot, Rank, Search, Creator Space, Subscriptions, Related videos, History, Favorites, Watch Later, Dynamics, and Mine), with radial push-out of the underlying page anchored at the tapped card and instant scroll-wheel responsiveness on exit
  - Smooth spring-curved player fullscreen transition that expands the video while pushing adjacent intro and comment/related panels off-screen—and pulls them seamlessly back on exit—with locked panel geometry to avoid text reflow
  - Unified gentle card entrance animations, press bounce, flicker-free mouse-only hover lift (including History, Favorites, and Creator Space cards), and smooth high-refresh inertial mouse-wheel scrolling
- **Thread Ripper (Multi-Threaded Multi-CDN Acceleration)**
  - Ports [Bilibili-thread-ripper](https://github.com/MrTangLuyao/Bilibili-thread-ripper) (MIT License) for multi-threaded chunked downloading and multi-CDN racing, with auto/manual concurrency, custom nodes, and automatic direct-playback fallback
- **Repository & Update Check Integration**
  - Switches About source links and GitHub Releases update checks to this repository while preserving upstream links and version sync

## Download

Download builds from [Releases](../../releases), or follow the build instructions in [dev4harmony/PiliPlus](https://github.com/dev4harmony/PiliPlus).

## Disclaimer

PiliPlus is intended only for personal learning and testing. Please delete it within 24 hours of downloading. All APIs used are collected from official websites; this project does not provide any cracked content.

- Original author: [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- Upstream author: [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)

## Credits & Acknowledgements

- [dev4harmony/PiliPlus](https://github.com/dev4harmony/PiliPlus) (HarmonyOS upstream) and members of [dev4harmony/flutter-dev](https://github.com/orgs/dev4harmony/teams/flutter-dev)
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus) (PiliPlus main upstream)
- [lemonteaau/PiliPlus](https://github.com/lemonteaau/PiliPlus) (pure-Dart Thread Ripper proxy integration reference)
- [MrTangLuyao/Bilibili-thread-ripper](https://github.com/MrTangLuyao/Bilibili-thread-ripper) (original Thread Ripper project, MIT License)
- [ErBW_s](https://github.com/ErBWs) (`media_kit` HarmonyOS adaptation)
- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- All other developers and contributors
