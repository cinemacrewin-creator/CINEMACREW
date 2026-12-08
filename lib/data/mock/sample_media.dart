/// Local, bundled sample media. Every image in the demo comes from here,
/// so the app works fully offline. Swap for network/CDN URLs once a backend exists.
abstract final class SampleMedia {
  static String profile(int n) => 'assets/images/profiles/p${n.toString().padLeft(2, '0')}.jpg';
  static String still(int n) => 'assets/images/portfolio/still_${n.toString().padLeft(2, '0')}.jpg';
  static String work(String name) => 'assets/images/portfolio/$name.jpg';

  static const workNames = [
    'clapper', 'projector', 'seats_dark', 'reels', 'cinema_neon', 'theatre', 'audience', 'seats_red',
    'mountain_shooter', 'camera_top', 'camera_lens', 'road', 'peaks', 'cliffs', 'forest', 'valley', 'lake',
    'city_aerial', 'skyline', 'street', 'night_sky', 'music_room', 'concert_smoke', 'concert_lights',
    'neon_sign', 'ballet', 'dancer', 'street_dance', 'drums', 'taj', 'india_gate', 'heritage', 'brushes',
    'paint', 'makeup', 'makeup_brushes', 'wardrobe', 'rack', 'studio', 'mic', 'retro_tech', 'editing',
    'desk', 'pen', 'slate', 'top', 'corridor', 'beach', 'dj', 'crowd',
  ];

  /// "Device gallery" offered by the mock image picker for portfolio uploads.
  static List<String> get portfolioLibrary => [
        for (final n in workNames) work(n),
        for (var i = 1; i <= 9; i++) still(i),
      ];

  /// "Device gallery" offered by the mock image picker for profile photos.
  static List<String> get portraitLibrary => [
        still(8), still(6), still(7), still(9), still(4), still(1), still(2), still(5), still(3),
      ];
}
