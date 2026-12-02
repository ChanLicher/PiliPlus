# PiliPlus HarmonyOS Custom Fork

[中文](README.md) | English

This repository is a personal fork based on the `ohos` branch of [dev4harmony/PiliPlus](https://github.com/dev4harmony/PiliPlus). Only the differences from the HarmonyOS upstream branch are listed below; for general features, build setup, and troubleshooting, please refer to the upstream repository.

## Demo

https://github.com/user-attachments/assets/8dd8fd6c-ac7b-4eb0-8071-40d6fbf17f9f

## Differences from Upstream

- **Native HarmonyOS Immersive Navigation**: Concentric floating capsule bottom bar in tablet landscape mode with one-handed reachability; minimalist icon-only top/bottom bars with transparent selected state, tightened progressive blur, and auto-dismissing overlay menus
- **App-Wide Immersive Light UI & Adaptive Multi-Pane Settings**: Unified frosted-glass styling across all pages, cards, comments (linear & threaded), episode/note/download sheets, direct messages, and player controls; adaptive 1:2:2 three-pane push layout in landscape and cascading icon-rail compression in portrait (instant-apply non-input options and trailing slider value readouts), left-opening player 3-dot sub-menus, plus global hover and comment-image mouse-click hygiene
- **Apple-Style Spring Transitions & Fluid Motion**: Physics-based Apple spring 4-way split push-out transitions and upward card entrance animations across video, Bangumi, live, and article cards; frosted semi-transparent floating spring viewer for comment/dynamic images, matching smooth push-out player fullscreen transitions, flicker-free mouse hover lift, and inertial wheel scrolling
- **Thread Ripper Acceleration & Playback Polish**: Ports [Bilibili-thread-ripper](https://github.com/MrTangLuyao/Bilibili-thread-ripper) (MIT License) for multi-threaded chunked downloading and multi-CDN racing with automatic direct fallback, plus instant search-card opening and reliable resume autoplay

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
