import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../brand.dart';
import '../bn.dart';
import '../data/content.dart';
import '../game_scope.dart';
import '../logic/profile.dart';
import '../widgets/adult_gate.dart';
import '../widgets/avatar.dart';
import '../widgets/sound_widgets.dart';

/// "My certificates": one দক্ষতা সনদ per finished island, plus the ones still to earn.
class CertificatesScreen extends StatelessWidget {
  const CertificatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = GameScope.of(context);
    final p = scope.player;
    return Scaffold(
      backgroundColor: const Color(0xFFF4EFE6),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7A5C2E),
        foregroundColor: Colors.white,
        title: const Text('📜 আমার সনদ'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Earned certificates first, then the ones still to earn.
            for (final island in [
              ...scope.content.islands.where((i) => p.certificates.containsKey(i.id)),
              ...scope.content.islands.where((i) => !p.certificates.containsKey(i.id)),
            ])
              if (p.certificates.containsKey(island.id))
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    children: [
                      CertificateView(profile: p, island: island),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        key: ValueKey('print_${island.id}'),
                        onPressed: () async {
                          if (await askAdult(context) && context.mounted) {
                            await printCertificate(context, p, island);
                          }
                        },
                        icon: const Icon(Icons.print_rounded),
                        label: const Text('প্রিন্ট / PDF (বড়দের জন্য)'),
                      ),
                    ],
                  ),
                )
              else
                Card(
                  color: Colors.white,
                  child: ListTile(
                    leading: Text('🔒 ${island.emoji}', style: const TextStyle(fontSize: 28)),
                    title: Text('${island.title} দ্বীপের সনদ'),
                    subtitle: Text(
                      'দ্বীপের সব ধাপ শেষ করলে পাবে '
                      '(${bn(scope.progression.completedIn(island.id))}/'
                      '${bn(scope.content.levelsOf(island.id).length)})',
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

/// The certificate itself, drawn as a widget so Bangla text looks right on
/// screen and in the PDF (the PDF holds a picture of this widget).
class CertificateView extends StatelessWidget {
  final Profile profile;
  final IslandDef island;
  const CertificateView({super.key, required this.profile, required this.island});

  @override
  Widget build(BuildContext context) {
    final scope = GameScope.of(context);
    final stars = scope.progressionFor(profile).starsIn(island.id);
    final maxStars = scope.content.levelsOf(island.id).length * 3;
    final date = DateTime.tryParse(profile.certificates[island.id] ?? '') ?? DateTime.now();
    final trainer = scope.cast.trainer(profile.trainer);
    const ink = Color(0xFF3D2B12);
    return AspectRatio(
      aspectRatio: 1.414,
      child: FittedBox(
        child: Container(
          width: 840,
          height: 594,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBF0),
            border: Border.all(color: island.color, width: 10),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 20),
            decoration: BoxDecoration(border: Border.all(color: const Color(0xFFC9A44C), width: 3)),
            child: Column(
              children: [
                Row(
                  children: [
                    Image.asset(Brand.appIcon, height: 64),
                    const Spacer(),
                    Text(
                      Brand.appName,
                      style: TextStyle(
                        fontSize: 22,
                        color: island.color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Image.asset(Brand.companyLogo, height: 56),
                  ],
                ),
                const Text(
                  'দক্ষতা সনদ',
                  style: TextStyle(fontSize: 46, fontWeight: FontWeight.bold, color: ink),
                ),
                const Text('এই সনদটি দেওয়া হলো', style: TextStyle(fontSize: 20, color: ink)),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AvatarView(profile.avatar, size: 52),
                    const SizedBox(width: 12),
                    Text(
                      profile.name,
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: island.color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '"${island.emoji} ${island.title}" দ্বীপের সব ধাপ সফলভাবে শেষ করার জন্য',
                  style: const TextStyle(fontSize: 20, color: ink),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        // Long skill lists shrink to fit rather than spill over.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.topLeft,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'যা শিখেছে:',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: ink,
                                ),
                              ),
                              for (final s in island.skills)
                                Text('✓ $s', style: const TextStyle(fontSize: 18, color: ink)),
                              const SizedBox(height: 6),
                              Text(
                                '⭐ ${bn(stars)} / ${bn(maxStars)} তারা',
                                style: const TextStyle(fontSize: 18, color: ink),
                              ),
                            ],
                          ),
                        ),
                      ),
                      CharacterFigure(trainer, height: 150),
                    ],
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(bnFullDate(date), style: const TextStyle(fontSize: 18, color: ink)),
                          const Text(
                            'তারিখ',
                            style: TextStyle(fontSize: 14, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'ট্রেনার: ${trainer.name}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16, color: ink),
                      ),
                    ),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Divider(color: ink, thickness: 1.5),
                          Text(
                            'শিক্ষক / অভিভাবকের স্বাক্ষর',
                            style: TextStyle(fontSize: 14, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws the certificate off screen and opens the system print sheet, where
/// it can be printed or saved as a PDF. Works offline.
Future<void> printCertificate(BuildContext context, Profile profile, IslandDef island) async {
  final scope = GameScope.of(context);
  final png = await _renderToPng(
    context,
    GameScope(
      content: scope.content,
      store: scope.store,
      cast: scope.cast,
      audio: scope.audio,
      child: MediaQuery(
        data: const MediaQueryData(),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: DefaultTextStyle(
            style: const TextStyle(fontFamily: 'NotoSansBengali', color: Colors.black),
            child: CertificateView(profile: profile, island: island),
          ),
        ),
      ),
    ),
    const Size(840, 594),
  );
  if (png == null) return;
  final doc = pw.Document(title: 'দক্ষতা সনদ - ${profile.name}');
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4.landscape,
      margin: const pw.EdgeInsets.all(18),
      build: (_) => pw.Center(child: pw.Image(pw.MemoryImage(png), fit: pw.BoxFit.contain)),
    ),
  );
  await Printing.layoutPdf(
    name: 'certificate_${island.id}_${profile.name}.pdf',
    onLayout: (_) => doc.save(),
  );
}

/// Lays out [child] at [size] without showing it and returns it as a PNG.
Future<Uint8List?> _renderToPng(BuildContext context, Widget child, Size size) async {
  final view = View.of(context);
  final boundary = RenderRepaintBoundary();
  final renderView = RenderView(
    view: view,
    child: RenderPositionedBox(alignment: Alignment.center, child: boundary),
    configuration: ViewConfiguration(
      logicalConstraints: BoxConstraints.tight(size),
      physicalConstraints: BoxConstraints.tight(size),
      devicePixelRatio: 1,
    ),
  );
  final owner = PipelineOwner()..rootNode = renderView;
  renderView.prepareInitialFrame();
  final buildOwner = BuildOwner(focusManager: FocusManager());
  final root = RenderObjectToWidgetAdapter<RenderBox>(
    container: boundary,
    child: child,
  ).attachToRenderTree(buildOwner);
  // Let the pictures (icon, logo, trainer) load before drawing.
  for (var i = 0; i < 3; i++) {
    buildOwner
      ..buildScope(root)
      ..finalizeTree();
    owner
      ..flushLayout()
      ..flushCompositingBits()
      ..flushPaint();
    await Future<void>.delayed(const Duration(milliseconds: 150));
  }
  final image = await boundary.toImage(pixelRatio: 3);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  return bytes?.buffer.asUint8List();
}
