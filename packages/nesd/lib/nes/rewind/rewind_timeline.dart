import 'package:flutter/foundation.dart';
import 'package:nesd/nes/rewind/rewind_thumbnails.dart';

@immutable
class const RewindTimeline({
  required final int oldestSequence,
  required final int newestSequence,
  required final int captureInterval,
  required final int frameRate,
  required final List<RewindThumbnail> thumbnails,
  required final int thumbnailWidth,
  required final int thumbnailHeight,
});
