import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class VideoUtils {
  static bool isYouTubeUrl(String url) {
    return url.contains('youtube.com') || url.contains('youtu.be');
  }

  static String? getYouTubeVideoId(String url) {
    return YoutubePlayer.convertUrlToId(url);
  }

  static bool isDirectVideoUrl(String url) {
    final lowerUrl = url.toLowerCase();
    return lowerUrl.endsWith('.mp4') || 
           lowerUrl.endsWith('.mov') || 
           lowerUrl.endsWith('.avi') || 
           lowerUrl.endsWith('.mkv') ||
           lowerUrl.contains('video');
  }

  static VideoType getVideoType(String url) {
    if (isYouTubeUrl(url)) {
      return VideoType.youtube;
    } else if (isDirectVideoUrl(url)) {
      return VideoType.direct;
    } else {
      return VideoType.unknown;
    }
  }
}

enum VideoType {
  youtube,
  direct,
  unknown,
}

