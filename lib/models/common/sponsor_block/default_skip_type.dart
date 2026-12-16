import 'package:PiliPlus/models/common/sponsor_block/segment_type.dart';
import 'package:PiliPlus/models/common/sponsor_block/skip_type.dart';

/// 各类别默认的跳过方式，与 BilibiliSponsorBlock 社区插件默认策略对齐：
/// - 赞助/恰饭、填充内容、音乐:非音乐部分、惊吓片段：总是跳过
/// - 无偿/自我推广、三连/互动提醒、精彩时刻、开场动画、结束画面：手动跳过
/// - 独家访问、回顾/概要：仅显示
/// - 离题闲聊/玩笑：禁用
const Map<SegmentType, SkipType> _defaultSkipTypes = {
  SegmentType.sponsor: SkipType.alwaysSkip,
  SegmentType.selfpromo: SkipType.skipManually,
  SegmentType.exclusive_access: SkipType.showOnly,
  SegmentType.interaction: SkipType.skipManually,
  SegmentType.poi_highlight: SkipType.skipManually,
  SegmentType.intro: SkipType.skipManually,
  SegmentType.outro: SkipType.skipManually,
  SegmentType.preview: SkipType.showOnly,
  SegmentType.padding: SkipType.alwaysSkip,
  SegmentType.filler: SkipType.disable,
  SegmentType.music_offtopic: SkipType.alwaysSkip,
  SegmentType.jumpscare: SkipType.alwaysSkip,
};

extension SegmentTypeDefaultSkip on SegmentType {
  SkipType get defaultSkipType => _defaultSkipTypes[this] ?? SkipType.skipOnce;
}
