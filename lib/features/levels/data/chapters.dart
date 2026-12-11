/// The campaign's three chapters (GAME_DESIGN §9) and their story intros,
/// shown on the level select and on each chapter's first briefing.
class Chapter {
  const Chapter(this.number, this.name, this.intro);

  final int number;
  final String name;
  final String intro;
}

/// Name of the colony's queen, the heroine of the story (M9.3).
const String queenName = 'Queen Maple';

const List<Chapter> chapters = [
  Chapter(
    1,
    'Backyard',
    'A storm has drowned the old nest. Queen Maple and a few brave '
        'workers start again under the backyard lawn.',
  ),
  Chapter(
    2,
    'Mushroom Forest',
    'The colony has outgrown the lawn. In the damp Mushroom Forest food '
        'is rich, but spiders and spring rain are waiting.',
  ),
  Chapter(
    3,
    'Rocky Underground',
    'Deep below the stones the colony can be safe from rain and spiders '
        'forever, if it survives the dark and the falling rocks.',
  ),
];

/// Chapter [number], or null when the campaign has no such chapter.
Chapter? chapterOf(int number) {
  for (final c in chapters) {
    if (c.number == number) return c;
  }
  return null;
}
