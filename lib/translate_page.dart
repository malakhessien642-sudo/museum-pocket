import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_mlkit_language_id/google_mlkit_language_id.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

const _gold = Color(0xFFD8B25A);
const _surface = Color(0xFF15151F);

/// Reads printed text from the camera (Latin script only) or typed text,
/// detects its language and translates it on the device (Android only).
/// It does NOT read hieroglyphs or handwriting.
class TranslatePage extends StatefulWidget {
  final String lang;
  const TranslatePage({super.key, required this.lang});
  @override
  State<TranslatePage> createState() => TranslatePageState();
}

class TranslatePageState extends State<TranslatePage> {
  static const targets = <String, String>{
    'ar': 'العربية', 'en': 'English', 'fr': 'Français', 'de': 'Deutsch', 'es': 'Español', 'it': 'Italiano',
    'ru': 'Русский', 'zh': '中文', 'ja': '日本語', 'ko': '한국어', 'tr': 'Türkçe', 'pt': 'Português', 'nl': 'Nederlands',
  };
  late String target = widget.lang;
  final input = TextEditingController();
  CameraController? cam;
  String status = '';
  String result = '';
  bool busy = false;

  bool get ar => widget.lang == 'ar';

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) _initCam();
  }

  Future<void> _initCam() async {
    try {
      final cams = await availableCameras();
      if (cams.isEmpty) return;
      final c = CameraController(cams.first, ResolutionPreset.high, enableAudio: false);
      await c.initialize();
      if (!mounted) { await c.dispose(); return; }
      setState(() => cam = c);
    } catch (_) {
      if (mounted) setState(() => status = ar ? 'الكاميرا ماتفتحتش. لازم السماح بإذن الكاميرا.' : 'Could not open the camera. Camera permission is needed.');
    }
  }

  @override
  void dispose() { cam?.dispose(); input.dispose(); super.dispose(); }

  Future<void> _scan() async {
    if (cam == null || busy) return;
    setState(() { busy = true; result = ''; status = ar ? 'قراءة النص...' : 'Reading text...'; });
    try {
      final file = await cam!.takePicture();
      final rec = TextRecognizer(script: TextRecognitionScript.latin);
      final text = (await rec.processImage(InputImage.fromFilePath(file.path))).text.trim();
      await rec.close();
      if (text.isEmpty) {
        setState(() { busy = false; status = ar ? 'مفيش نص مقروء. الكاميرا بتقرا الحروف اللاتينية المطبوعة بس، مش الهيروغليفي ولا الخط اليدوي.' : 'No readable text found. The camera only reads printed Latin letters, not hieroglyphs or handwriting.'; });
        return;
      }
      input.text = text;
      await _translate();
    } catch (e) {
      setState(() { busy = false; status = (ar ? 'حصل خطأ: ' : 'Error: ') + e.toString(); });
    }
  }

  Future<void> _translate() async {
    final text = input.text.trim();
    if (text.isEmpty) return;
    if (kIsWeb) { setState(() => status = ar ? 'الترجمة شغالة في تطبيق الأندرويد بس.' : 'Translation works in the Android app only.'); return; }
    setState(() { busy = true; result = ''; status = ar ? 'تحديد اللغة...' : 'Detecting language...'; });
    try {
      final id = LanguageIdentifier(confidenceThreshold: 0.4);
      final code = await id.identifyLanguage(text);
      await id.close();
      final src = BCP47Code.fromRawValue(code);
      final tgt = BCP47Code.fromRawValue(target);
      if (src == null || tgt == null) {
        setState(() { busy = false; status = ar ? 'مقدرتش أحدد لغة النص.' : 'Could not detect the text language.'; });
        return;
      }
      if (src == tgt) { setState(() { busy = false; result = text; status = ar ? 'النص أصلا بنفس اللغة.' : 'The text is already in that language.'; }); return; }
      setState(() => status = ar ? 'تحميل نموذج الترجمة (أول مرة بس، محتاج نت)...' : 'Downloading translation model (first time only, needs internet)...');
      final mm = OnDeviceTranslatorModelManager();
      for (final l in [src, tgt]) {
        if (!await mm.isModelDownloaded(l.bcpCode)) await mm.downloadModel(l.bcpCode, isWifiRequired: false);
      }
      final tr = OnDeviceTranslator(sourceLanguage: src, targetLanguage: tgt);
      final out = await tr.translateText(text);
      await tr.close();
      setState(() { busy = false; result = out; status = '${ar ? 'اللغة المكتشفة' : 'Detected'}: ${src.bcpCode}'; });
    } catch (e) {
      setState(() { busy = false; status = (ar ? 'فشلت الترجمة: ' : 'Translation failed: ') + e.toString(); });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(ar ? 'ترجمة للسائح' : 'Translate for tourists')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (!kIsWeb) ...[
          ClipRRect(borderRadius: BorderRadius.circular(20), child: AspectRatio(aspectRatio: 4 / 3, child: cam != null && cam!.value.isInitialized
              ? FittedBox(fit: BoxFit.cover, child: SizedBox(width: cam!.value.previewSize?.height ?? 300, height: cam!.value.previewSize?.width ?? 400, child: CameraPreview(cam!)))
              : Container(color: _surface, child: const Center(child: CircularProgressIndicator())))),
          const SizedBox(height: 12),
          SizedBox(height: 52, child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black),
            onPressed: busy ? null : _scan, icon: const Icon(Icons.document_scanner_outlined), label: Text(ar ? 'اقرا النص من الكاميرا وترجمه' : 'Read text from camera and translate'))),
          const SizedBox(height: 8),
          Text(ar ? 'بتقرا الحروف اللاتينية المطبوعة (زي لوحات الشرح). مش بتقرا الهيروغليفي ولا الخط اليدوي ولا العربي المطبوع.' : 'Reads printed Latin letters (like info panels). It does not read hieroglyphs, handwriting or printed Arabic.', style: const TextStyle(color: Colors.white60, fontSize: 12)),
          const SizedBox(height: 16),
        ] else
          Container(padding: const EdgeInsets.all(14), margin: const EdgeInsets.only(bottom: 16), decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(14)),
            child: Text(ar ? 'قراءة الكاميرا والترجمة شغالين في تطبيق الأندرويد بس، مش في الموقع.' : 'Camera reading and translation work in the Android app only, not on the website.')),
        Text(ar ? 'ترجمة للغة:' : 'Translate into:', style: const TextStyle(color: _gold, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [for (final e in targets.entries) ChoiceChip(label: Text(e.value), selected: target == e.key, onSelected: (_) => setState(() => target = e.key))]),
        const SizedBox(height: 16),
        TextField(controller: input, minLines: 3, maxLines: 8, decoration: InputDecoration(border: const OutlineInputBorder(), labelText: ar ? 'النص (اكتبه أو هيتملي من الكاميرا)' : 'Text (type it or it fills from the camera)')),
        const SizedBox(height: 12),
        SizedBox(height: 48, child: OutlinedButton(style: OutlinedButton.styleFrom(foregroundColor: _gold, side: const BorderSide(color: _gold)), onPressed: busy ? null : _translate, child: Text(ar ? 'ترجم' : 'Translate'))),
        if (busy) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator(color: _gold)),
        if (status.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12), child: Text(status, style: const TextStyle(color: Colors.white70))),
        if (result.isNotEmpty) Container(margin: const EdgeInsets.only(top: 12), padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: _gold.withOpacity(0.5))),
          child: SelectableText(result, style: const TextStyle(fontSize: 18, height: 1.6))),
      ]),
    );
  }
}
