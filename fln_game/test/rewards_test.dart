import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fln_game/game_scope.dart';
import 'package:fln_game/logic/profile.dart';
import 'package:fln_game/logic/profile_store.dart';
import 'package:fln_game/logic/progression.dart';
import 'package:fln_game/rewards/certificates.dart';
import 'package:fln_game/rewards/sticker_book.dart';
import 'package:fln_game/screens/grownups_screen.dart';
import 'package:fln_game/widgets/trainer_actor.dart';

import 'helpers.dart';

void main() {
  final content = loadContent();
  Profile kid() => Profile(id: '1', name: 'রিয়া', avatar: '🐯', createdAt: DateTime(2026));

  test('rewards file: 100 stickers with unique ids, one per level', () {
    final all = content.rewards.allStickers;
    expect(content.errors, isEmpty);
    expect(all.length, greaterThanOrEqualTo(content.allLevels.length));
    expect(all.map((s) => s.id).toSet(), hasLength(all.length));
    for (final s in all) {
      expect(s.name, isNotEmpty, reason: s.id);
      expect(s.emoji, isNotEmpty, reason: s.id);
    }
    for (final i in content.islands) {
      expect(i.skills, isNotEmpty, reason: '${i.id} needs skills for its certificate');
      expect(i.story, isNotNull, reason: i.id);
    }
  });

  test('first pass pays most, replays pay little, fails pay a little', () {
    final p = kid();
    final prog = Progression(content, p);
    final l = content.levelsOf('counting').first;
    final first = prog.finishLevel(l, l.questions, 30);
    expect(first.shells, l.questions * 2 + 3);
    expect(first.sticker, isNotNull);
    expect(p.stickers, [first.sticker!.id]);
    final again = prog.finishLevel(l, l.questions, 30);
    expect(again.shells, 1);
    expect(again.sticker, isNull, reason: 'a sticker only for the first pass');
    final fail = prog.finishLevel(content.levelsOf('counting')[1], 3, 30);
    expect(fail.stars, 0);
    expect(fail.shells, 1);
    expect(p.shells, first.shells + 2);
  });

  test('finishing every level of an island earns its certificate once', () {
    final p = kid();
    final prog = Progression(content, p);
    final levels = content.levelsOf('pattern');
    LevelResult? last;
    for (final l in levels) {
      last = prog.finishLevel(l, l.questions, 30, DateTime(2026, 10, 24));
      if (l != levels.last) expect(last.certificate, isNull);
    }
    expect(last!.certificate?.id, 'pattern');
    expect(p.certificates['pattern'], '2026-10-24');
    expect(prog.finishLevel(levels.last, levels.last.questions, 30).certificate, isNull);
    expect(p.stickers, hasLength(levels.length));
  });

  test('rewards are saved and read back', () {
    final p = kid()
      ..shells = 42
      ..stickers.addAll(['animals_01', 'animals_02'])
      ..certificates['counting'] = '2026-10-24';
    final back = Profile.fromJson(p.toJson());
    expect(back.shells, 42);
    expect(back.stickers, ['animals_01', 'animals_02']);
    expect(back.certificates, {'counting': '2026-10-24'});
    // Old saves without rewards still load.
    final old = p.toJson()
      ..remove('shells')
      ..remove('stickers')
      ..remove('certificates');
    expect(Profile.fromJson(old).shells, 0);
  });

  testWidgets('sticker book and certificate screens show what was earned', (t) async {
    TrainerActor.idleMotion = false;
    addTearDown(() => TrainerActor.idleMotion = true);
    t.view.physicalSize = const Size(1080, 2200);
    t.view.devicePixelRatio = 2.7;
    addTearDown(t.view.reset);
    final p = kid()
      ..stickers.add('animals_01')
      ..shells = 7
      ..certificates['counting'] = '2026-10-24';
    final store = ProfileStore.memory([p])..signIn(p);
    Widget app(Widget home) => GameScope(
      content: content,
      store: store,
      child: MaterialApp(home: home),
    );
    await t.pumpWidget(app(const StickerBookScreen()));
    await t.pumpAndSettle();
    expect(find.text('বাঘ'), findsOneWidget);
    expect(find.textContaining('🐚 ৭'), findsOneWidget);

    await t.pumpWidget(app(const CertificatesScreen()));
    await t.pumpAndSettle();
    expect(find.text('দক্ষতা সনদ'), findsOneWidget);
    expect(find.text('রিয়া'), findsOneWidget);
    expect(find.text('২৪ অক্টোবর ২০২৬'), findsOneWidget);
    expect(find.byKey(const ValueKey('print_counting')), findsOneWidget);
  });

  testWidgets('grown-ups page deletes every player on this device', (t) async {
    t.view.physicalSize = const Size(1080, 2200);
    t.view.devicePixelRatio = 2.7;
    addTearDown(t.view.reset);
    final store = ProfileStore.memory([kid(), kid()]);
    await t.pumpWidget(
      GameScope(
        content: content,
        store: store,
        child: const MaterialApp(home: GrownupsScreen()),
      ),
    );
    await t.scrollUntilVisible(
      find.byKey(const ValueKey('delete_all')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await t.tap(find.byKey(const ValueKey('delete_all')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('confirm_delete_all')));
    await t.pumpAndSettle();
    expect(store.profiles, isEmpty);
  });
}
