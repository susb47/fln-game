/// Shells (ঝিনুক), stickers and certificates, from assets/config/rewards.json.
///
/// Rewards follow learning, not time spent: passing a level for the first time
/// pays the most, replaying an easy level pays very little, and nothing earned
/// is ever taken away. There is nothing to buy with real money.
library;

class StickerDef {
  final String id;
  final String emoji;
  final String name;

  /// An illustrated sticker, when there is one. Otherwise [emoji] is shown.
  final String? image;

  const StickerDef({required this.id, required this.emoji, required this.name, this.image});

  factory StickerDef.fromJson(Map<String, dynamic> j) => StickerDef(
    id: j['id'] as String,
    emoji: j['emoji'] as String? ?? '⭐',
    name: j['name'] as String? ?? '',
    image: j['image'] as String?,
  );
}

class StickerPage {
  final String id;
  final String title;
  final List<StickerDef> stickers;

  const StickerPage({required this.id, required this.title, required this.stickers});

  factory StickerPage.fromJson(Map<String, dynamic> j) => StickerPage(
    id: j['id'] as String,
    title: j['title'] as String? ?? '',
    stickers: [
      for (final s in (j['stickers'] as List? ?? []))
        StickerDef.fromJson(s as Map<String, dynamic>),
    ],
  );
}

/// How many shells each kind of play gives.
class ShellRules {
  final int firstPassPerCorrect;
  final int firstPassPerStar;
  final int newBestPerCorrect;
  final int replay;
  final int failPerTwoCorrect;

  const ShellRules({
    this.firstPassPerCorrect = 2,
    this.firstPassPerStar = 1,
    this.newBestPerCorrect = 1,
    this.replay = 1,
    this.failPerTwoCorrect = 1,
  });

  factory ShellRules.fromJson(Map<String, dynamic>? j) {
    int v(String k, int d) => (j?[k] as num?)?.toInt() ?? d;
    return ShellRules(
      firstPassPerCorrect: v('first_pass_per_correct', 2),
      firstPassPerStar: v('first_pass_per_star', 1),
      newBestPerCorrect: v('new_best_per_correct', 1),
      replay: v('replay', 1),
      failPerTwoCorrect: v('fail_per_two_correct', 1),
    );
  }

  /// Shells for one finished level.
  /// [firstPass]: passed now and never before. [newBest]: more stars than ever before.
  int forLevel({
    required int correct,
    required int stars,
    required bool firstPass,
    required bool newBest,
  }) {
    if (stars == 0) return (correct ~/ 2) * failPerTwoCorrect;
    if (firstPass) return correct * firstPassPerCorrect + stars * firstPassPerStar;
    if (newBest) return correct * newBestPerCorrect;
    return replay;
  }
}

class Rewards {
  final ShellRules shells;
  final List<StickerPage> pages;

  const Rewards({this.shells = const ShellRules(), this.pages = const []});

  static const none = Rewards();

  List<StickerDef> get allStickers => [for (final p in pages) ...p.stickers];

  StickerDef? sticker(String id) {
    for (final s in allStickers) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// The next sticker a child doesn't have yet, in book order.
  StickerDef? nextSticker(Iterable<String> owned) {
    final have = owned.toSet();
    for (final s in allStickers) {
      if (!have.contains(s.id)) return s;
    }
    return null;
  }

  factory Rewards.fromJson(Map<String, dynamic> j) => Rewards(
    shells: ShellRules.fromJson(j['shells'] as Map<String, dynamic>?),
    pages: [
      for (final p in (j['pages'] as List? ?? [])) StickerPage.fromJson(p as Map<String, dynamic>),
    ],
  );
}
