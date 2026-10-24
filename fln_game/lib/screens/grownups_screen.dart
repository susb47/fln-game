import 'package:flutter/material.dart';

import '../brand.dart';
import '../dashboards/teacher_dashboard.dart';
import '../game_scope.dart';

/// For parents and teachers, behind the grown-up check: what the app is,
/// what it stores, how to delete it, who to contact, and the licences.
class GrownupsScreen extends StatelessWidget {
  const GrownupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = GameScope.of(context).store;
    return Scaffold(
      backgroundColor: const Color(0xFFF1F4F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF1F4F8),
        title: const Text('শিক্ষক ও অভিভাবকদের জন্য'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Image.asset(Brand.appIcon, height: 56),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Brand.appName,
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      Text(Brand.tagline),
                      Text(
                        'সংস্করণ ${Brand.version}',
                        style: TextStyle(color: Colors.black54, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const _Section(
              title: 'অ্যাপটি কী',
              body:
                  'প্রথম থেকে তৃতীয় শ্রেণির শিশুদের জন্য গণিতের খেলা, জাতীয় শিক্ষাক্রম ২০২১ অনুযায়ী: '
                  'গণনা, বেশি-কম, যোগ-বিয়োগ আর নকশা। শিশু নিজের ট্রেনারের সঙ্গে দ্বীপে দ্বীপে ঘুরে ধাঁধা '
                  'সমাধান করে। পড়তে না পারলেও খেলা যায়: প্রশ্ন শুনে বলা হয়।\n\n'
                  'দিনে ১০ থেকে ১৫ মিনিট খেলাই যথেষ্ট। পাশে বসে শিশুর সঙ্গে কথা বললে সে আরও ভালো শেখে।',
            ),
            const _Section(
              title: 'পুরস্কার',
              body:
                  'ঠিক উত্তরে ঝিনুক, প্রতিটি নতুন ধাপে একটি স্টিকার, আর পুরো দ্বীপ শেষ হলে একটি দক্ষতা সনদ। '
                  'সনদ "আমার সনদ" থেকে প্রিন্ট বা PDF করা যায়। অ্যাপে কোনো কেনাকাটা নেই, কোনো বিজ্ঞাপন নেই।',
            ),
            const _Section(
              title: 'গোপনীয়তা',
              body:
                  'অ্যাপটি ইন্টারনেট ছাড়াই চলে। শিশুর নাম, বেছে নেওয়া ছবি আর খেলার অগ্রগতি শুধু এই ফোনেই '
                  'থাকে। কোনো তথ্য কোথাও পাঠানো হয় না, কারও সঙ্গে ভাগ করা হয় না। কোনো বিজ্ঞাপন বা ট্র্যাকিং নেই।\n\n'
                  'পুরো গোপনীয়তা নীতি: ${Brand.privacyUrl}',
            ),
            const _Section(
              title: 'যোগাযোগ',
              body: '${Brand.companyBn}\n${Brand.companyEn}\nইমেইল: ${Brand.contactEmail}',
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const TeacherDashboard())),
              icon: const Icon(Icons.insights),
              label: const Text('শিক্ষক / অভিভাবক ড্যাশবোর্ড'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => showLicensePage(
                context: context,
                applicationName: Brand.appName,
                applicationVersion: Brand.version,
                applicationLegalese: '© ${Brand.companyEn}',
              ),
              icon: const Icon(Icons.description_outlined),
              label: const Text('ওপেন-সোর্স লাইসেন্স'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const ValueKey('delete_all'),
              style: OutlinedButton.styleFrom(foregroundColor: Colors.red.shade700),
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (d) => AlertDialog(
                    title: const Text('সব তথ্য মুছে ফেলবেন?'),
                    content: const Text(
                      'এই ফোনের সব খেলোয়াড় আর তাদের সব অগ্রগতি, স্টিকার ও সনদ মুছে যাবে। '
                      'এটি ফেরানো যাবে না।',
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('না')),
                      FilledButton(
                        key: const ValueKey('confirm_delete_all'),
                        style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
                        onPressed: () => Navigator.pop(d, true),
                        child: const Text('হ্যাঁ, সব মুছুন'),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
                  store.deleteAll();
                  if (context.mounted) Navigator.of(context).pop();
                }
              },
              icon: const Icon(Icons.delete_forever_outlined),
              label: const Text('এই ফোনের সব তথ্য মুছে ফেলুন'),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'একজন খেলোয়াড়কে মুছতে: ড্যাশবোর্ডে তার নাম ছুঁয়ে "মুছে ফেলুন"।',
                style: TextStyle(color: Colors.black54, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String body;
  const _Section({required this.title, required this.body});

  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    margin: const EdgeInsets.only(top: 12),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          SelectableText(body, style: const TextStyle(fontSize: 15, height: 1.5)),
        ],
      ),
    ),
  );
}
