import 'package:flutter/material.dart';

import '../bn.dart';
import '../game_scope.dart';
import '../logic/rewards.dart';

/// The child's sticker book: one page per theme, earned stickers in colour,
/// the rest as grey outlines to collect.
class StickerBookScreen extends StatelessWidget {
  const StickerBookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = GameScope.of(context);
    final p = scope.player;
    final rewards = scope.content.rewards;
    final owned = p.stickers.toSet();
    return Scaffold(
      backgroundColor: const Color(0xFFFFF4D6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE9A23B),
        foregroundColor: Colors.white,
        title: Text('📒 স্টিকার বই (${bn(owned.length)} / ${bn(rewards.allStickers.length)})'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                '🐚 ${bn(p.shells)}',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'প্রতিটি নতুন ধাপ পার হলে একটি স্টিকার পাবে!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18),
            ),
            for (final page in rewards.pages) _Page(page: page, owned: owned),
          ],
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  final StickerPage page;
  final Set<String> owned;
  const _Page({required this.page, required this.owned});

  @override
  Widget build(BuildContext context) {
    final have = page.stickers.where((s) => owned.contains(s.id)).length;
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${page.title}  ${bn(have)}/${bn(page.stickers.length)}${have == page.stickers.length ? ' ✅' : ''}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in page.stickers) StickerTile(s, owned: owned.contains(s.id)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One sticker: in colour with its name when earned, a grey "?" when not.
class StickerTile extends StatelessWidget {
  final StickerDef sticker;
  final bool owned;
  final double size;
  const StickerTile(this.sticker, {super.key, this.owned = true, this.size = 72});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size + 22,
    decoration: BoxDecoration(
      color: owned ? const Color(0xFFFFF8E7) : const Color(0xFFEFEFEF),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: owned ? const Color(0xFFE9A23B) : Colors.black12, width: 2),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (!owned)
          Text(
            '?',
            style: TextStyle(fontSize: size * 0.45, color: Colors.black26),
          )
        else if (sticker.image != null)
          Image.asset(sticker.image!, height: size * 0.6)
        else
          Text(sticker.emoji, style: TextStyle(fontSize: size * 0.45)),
        Text(
          owned ? sticker.name : '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    ),
  );
}
