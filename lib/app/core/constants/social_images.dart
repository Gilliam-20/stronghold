/// Placeholder imagery for the social app.
///
/// Picsum seeds give a stable photo per seed string, and pravatar gives
/// stable portraits per number, so the sample feed looks the same on every
/// load. Swap these for real uploads once there's a backend.
class SocialImages {
  SocialImages._();

  static String photo(String seed, {int w = 1080, int h = 1080}) =>
      'https://picsum.photos/seed/$seed/$w/$h';

  static String portrait(String seed) => photo(seed, w: 1080, h: 1920);

  static String avatar(int n) => 'https://i.pravatar.cc/300?img=$n';

  /// The fixed set of photos offered in the Create screen (there's no device
  /// picker yet, so the user picks from this library).
  static const List<String> librarySeeds = [
    'sunrise-run', 'summit', 'barbell-dawn', 'journal', 'ocean-calm', 'city-grind',
    'forest-path', 'desk-focus', 'mountain-road', 'track-lane', 'coffee-plan', 'night-study',
  ];
}
