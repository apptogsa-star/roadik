/// Local demo clips paired with the existing reel posters.
/// Keep the MP4 assets alongside their WebP posters in assets/images/reels/.
class ReelDemoMedia {
  static const Map<String, String> videoByPoster = {
    'assets/images/reels/reel_batteries.webp':
        'assets/images/reels/reel_batteries.mp4',
    'assets/images/reels/reel_electrical.webp':
        'assets/images/reels/reel_electrical.mp4',
    'assets/images/reels/reel_maintenance.webp':
        'assets/images/reels/reel_maintenance.mp4',
    'assets/images/reels/reel_new_cars.webp':
        'assets/images/reels/reel_new_cars.mp4',
    'assets/images/reels/reel_ppf.webp': 'assets/images/reels/reel_ppf.mp4',
    'assets/images/reels/reel_roadside.webp':
        'assets/images/reels/reel_roadside.mp4',
    'assets/images/reels/reel_used_cars.webp':
        'assets/images/reels/reel_used_cars.mp4',
  };

  static String videoForPoster(String poster) {
    final video = videoByPoster[poster];
    if (video == null) {
      throw ArgumentError.value(
        poster,
        'poster',
        'No demo video for this reel',
      );
    }
    return video;
  }
}
