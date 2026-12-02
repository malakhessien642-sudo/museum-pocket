import 'package:flutter/material.dart';

class Q {
  final Map<String, String> q;
  final Map<String, List<String>> options;
  final int answer; // index, same in both languages
  const Q(this.q, this.options, this.answer);
}

// Every answer comes from the facts shown on the piece screens (gem.museum, National Geographic 2026).
const questions = <Q>[
  Q({'ar': 'أول قطعة بتقابلك قبل ما تدخل المتحف، معلقة فوق الساحة. إيه هي؟', 'en': 'What hangs above the plaza and greets you before you enter?'},
    {'ar': ['تمثال رمسيس الثاني', 'المسلة المعلقة', 'مركب خوفو'], 'en': ['Statue of Ramses II', 'The Hanging Obelisk', 'Khufu\'s boat']}, 1),
  Q({'ar': 'تمثال رمسيس الثاني في القاعة الكبرى طوله حوالي كام متر؟', 'en': 'About how tall is the Ramses II statue in the Grand Hall?'},
    {'ar': ['٣ متر', '١١ متر', '٣٠ متر'], 'en': ['3 m', '11 m', '30 m']}, 1),
  Q({'ar': 'تمثال رمسيس الثاني اتلاقى سنة ١٨٢٠ وهو...', 'en': 'The Ramses II statue was found in 1820...'},
    {'ar': ['مكسور ست حتت', 'سليم تماما', 'غرقان في النيل'], 'en': ['broken into six pieces', 'perfectly intact', 'under the Nile']}, 0),
  Q({'ar': 'قناع توت عنخ آمون مصنوع من إيه؟', 'en': 'What is Tutankhamun\'s mask made of?'},
    {'ar': ['فضة', 'دهب خالص', 'نحاس'], 'en': ['Silver', 'Solid gold', 'Copper']}, 1),
  Q({'ar': 'وزن قناع توت عنخ آمون حوالي...', 'en': 'The mask weighs about...'},
    {'ar': ['١ كيلو', '١١ كيلو', '٥٠ كيلو'], 'en': ['1 kg', '11 kg', '50 kg']}, 1),
  Q({'ar': 'اتلاقت مقبرة توت عنخ آمون سنة...', 'en': 'Tutankhamun\'s tomb was discovered in...'},
    {'ar': ['١٩٢٢', '١٨٢٢', '١٩٥٢'], 'en': ['1922', '1822', '1952']}, 0),
  Q({'ar': 'مركب خوفو مصنوعة من خشب...', 'en': 'Khufu\'s boat is made of...'},
    {'ar': ['الأرز', 'الزيتون', 'الصنوبر'], 'en': ['cedar', 'olive', 'pine']}, 0),
  Q({'ar': 'مركب خوفو اتلاقت سنة ١٩٥٤ في حوالي كام قطعة؟', 'en': 'Khufu\'s boat was found in 1954 in about how many pieces?'},
    {'ar': ['١٢٠', '١٢٠٠', '١٢٠٠٠'], 'en': ['120', '1,200', '12,000']}, 1),
  Q({'ar': 'حتشبسوت ظهرت في التماثيل بـ...', 'en': 'Hatshepsut is shown in statues with...'},
    {'ar': ['لحية مستعارة', 'جناحين', 'قرون'], 'en': ['a false beard', 'wings', 'horns']}, 0),
  Q({'ar': 'الأوستراكا هي...', 'en': 'Ostraca are...'},
    {'ar': ['شظايا فخار مكتوب عليها', 'مجوهرات', 'سيوف'], 'en': ['written pottery flakes', 'jewellery', 'swords']}, 0),
  Q({'ar': 'كام قطعة مسجلة من مقبرة توت عنخ آمون معروضة في المتحف؟', 'en': 'How many catalogued objects from Tutankhamun\'s tomb are displayed?'},
    {'ar': ['٥٣٩٨', '٥٠', '٥٠٠'], 'en': ['5,398', '50', '500']}, 0),
];

class QuizPage extends StatefulWidget {
  final String lang;
  const QuizPage({super.key, required this.lang});
  @override
  State<QuizPage> createState() => QuizPageState();
}

class QuizPageState extends State<QuizPage> {
  int i = 0, score = 0;
  int? picked;
  static const gold = Color(0xFFB8860B);

  @override
  Widget build(BuildContext context) {
    final l = widget.lang, ar = l == 'ar';
    if (i >= questions.length) {
      final good = score >= questions.length * 0.8;
      return Scaffold(
        appBar: AppBar(title: Text(ar ? 'اختبار الفراعنة' : 'Pharaoh quiz')),
        body: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('$score / ${questions.length}', textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 56, fontWeight: FontWeight.w700, color: gold)),
          const SizedBox(height: 12),
          Text(good ? (ar ? 'مبروك! نتيجة ممتازة 👑' : 'Well done! A true explorer 👑') : (ar ? 'حلو! المحاولة تاني بعد الجولة تفرق' : 'Nice! Try again after the tour'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 24),
          FilledButton(style: FilledButton.styleFrom(foregroundColor: Colors.black, backgroundColor: gold, minimumSize: const Size.fromHeight(52)), onPressed: () => setState(() { i = 0; score = 0; picked = null; }), child: Text(ar ? 'العب تاني' : 'Play again')),
        ])),
      );
    }
    final q = questions[i];
    final opts = q.options[l]!;
    return Scaffold(
      appBar: AppBar(title: Text(ar ? 'اختبار الفراعنة' : 'Pharaoh quiz')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text('\u2066${i + 1} / ${questions.length}\u2069   ·   ${ar ? 'النقاط' : 'Score'}: $score', textDirection: ar ? TextDirection.rtl : TextDirection.ltr, style: const TextStyle(color: Colors.white60)),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: (i + 1) / questions.length, minHeight: 6, color: gold, borderRadius: BorderRadius.circular(6)),
        const SizedBox(height: 24),
        Text(q.q[l]!, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.4)),
        const SizedBox(height: 20),
        for (var k = 0; k < opts.length; k++)
          Padding(padding: const EdgeInsets.only(bottom: 10), child: OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56), alignment: AlignmentDirectional.centerStart,
              backgroundColor: picked == null ? null : (k == q.answer ? const Color(0x3322AA66) : (k == picked ? const Color(0x33DD3344) : null))),
            onPressed: picked != null ? null : () => setState(() { picked = k; if (k == q.answer) score++; }),
            child: Text(opts[k], style: const TextStyle(fontSize: 17, color: Colors.white)))),
        if (picked != null) ...[
          const SizedBox(height: 8),
          Text(picked == q.answer ? (ar ? 'صح! ✓' : 'Correct! ✓') : (ar ? 'غلط. الإجابة: ${opts[q.answer]}' : 'Wrong. Answer: ${opts[q.answer]}'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          FilledButton(style: FilledButton.styleFrom(foregroundColor: Colors.black, backgroundColor: gold, minimumSize: const Size.fromHeight(52)), onPressed: () => setState(() { i++; picked = null; }), child: Text(i + 1 == questions.length ? (ar ? 'النتيجة' : 'Result') : (ar ? 'السؤال اللي بعده' : 'Next'))),
        ],
      ]),
    );
  }
}
