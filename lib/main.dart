import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data.dart';
import 'camera_page.dart';
import 'quiz_page.dart';
import 'translate_page.dart';

void main() => runApp(const MuseumApp());

const black = Color(0xFF0A0A10);
const surface = Color(0xFF15151F);
const gold = Color(0xFFD8B25A);
const lapis = Color(0xFF26509E);
const lapisDeep = Color(0xFF10234F);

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
  'note': {'ar': 'الترتيب مقترح للمشي من المدخل لجوا. الأفضل مراجعة خريطة المتحف عند الدخول لأن التنظيم الداخلي ممكن يتغير. الأسعار والمواعيد من الموقع الرسمي gem.museum.', 'en': 'The order is a suggestion, from the entrance inward. Check the museum map on arrival, as galleries can change. For prices and hours use the official site gem.museum.'},
  'soon': {'ar': 'جاي قريب: استخدام بدون نت، ترجمة للسائح، والتعرف التلقائي على القطع بالكاميرا.', 'en': 'Coming: offline use, tourist translation, automatic piece recognition with the camera.'},
  'foot': {'ar': 'مشروع طلابي، مش تطبيق رسمي للمتحف. الصور من ويكيميديا كومنز.', 'en': 'A student project, not the museum\'s official app. Photos from Wikimedia Commons.'},
  'camera': {'ar': 'الكاميرا', 'en': 'Camera'},
  'game': {'ar': 'لعبة: اختبار الفراعنة', 'en': 'Game: Pharaoh quiz'},
};

class MuseumApp extends StatefulWidget {
  const MuseumApp({super.key});
  @override
  State<MuseumApp> createState() => MuseumAppState();
}

class MuseumAppState extends State<MuseumApp> {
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
    final scheme = ColorScheme.fromSeed(seedColor: lapis, brightness: Brightness.dark, surface: black).copyWith(primary: gold, onPrimary: Colors.black, secondary: lapis);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: ui['title']![lang]!,
      locale: Locale(lang),
      builder: (c, child) => Directionality(textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr, child: child!),
      theme: ThemeData(useMaterial3: true, brightness: Brightness.dark, colorScheme: scheme, fontFamily: 'Cairo', scaffoldBackgroundColor: black,
        appBarTheme: const AppBarTheme(backgroundColor: black, foregroundColor: Colors.white, elevation: 0, scrolledUnderElevation: 0)),
      home: HomePage(app: this),
    );
  }
}

Route<T> fadeRoute<T>(Widget page) => PageRouteBuilder<T>(
  pageBuilder: (_, a, __) => page,
  transitionDuration: const Duration(milliseconds: 380),
  transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
      child: SlideTransition(position: Tween(begin: const Offset(0, 0.03), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOut)), child: child)),
);

/// Fades and lifts its child in, staggered by [index].
class Reveal extends StatelessWidget {
  final int index; final Widget child;
  const Reveal({super.key, required this.index, required this.child});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1), duration: Duration(milliseconds: 450 + index * 70), curve: Curves.easeOutCubic,
    builder: (_, v, c) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, (1 - v) * 18), child: c)), child: child);
}

const photoAlign = <int, Alignment>{6: Alignment(0, 0.75), 10: Alignment.center};
Alignment alignFor(int n) => photoAlign[n] ?? const Alignment(0, -0.5);

/// Original themed tile for pieces without a photo: lapis gradient, gold zigzag water bands and a cartouche.
class PatternTile extends StatelessWidget {
  final int number; final double size;
  const PatternTile({super.key, required this.number, this.size = 104});
  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(gradient: LinearGradient(colors: [lapisDeep, lapis], begin: Alignment.topLeft, end: Alignment.bottomRight)),
    child: CustomPaint(painter: _TilePainter(), child: Center(child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(color: black.withOpacity(0.55), borderRadius: BorderRadius.circular(30), border: Border.all(color: gold, width: 1.5)),
      child: Text('$number', textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: gold))))));
}

class _TilePainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..color = gold.withOpacity(0.75)..style = PaintingStyle.stroke..strokeWidth = 1.6..strokeJoin = StrokeJoin.miter;
    for (final y in [s.height * 0.14, s.height * 0.86]) {
      final path = Path()..moveTo(0, y);
      final step = s.width / 10;
      for (var i = 0; i < 10; i++) { path.lineTo(step * i + step / 2, y + (i.isEven ? -6 : 6)); }
      path.lineTo(s.width, y);
      c.drawPath(path, p);
      c.drawPath(path.shift(const Offset(0, 8)), p..color = gold.withOpacity(0.4));
      p.color = gold.withOpacity(0.75);
    }
  }
  @override
  bool shouldRepaint(_) => false;
}

class GoldButton extends StatelessWidget {
  final String label; final VoidCallback onPressed; final IconData? icon; final bool outlined;
  const GoldButton(this.label, this.onPressed, {super.key, this.icon, this.outlined = false});
  @override
  Widget build(BuildContext context) {
    final child = Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
      Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
    ]);
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
    return SizedBox(height: 54, width: double.infinity, child: outlined
        ? OutlinedButton(style: OutlinedButton.styleFrom(shape: shape, foregroundColor: gold, side: const BorderSide(color: gold, width: 1)), onPressed: onPressed, child: child)
        : FilledButton(style: FilledButton.styleFrom(shape: shape, backgroundColor: gold, foregroundColor: Colors.black), onPressed: onPressed, child: child));
  }
}

class HomePage extends StatelessWidget {
  final MuseumAppState app;
  const HomePage({super.key, required this.app});
  @override
  Widget build(BuildContext context) {
    final t = app.t;
    return Scaffold(
      body: ListView(padding: EdgeInsets.zero, children: [
        Stack(children: [
          SizedBox(height: 460, width: double.infinity, child: Image.asset('assets/mask.jpg', fit: BoxFit.cover, alignment: const Alignment(0, -0.55))),
          Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [black.withOpacity(0.35), Colors.transparent, black.withOpacity(0.85), black], stops: const [0, 0.35, 0.82, 1])))),
          SafeArea(child: Padding(padding: const EdgeInsets.all(16), child: Align(alignment: AlignmentDirectional.topEnd, child: Container(
            decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(24), border: Border.all(color: gold.withOpacity(0.5))),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              for (final l in ['ar', 'en']) GestureDetector(onTap: () => app.setLang(l), child: AnimatedContainer(duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), decoration: BoxDecoration(color: app.lang == l ? gold : Colors.transparent, borderRadius: BorderRadius.circular(24)),
                child: Text(l == 'ar' ? 'العربية' : 'English', style: TextStyle(fontWeight: FontWeight.w700, color: app.lang == l ? Colors.black : Colors.white)))),
            ]))))),
          Positioned(left: 24, right: 24, bottom: 8, child: Reveal(index: 0, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t('title'), style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800, height: 1.15, color: Colors.white)),
            const SizedBox(height: 4),
            Text(t('sub'), style: const TextStyle(fontSize: 16, color: gold, fontWeight: FontWeight.w600)),
          ]))),
        ]),
        Padding(padding: const EdgeInsets.fromLTRB(24, 12, 24, 32), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Reveal(index: 1, child: Text(t('intro'), style: const TextStyle(fontSize: 16, height: 1.6, color: Colors.white70))),
          const SizedBox(height: 20),
          Reveal(index: 2, child: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(colors: [lapisDeep, surface]), border: Border.all(color: lapis.withOpacity(0.6))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${t('progress')}: ${app.seen.length} ${t('of')} ${pieces.length}', style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 10),
              TweenAnimationBuilder<double>(tween: Tween(begin: 0, end: app.seen.length / pieces.length), duration: const Duration(milliseconds: 600), curve: Curves.easeOut,
                builder: (_, v, __) => LinearProgressIndicator(value: v, minHeight: 8, color: gold, backgroundColor: Colors.white12, borderRadius: BorderRadius.circular(8))),
            ]))),
          const SizedBox(height: 20),
          Reveal(index: 3, child: GoldButton(t('start'), () => Navigator.push(context, fadeRoute(TourPage(app: app))), icon: Icons.explore_outlined)),
          const SizedBox(height: 12),
          Reveal(index: 4, child: GoldButton(t('camera'), () => Navigator.push(context, fadeRoute(CameraPage(lang: app.lang))), icon: Icons.photo_camera_outlined, outlined: true)),
          const SizedBox(height: 12),
          Reveal(index: 5, child: GoldButton(app.lang == 'ar' ? 'ترجمة للسائح' : 'Translate for tourists', () => Navigator.push(context, fadeRoute(TranslatePage(lang: app.lang))), icon: Icons.translate, outlined: true)),
          const SizedBox(height: 12),
          Reveal(index: 5, child: GoldButton(t('game'), () => Navigator.push(context, fadeRoute(QuizPage(lang: app.lang))), icon: Icons.extension_outlined, outlined: true)),
          const SizedBox(height: 24),
          Reveal(index: 6, child: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(14)), child: Text(t('soon'), style: const TextStyle(color: Colors.white70)))),
          const SizedBox(height: 16),
          Text(t('foot'), style: const TextStyle(fontSize: 12, color: Colors.white38)),
        ])),
      ]),
    );
  }
}

class TourPage extends StatefulWidget {
  final MuseumAppState app;
  const TourPage({super.key, required this.app});
  @override
  State<TourPage> createState() => _TourPageState();
}

class _TourPageState extends State<TourPage> {
  @override
  Widget build(BuildContext context) {
    final app = widget.app; final l = app.lang;
    return Scaffold(
      appBar: AppBar(title: Text(app.t('title'), style: const TextStyle(fontWeight: FontWeight.w700))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Padding(padding: const EdgeInsets.fromLTRB(8, 0, 8, 12), child: Text('${app.t('progress')}: ${app.seen.length} ${app.t('of')} ${pieces.length}', style: const TextStyle(color: gold, fontWeight: FontWeight.w600))),
        for (final p in pieces)
          Reveal(index: p.number - 1, child: Padding(padding: const EdgeInsets.only(bottom: 12), child: Material(color: surface, borderRadius: BorderRadius.circular(20), clipBehavior: Clip.antiAlias, child: InkWell(
            onTap: () async { await Navigator.push(context, fadeRoute(PiecePage(app: app, index: p.number - 1))); setState(() {}); },
            child: Row(children: [
              SizedBox(width: 104, height: 104, child: p.photo != null
                  ? Hero(tag: 'photo${p.number}', child: Image.asset(p.photo!, fit: BoxFit.cover, alignment: alignFor(p.number)))
                  : PatternTile(number: p.number)),
              Expanded(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text.rich(TextSpan(children: [TextSpan(text: '${p.number}  ', style: const TextStyle(color: gold, fontWeight: FontWeight.w800)), TextSpan(text: p.name[l]!)]),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, height: 1.35, color: Colors.white)),
                const SizedBox(height: 2),
                Text(p.where[l]!, style: const TextStyle(color: Colors.white60, fontSize: 13)),
              ]))),
              if (app.seen.contains(p.number)) const Padding(padding: EdgeInsets.all(14), child: Icon(Icons.check_circle, color: gold)),
            ]),
          )))),
        Padding(padding: const EdgeInsets.all(8), child: Text(app.t('note'), style: const TextStyle(fontSize: 12, color: Colors.white38))),
      ]),
    );
  }
}

class PiecePage extends StatefulWidget {
  final MuseumAppState app; final int index;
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
      body: CustomScrollView(slivers: [
        SliverAppBar(pinned: true, expandedHeight: p.photo != null ? 340 : 160, backgroundColor: black,
          flexibleSpace: FlexibleSpaceBar(background: Stack(fit: StackFit.expand, children: [
            if (p.photo != null) Hero(tag: 'photo${p.number}', child: Image.asset(p.photo!, fit: BoxFit.cover, alignment: alignFor(p.number)))
            else PatternTile(number: p.number),
            DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black38, Colors.transparent, black], stops: const [0, 0.5, 1]))),
          ]))),
        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(24, 8, 24, 32), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Reveal(index: 0, child: Text('${p.number} / ${pieces.length}', textDirection: TextDirection.ltr, style: const TextStyle(color: gold, fontWeight: FontWeight.w800))),
          Reveal(index: 1, child: Text(p.name[l]!, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, height: 1.2, color: Colors.white))),
          if (p.credit != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(p.credit!, style: const TextStyle(fontSize: 11, color: Colors.white38))),
          const SizedBox(height: 16),
          Reveal(index: 2, child: Text(p.story[l]!, style: const TextStyle(fontSize: 17, height: 1.8, color: Colors.white70))),
          const SizedBox(height: 16),
          Reveal(index: 3, child: Row(children: [const Icon(Icons.place_outlined, color: gold, size: 20), const SizedBox(width: 8), Expanded(child: Text('${app.t('where')}: ${p.where[l]}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)))])),
          const SizedBox(height: 16),
          Reveal(index: 4, child: Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: BoxDecoration(borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(colors: [lapisDeep, surface]), border: Border.all(color: lapis.withOpacity(0.6))),
            child: Text.rich(TextSpan(children: [TextSpan(text: '${app.t('tip')}: ', style: const TextStyle(fontWeight: FontWeight.w800, color: gold)), TextSpan(text: p.tip[l], style: const TextStyle(color: Colors.white))])))),
          const SizedBox(height: 24),
          GoldButton(isSeen ? app.t('seenDone') : app.t('seen'), () { app.toggle(p.number); setState(() {}); }, outlined: isSeen),
          if (hasNext) ...[
            const SizedBox(height: 10),
            GoldButton('${app.t('next')}: ${pieces[widget.index + 1].name[l]}', () => Navigator.pushReplacement(context, fadeRoute(PiecePage(app: app, index: widget.index + 1))), outlined: true),
          ],
        ]))),
      ]),
    );
  }
}
