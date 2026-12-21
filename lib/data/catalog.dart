import '../models/jersey.dart';

/// Demo catalogue. The shirt photos and club crests belong to the clubs, kit
/// makers and photographers (see assets/kits/SOURCES.md): fine for a demo on
/// your own PC, but selling these needs licensed stock and images.
///
/// Ratings and review counts are sample data for the demo.
final List<Jersey> catalog = [
  // Clubs, 26/27
  _kit('real_madrid_home', 'Real Madrid', 'Home 26/27', KitCategory.clubs, 9499,
      'White home shirt with dark green collar and cuffs and pink shoulder stripes.',
      tag: 'HOT', soldOut: {'XXL'}),
  _kit('barcelona_home', 'FC Barcelona', 'Home 26/27', KitCategory.clubs, 9499,
      'Blaugrana stripes in deep claret and blue. Sweat-wicking fabric for match day.'),
  _kit('man_united_home', 'Manchester United', 'Home 26/27', KitCategory.clubs, 8999,
      'Classic red home shirt with a polo collar and white trim. Soft recycled polyester.',
      soldOut: {'S'}),
  _kit('liverpool_home', 'Liverpool', 'Home 26/27', KitCategory.clubs, 8999,
      'Deep red home shirt with a white graphic print. Mesh side panels keep you cool.'),
  _kit('arsenal_home', 'Arsenal', 'Home 26/27', KitCategory.clubs, 8999,
      'Red body with white sleeves, the classic Arsenal look. Stretch fabric with bonded seams.',
      tag: 'HOT'),
  _kit('tottenham_home', 'Tottenham Hotspur', 'Home 26/27', KitCategory.clubs, 8999,
      'White shirt with navy side panels and trim.'),
  _kit('tottenham_away', 'Tottenham Hotspur', 'Away 26/27', KitCategory.clubs, 8999,
      'Navy shirt with a bold purple and orange diagonal print.'),
  _kit('bayern_home', 'Bayern Munich', 'Home 26/27', KitCategory.clubs, 8999,
      'Red home shirt with fine pinstripes and white trim. Light, breathable knit.'),
  _kit('dortmund_home', 'Borussia Dortmund', 'Home 26/27', KitCategory.clubs, 8499,
      'Yellow shirt with a black collar and black trim.'),
  _kit('dortmund_away', 'Borussia Dortmund', 'Away 26/27', KitCategory.clubs, 8499,
      'Black shirt with a tonal graphic and yellow details.'),
  _kit('leverkusen_home', 'Bayer Leverkusen', 'Home 26/27', KitCategory.clubs, 8499,
      'Black and red stripes with a black collar.'),
  _kit('leverkusen_away', 'Bayer Leverkusen', 'Away 26/27', KitCategory.clubs, 8499,
      'White shirt with a blue marbled print across the shoulders and sleeves.'),
  _kit('juventus_home', 'Juventus', 'Home 26/27', KitCategory.clubs, 8499,
      'The famous black and white stripes. Soft brushed finish, regular fit.',
      soldOut: {'M'}),
  _kit('roma_home', 'AS Roma', 'Home 26/27', KitCategory.clubs, 8499,
      'Deep red shirt with orange and yellow shoulder stripes.'),
  _kit('roma_away', 'AS Roma', 'Away 26/27', KitCategory.clubs, 8499,
      'Cream shirt with a red and yellow band across the chest.'),
  _kit('atalanta_home', 'Atalanta', 'Home 26/27', KitCategory.clubs, 8499,
      'Black and blue stripes with a black collar.'),
  _kit('atalanta_away', 'Atalanta', 'Away 26/27', KitCategory.clubs, 8499,
      'White shirt with a blue and black check pattern on the shoulders.'),
  _kit('psg_home', 'Paris Saint-Germain', 'Home 26/27', KitCategory.clubs, 8999,
      'Navy home shirt with the red and white centre stripe. Lightweight, sweat-wicking fabric.',
      soldOut: {'L', 'XL'}),
  _kit('marseille_home', 'Olympique de Marseille', 'Home 26/27', KitCategory.clubs, 8499,
      'White shirt with sky blue details and a striped collar.'),
  _kit('marseille_away', 'Olympique de Marseille', 'Away 26/27', KitCategory.clubs, 8499,
      'Navy shirt with an all-over blue print and light blue trim.'),
  _kit('ajax_home', 'Ajax', 'Home 26/27', KitCategory.clubs, 8499,
      'White shirt with the broad red centre panel.'),
  _kit('ajax_away', 'Ajax', 'Away 26/27', KitCategory.clubs, 8499,
      'Black shirt with gold trim and a subtle tonal pattern.'),
  _kit('porto_home', 'FC Porto', 'Home 26/27', KitCategory.clubs, 8499,
      'Blue and white stripes with a white collar.'),
  _kit('porto_away', 'FC Porto', 'Away 26/27', KitCategory.clubs, 8499,
      'Burgundy shirt with a buttoned collar.'),
  _kit('boca_juniors_home', 'Boca Juniors', 'Home 26/27', KitCategory.clubs, 7999,
      'Navy shirt with the yellow band across the chest.'),
  _kit('boca_juniors_away', 'Boca Juniors', 'Away 26/27', KitCategory.clubs, 7999,
      'White and grey pinstripes with navy trim.'),
  _kit('al_ahly_home', 'Al Ahly', 'Home 26/27', KitCategory.clubs, 7499,
      'Red shirt with tonal stripes and gold details.',
      tag: 'NEW'),
  _kit('al_ahly_away', 'Al Ahly', 'Away 26/27', KitCategory.clubs, 7499,
      'Black shirt with a tonal check pattern and gold details.'),

  // National teams, 26/27
  _kit('germany_home', 'Germany', 'Home 26/27', KitCategory.national, 9499,
      'White shirt with a black, red and gold chest design.',
      tag: 'NEW'),
  _kit('germany_away', 'Germany', 'Away 26/27', KitCategory.national, 9499,
      'Navy shirt with a teal pattern and collar.'),
  _kit('mexico_home', 'Mexico', 'Home 26/27', KitCategory.national, 9499,
      'Green shirt with an all-over Aztec calendar print.'),
  _kit('mexico_away', 'Mexico', 'Away 26/27', KitCategory.national, 9499,
      'White shirt with a red and green collar.'),
  _kit('colombia_home', 'Colombia', 'Home 26/27', KitCategory.national, 9499,
      'Yellow shirt with a tonal floral print and multicolour shoulder stripes.'),
  _kit('colombia_away', 'Colombia', 'Away 26/27', KitCategory.national, 9499,
      'Teal shirt with fine stripes and green trim.'),
  _kit('croatia_home', 'Croatia', 'Home 26/27', KitCategory.national, 9499,
      'The red and white checks.'),
  _kit('croatia_away', 'Croatia', 'Away 26/27', KitCategory.national, 9499,
      'Blue shirt with a tonal pattern and red trim.'),

  // Retro, 30% off
  _retro('retro_netherlands_home_1988', 'Netherlands', '1988 Home',
      'Orange with a geometric tonal pattern. Worn when the Dutch won Euro 88.',
      tag: '-30%', soldOut: {'S'}),
  _retro('retro_west_germany_home_1990', 'West Germany', '1990 Home',
      'White with the black, red and gold zigzag. Italia 90 winners.'),
  _retro('retro_liverpool_home_1993_95', 'Liverpool', '1993-95 Home',
      'Red with white chevrons down the sides and a green and white collar.'),
  _retro('retro_brazil_home_1994', 'Brazil', '1994 Home',
      'Yellow with a green collar, worn when Brazil won USA 94.'),
  _retro('retro_ajax_home_1995_96', 'Ajax', '1995-96 Home',
      'Red and white with a buttoned collar, from the season after their Champions League win.'),
  _retro('retro_france_home_1998', 'France', '1998 Home',
      'Navy with red and white chest stripes. Worn when France won the 1998 World Cup.'),
  _retro('retro_brazil_home_2002', 'Brazil', '2002 Home',
      'Yellow with green side panels. 2002 World Cup winners.'),
  _retro('retro_arsenal_home_2005_06', 'Arsenal', '2005-06 Home',
      'Redcurrant with gold details, made for the last season at Highbury.'),
  _retro('retro_man_united_home_2007_08', 'Manchester United', '2007-08 Home',
      'Red with white collar trim. Champions League winners in 2008.'),
  _retro('retro_barcelona_home_2008_09', 'FC Barcelona', '2008-09 Home',
      'Half blue, half claret, from the treble-winning season.',
      tag: '-30%'),
  _retro('retro_dortmund_home_2013_14', 'Borussia Dortmund', '2013-14 Home',
      'Yellow with black side stripes.'),
];

Jersey jerseyById(String id) => catalog.firstWhere((j) => j.id == id);

List<Jersey> get trending => catalog.where((j) => j.tag != null).toList();

int _seed = 0;

/// Sample rating between 4.5 and 4.9, and a review count, for the demo.
(double, int) _sampleRating() {
  final n = _seed++;
  return (4.5 + (n * 7 % 5) / 10, 180 + (n * 337 % 1700));
}

Jersey _kit(
  String id,
  String team,
  String kit,
  KitCategory category,
  int cents,
  String description, {
  String? tag,
  Set<String> soldOut = const {},
}) {
  final (rating, reviews) = _sampleRating();
  return Jersey(
    id: id,
    team: team,
    kit: kit,
    category: category,
    priceCents: cents,
    photo: 'assets/kits/$id.png',
    description: description,
    rating: rating,
    reviews: reviews,
    tag: tag,
    soldOutSizes: soldOut,
  );
}

/// Retro shirts are on the Matchday deal: 30% off $99.99.
Jersey _retro(
  String id,
  String team,
  String kit,
  String description, {
  String? tag,
  Set<String> soldOut = const {},
}) {
  final (rating, reviews) = _sampleRating();
  return Jersey(
    id: id,
    team: team,
    kit: kit,
    category: KitCategory.retro,
    priceCents: 6999,
    wasCents: 9999,
    photo: 'assets/kits/$id.png',
    description: description,
    rating: rating,
    reviews: reviews,
    tag: tag,
    soldOutSizes: soldOut,
  );
}
