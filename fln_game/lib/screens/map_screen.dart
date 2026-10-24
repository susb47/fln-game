import 'package:flutter/material.dart';

import '../audio/audio_manager.dart';

import '../bn.dart';
import '../dashboards/child_dashboard.dart';
import '../game_scope.dart';
import '../widgets/avatar.dart';
import '../widgets/trainer_picker.dart';
import '../widgets/sound_widgets.dart';
import '../rewards/certificates.dart';
import '../rewards/sticker_book.dart';
import 'achievements_screen.dart';
import 'auth_screen.dart';
import 'island_screen.dart';

/// The island map: one island per strand, from assets/config/islands.json.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  @override
  void initState() {
    super.initState();
    // Tuki greets the player once each time they sign in.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final scope = GameScope.of(context);
      scope.audio.sfx(Sfx.hello);
      scope.coach.welcome(scope.player.name);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scope = GameScope.of(context);
    final player = scope.player;
    final prog = scope.progression;
    return Scaffold(
      backgroundColor: const Color(0xFFBDE0FE),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1D3557),
        foregroundColor: Colors.white,
        leading: IconButton(
          tooltip: 'খেলোয়াড় বদলাও',
          onPressed: scope.store.signOut,
          icon: AvatarView(player.avatar, size: 34),
        ),
        title: Text(player.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          const TrainerButton(),
          const SoundButton(),
          IconButton(
            key: const ValueKey('my_progress'),
            tooltip: 'আমার অগ্রগতি',
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => ChildDashboard(profile: player))),
            icon: const Text('📊', style: TextStyle(fontSize: 24)),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const MissingVoiceBanner(),
            const Padding(padding: EdgeInsets.fromLTRB(12, 8, 12, 0), child: TrainerStrip()),
            _RewardsBar(
              items: [
                (
                  const ValueKey('achievements'),
                  '⭐',
                  bn(player.totalStars),
                  'তারা ও পুরস্কার',
                  const AchievementsScreen(),
                ),
                (
                  const ValueKey('sticker_book'),
                  '📒',
                  bn(player.stickers.length),
                  'স্টিকার',
                  const StickerBookScreen(),
                ),
                (
                  const ValueKey('shells'),
                  '🐚',
                  bn(player.shells),
                  'ঝিনুক',
                  const StickerBookScreen(),
                ),
                (
                  const ValueKey('certificates'),
                  '📜',
                  bn(player.certificates.length),
                  'সনদ',
                  const CertificatesScreen(),
                ),
              ],
            ),
            if (player.isGuest)
              Material(
                color: const Color(0xFFFFE8A3),
                child: ListTile(
                  leading: const Text('🙂', style: TextStyle(fontSize: 28)),
                  title: const Text('তুমি অতিথি। খেলা সেভ হচ্ছে না।'),
                  trailing: FilledButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CreateProfileScreen(fromGuest: true)),
                    ),
                    child: const Text('সেভ করো'),
                  ),
                ),
              ),
            Expanded(
              child: GridView.extent(
                maxCrossAxisExtent: 260,
                padding: const EdgeInsets.all(16),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  for (final island in scope.content.islands)
                    _IslandCard(
                      key: ValueKey('island_${island.id}'),
                      emoji: island.emoji,
                      title: island.title,
                      color: island.color,
                      unlocked: prog.isIslandUnlocked(island),
                      done: prog.completedIn(island.id),
                      total: scope.content.levelsOf(island.id).length,
                      onTap: () => prog.isIslandUnlocked(island)
                          ? Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => IslandScreen(islandId: island.id)),
                            )
                          : ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'আগে "${scope.content.island(island.unlockIsland!).title}" দ্বীপের '
                                  '${bn(island.unlockLevels)}টি ধাপ শেষ করো!',
                                  style: const TextStyle(fontSize: 18),
                                ),
                              ),
                            ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Big, tappable counters for the child's rewards, each opening its screen.
class _RewardsBar extends StatelessWidget {
  final List<(Key, String, String, String, Widget)> items;
  const _RewardsBar({required this.items});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
    child: Wrap(
      alignment: WrapAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final (key, emoji, value, label, screen) in items)
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            elevation: 1,
            child: InkWell(
              key: key,
              borderRadius: BorderRadius.circular(18),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 4),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          value,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            height: 1.1,
                          ),
                        ),
                        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _IslandCard extends StatelessWidget {
  final String emoji;
  final String title;
  final Color color;
  final bool unlocked;
  final int done;
  final int total;
  final VoidCallback onTap;

  const _IslandCard({
    super.key,
    required this.emoji,
    required this.title,
    required this.color,
    required this.unlocked,
    required this.done,
    required this.total,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: unlocked ? color : Colors.blueGrey.shade300,
      borderRadius: BorderRadius.circular(28),
      elevation: unlocked ? 4 : 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: FittedBox(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(unlocked ? emoji : '🔒', style: const TextStyle(fontSize: 56)),
                const SizedBox(height: 8),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: 140,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: total == 0 ? 0 : done / total,
                      minHeight: 10,
                      color: Colors.amber,
                      backgroundColor: Colors.white38,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${bn(done)} / ${bn(total)} ধাপ',
                  style: const TextStyle(fontSize: 18, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
