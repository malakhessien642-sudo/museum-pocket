import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data.dart';
import 'camera_page.dart';
import 'quiz_page.dart';

void main() => runApp(const MuseumApp());

const sand = Color(0xFFF4EFEC);
const gold = Color(0xFFB8860B);
const ink = Color(0xFF251F21);

const ui = <String, Map<String, String>>{
  'title': {'ar': 'المتحف في جيبك', 'en': 'Museum in your pocket'},
  'sub': {'ar': 'دليلك للمتحف المصري الكبير', 'en': 'Your guide to the Grand Egyptian Museum'},
  'intro': {'ar': 'جولة أهم ١٠ قطع بترتيب مقترح، وكل قطعة بحكايتها ومكانها.', 'en': 'A tour of the top 10 pieces in a suggested order, each with its story and where to find it.'},
  'start': {'ar': 'ابدأ الجولة', 'en': 'Start the tour'},
  'seen': {'ar': 'شفتها', 'en': 'Mark as seen'},
  'seenDone': {'ar': 'اتشافت ✓', 'en': 'Seen ✓'},
  'next': {'ar': 'القطعة اللي بعدها', 'en': 'Next piece'},
  'where': {'ar': 'مكانها', 'en': 'Where'},
  'tip': {'ar': 'نصيحة', 'en': 'Tip'},
  'progress': {'ar': 'اللي اتشاف', 'en': 'Seen'},
  'of': {'ar': 'من', 'en': 'of'},
  'note': {'ar': 'الترتيب مقترح للمشي من المدخل لجوا. شوف خريطة المتحف عند الدخول لأن التنظيم الداخلي ممكن يتغير. الأسعار والمواعيد من الموقع الرسمي gem.museum.', 'en': 'The order is a suggestion, from the entrance inward. Check the museum map on arrival, as galleries can change. For prices and hours use the official site gem.museum.'},
  'soon': {'ar': 'جاي قريب: استخدام بدون نت، لغات أكتر، والتعرف التلقائي على القطع بالكاميرا.', 'en': 'Coming: offline use, more languages, automatic piece recognition with the camera.'},
  'foot': {'ar': 'مشروع طلابي، مش تطبيق رسمي للمتحف. الصور من ويكيميديا كومنز.', 'en': 'A student project, not the museum\'s official app. Photos from Wikimedia Commons.'},
};

class MuseumApp extends StatefulWidget {
  const MuseumApp({super.key});
  @override
  State<MuseumApp> createState() => _MuseumAppState();
}

class _MuseumAppState extends State<MuseumApp> {
  String lang = 'ar';
  Set<int> seen = {};
  SharedPreferences? prefs;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) => setState(() {
          prefs = p;
          lang = p.getString('lang') ?? 'ar';
          seen = (p.getStringList('seen') ?? []).map(int.parse).toSet();
        }));
  }

  void setLang(String l) { setState(() => lang = l); prefs?.setString('lang', l); }
  void toggle(int n) {
    setState(() => seen.contains(n) ? seen.remove(n) : seen.add(n));
    prefs?.setStringList('seen', seen.map((e) => '$e').toList());
  }
  String t(String k) => ui[k]![lang]!;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: ui['title']![lang]!,
      locale: Locale(lang),
      builder: (c, child) => Directionality(textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr, child: child!),
      theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: gold, surface: Colors.white), scaffoldBackgroundColor: Colors.white),
      home: HomePage(app: this),
    );
  }
}

class HomePage extends StatelessWidget {
  final _MuseumAppState app;
  const HomePage({super.key, required this.app});
  @override
  Widget build(BuildContext context) {
    final t = app.t;
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(24), children: [
          Align(alignment: AlignmentDirectional.centerEnd, child: SegmentedButton<String>(
            segments: const [ButtonSegment(value: 'ar', label: Text('العربية')), ButtonSegment(value: 'en', label: Text('English'))],
            selected: {app.lang}, onSelectionChanged: (s) => app.setLang(s.first))),
          const SizedBox(height: 24),
          ClipRRect(borderRadius: BorderRadius.circular(24), child: AspectRatio(aspectRatio: 4 / 3, child: Image.asset('assets/mask.jpg', fit: BoxFit.cover, alignment: const Alignment(0, -0.5)))),
          const SizedBox(height: 24),
          Text(t('title'), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: ink)),
          const SizedBox(height: 4),
          Text(t('sub'), style: const TextStyle(fontSize: 16, color: gold, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Text(t('intro'), style: const TextStyle(fontSize: 16, height: 1.5)),
          const SizedBox(height: 24),
          Text('${t('progress')}: ${app.seen.length} ${t('of')} ${pieces.length}', style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: app.seen.length / pieces.length, minHeight: 8, borderRadius: BorderRadius.circular(8), color: gold),
          const SizedBox(height: 24),
          FilledButton(style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52), backgroundColor: gold),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TourPage(app: app))), child: Text(t('start'))),
          const SizedBox(height: 10),
          OutlinedButton.icon(style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)), icon: const Icon(Icons.photo_camera_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CameraPage(lang: app.lang))), label: Text(app.lang == 'ar' ? 'الكاميرا' : 'Camera')),
          const SizedBox(height: 10),
          OutlinedButton.icon(style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)), icon: const Icon(Icons.quiz_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuizPage(lang: app.lang))), label: Text(app.lang == 'ar' ? 'لعبة: اختبار الفراعنة' : 'Game: Pharaoh quiz')),
          const SizedBox(height: 24),
          Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: sand, borderRadius: BorderRadius.circular(12)), child: Text(t('soon'))),
          const SizedBox(height: 16),
          Text(t('foot'), style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ]),
      ),
    );
  }
}

class TourPage extends StatefulWidget {
  final _MuseumAppState app;
  const TourPage({super.key, required this.app});
  @override
  State<TourPage> createState() => _TourPageState();
}

class _TourPageState extends State<TourPage> {
  @override
  Widget build(BuildContext context) {
    final app = widget.app; final l = app.lang;
    return Scaffold(
      appBar: AppBar(title: Text(app.t('title'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Padding(padding: const EdgeInsets.fromLTRB(8, 0, 8, 12), child: Text('${app.t('progress')}: ${app.seen.length} ${app.t('of')} ${pieces.length}', style: const TextStyle(color: Colors.black54))),
        for (final p in pieces)
          Card(elevation: 0, color: sand, margin: const EdgeInsets.only(bottom: 10), child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: p.photo != null
                ? ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.asset(p.photo!, width: 56, height: 56, fit: BoxFit.cover))
                : CircleAvatar(radius: 28, backgroundColor: Colors.white, child: Text('${p.number}')),
            title: Text('${p.number}. ${p.name[l]}', style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(p.where[l]!),
            trailing: app.seen.contains(p.number) ? const Icon(Icons.check_circle, color: gold) : null,
            onTap: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => PiecePage(app: app, index: p.number - 1))); setState(() {}); },
          )),
        Padding(padding: const EdgeInsets.all(8), child: Text(app.t('note'), style: const TextStyle(fontSize: 12, color: Colors.black54))),
      ]),
    );
  }
}

class PiecePage extends StatefulWidget {
  final _MuseumAppState app; final int index;
  const PiecePage({super.key, required this.app, required this.index});
  @override
  State<PiecePage> createState() => _PiecePageState();
}

class _PiecePageState extends State<PiecePage> {
  @override
  Widget build(BuildContext context) {
    final app = widget.app; final l = app.lang; final p = pieces[widget.index];
    final isSeen = app.seen.contains(p.number);
    final hasNext = widget.index + 1 < pieces.length;
    return Scaffold(
      appBar: AppBar(title: Text('${p.number} / ${pieces.length}')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        if (p.photo != null) ...[
          ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset(p.photo!, fit: BoxFit.cover, height: 300, width: double.infinity, alignment: const Alignment(0, -0.6), semanticLabel: p.alt![l])),
          const SizedBox(height: 6),
          Text(p.credit!, style: const TextStyle(fontSize: 11, color: Colors.black54)),
        ],
        const SizedBox(height: 16),
        Text(p.name[l]!, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: ink)),
        const SizedBox(height: 12),
        Text(p.story[l]!, style: const TextStyle(fontSize: 16, height: 1.6)),
        const SizedBox(height: 12),
        Text.rich(TextSpan(children: [TextSpan(text: '${app.t('where')}: ', style: const TextStyle(fontWeight: FontWeight.w700)), TextSpan(text: p.where[l])])),
        const SizedBox(height: 16),
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: sand, borderRadius: BorderRadius.circular(12)),
          child: Text.rich(TextSpan(children: [TextSpan(text: '${app.t('tip')}: ', style: const TextStyle(fontWeight: FontWeight.w700)), TextSpan(text: p.tip[l])]))),
        const SizedBox(height: 24),
        FilledButton(style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52), backgroundColor: isSeen ? Colors.black54 : gold),
          onPressed: () { app.toggle(p.number); setState(() {}); }, child: Text(isSeen ? app.t('seenDone') : app.t('seen'))),
        if (hasNext) ...[
          const SizedBox(height: 10),
          OutlinedButton(style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => PiecePage(app: app, index: widget.index + 1))),
            child: Text('${app.t('next')}: ${pieces[widget.index + 1].name[l]}')),
        ],
      ]),
    );
  }
}
