import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'data.dart';

/// Live camera preview with an info card for the piece the visitor selects.
/// This does not recognise artifacts automatically: the visitor picks the piece.
class CameraPage extends StatefulWidget {
  final String lang;
  const CameraPage({super.key, required this.lang});
  @override
  State<CameraPage> createState() => CameraPageState();
}

class CameraPageState extends State<CameraPage> {
  CameraController? ctrl;
  String? error;
  int selected = 0;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final cams = await availableCameras();
      if (cams.isEmpty) { setState(() => error = 'no-camera'); return; }
      final c = CameraController(cams.first, ResolutionPreset.medium, enableAudio: false);
      await c.initialize();
      if (!mounted) { await c.dispose(); return; }
      setState(() => ctrl = c);
    } catch (e) {
      if (mounted) setState(() => error = 'denied');
    }
  }

  @override
  void dispose() { ctrl?.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final l = widget.lang; final p = pieces[selected];
    final ar = l == 'ar';
    final msgErr = ar ? 'الكاميرا ماتفتحتش. لازم السماح بإذن الكاميرا من إعدادات المتصفح أو الموبايل، وبعدها المحاولة تاني.' : 'Could not open the camera. Allow camera permission in your browser or phone settings and try again.';
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text(ar ? 'الكاميرا' : 'Camera'), backgroundColor: Colors.black, foregroundColor: Colors.white),
      body: Stack(children: [
        Positioned.fill(child: ctrl != null && ctrl!.value.isInitialized
            ? CameraPreview(ctrl!)
            : Center(child: error != null
                ? Padding(padding: const EdgeInsets.all(32), child: Text(msgErr, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white)))
                : const CircularProgressIndicator())),
        Positioned(left: 0, right: 0, bottom: 0, child: Container(
          color: Colors.black.withOpacity(0.8), padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(ar ? 'اختيار القطعة اللي قدامك:' : 'Pick the piece in front of you:', style: const TextStyle(color: Colors.white70, fontSize: 12)),
            const SizedBox(height: 8),
            SizedBox(height: 40, child: ListView(scrollDirection: Axis.horizontal, children: [
              for (var i = 0; i < pieces.length; i++) Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: ChoiceChip(
                label: Text('${pieces[i].number}'), selected: selected == i, onSelected: (_) => setState(() => selected = i))),
            ])),
            const SizedBox(height: 12),
            Text(p.name[l]!, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(p.story[l]!, maxLines: 4, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, height: 1.4)),
          ]),
        )),
      ]),
    );
  }
}
