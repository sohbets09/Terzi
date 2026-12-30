import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

/// Fotoğraf yerleştirme ekranı: çerçevenin içinde fotoğrafı sürükleyip yakınlaştırırsın,
/// görünen kısım kesilip kaydedilir. Böylece kartta/profilde asıl görünmesi gereken yer kaybolmaz.
/// Döndürdüğü değer: kesilmiş fotoğraf baytları ("Aslı" seçilirse ilk baytlar aynen), iptalde null.
class FotoDuzenleEkrani extends StatefulWidget {
  final Uint8List bytes;
  final double oran; // çerçeve genişlik / yükseklik
  final bool daire; // true: yuvarlak kılavuz gösterilir (profil)
  final int cikisGenislik; // kesilen fotoğrafın en fazla genişliği (piksel)
  const FotoDuzenleEkrani({super.key, required this.bytes, required this.oran, this.daire = false, this.cikisGenislik = 700});

  @override
  State<FotoDuzenleEkrani> createState() => _FotoDuzenleEkraniState();
}

class _FotoDuzenleEkraniState extends State<FotoDuzenleEkrani> {
  final _tc = TransformationController();
  ui.Image? _resim;
  bool _hata = false;
  bool _basladi = false;
  bool _kaydediliyor = false;
  Size _cerceve = Size.zero;
  double _s0 = 1; // fotoğrafı çerçeveyi tam dolduracak şekilde büyüten oran

  @override
  void initState() {
    super.initState();
    _coz();
  }

  @override
  void dispose() {
    _tc.dispose();
    _resim?.dispose();
    super.dispose();
  }

  Future<void> _coz() async {
    try {
      final codec = await ui.instantiateImageCodec(widget.bytes);
      final kare = await codec.getNextFrame();
      if (!mounted) {
        kare.image.dispose();
        return;
      }
      setState(() => _resim = kare.image);
    } catch (_) {
      if (mounted) setState(() => _hata = true);
    }
  }

  Future<void> _kaydet() async {
    final img = _resim;
    if (img == null || _kaydediliyor) return;
    setState(() => _kaydediliyor = true);
    try {
      final m = _tc.value;
      final k = m.getMaxScaleOnAxis();
      final tx = m.storage[12];
      final ty = m.storage[13];
      final iw = img.width.toDouble();
      final ih = img.height.toDouble();

      var w = _cerceve.width / (k * _s0);
      var h = _cerceve.height / (k * _s0);
      w = w.clamp(1.0, iw).toDouble();
      h = h.clamp(1.0, ih).toDouble();
      final sol = ((-tx / k) / _s0).clamp(0.0, iw - w).toDouble();
      final ust = ((-ty / k) / _s0).clamp(0.0, ih - h).toDouble();

      final cikisW = w.round().clamp(1, widget.cikisGenislik).toInt();
      final cikisH = (cikisW / widget.oran).round().clamp(1, 100000).toInt();

      final kayit = ui.PictureRecorder();
      final tuval = Canvas(kayit);
      tuval.drawImageRect(
        img,
        Rect.fromLTWH(sol, ust, w, h),
        Rect.fromLTWH(0, 0, cikisW.toDouble(), cikisH.toDouble()),
        Paint()..filterQuality = FilterQuality.high,
      );
      final resim = await kayit.endRecording().toImage(cikisW, cikisH);
      final veri = await resim.toByteData(format: ui.ImageByteFormat.png);
      resim.dispose();
      if (!mounted) return;
      if (veri == null) {
        setState(() => _kaydediliyor = false);
        return;
      }
      Navigator.pop(context, veri.buffer.asUint8List());
    } catch (_) {
      if (mounted) setState(() => _kaydediliyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text(l10n.photoAdjust)),
      body: SafeArea(
        child: _hata
            ? Center(child: Text(l10n.noPhotos, style: const TextStyle(color: Colors.white)))
            : _resim == null
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    children: [
                      Expanded(child: LayoutBuilder(builder: (context, c) => _alan(c))),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                        child: Text(l10n.photoAdjustHint, style: const TextStyle(color: Colors.white70, fontSize: 13), textAlign: TextAlign.center),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                        child: Row(children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white54), padding: const EdgeInsets.symmetric(vertical: 14)),
                              onPressed: _kaydediliyor ? null : () => Navigator.pop(context, widget.bytes),
                              child: Text(l10n.photoOriginal),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                              onPressed: _kaydediliyor ? null : _kaydet,
                              child: _kaydediliyor ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text(l10n.save),
                            ),
                          ),
                        ]),
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget _alan(BoxConstraints c) {
    final img = _resim!;
    var fw = c.maxWidth - 32;
    var fh = fw / widget.oran;
    if (fh > c.maxHeight - 16) {
      fh = c.maxHeight - 16;
      fw = fh * widget.oran;
    }
    if (fw < 10 || fh < 10) return const SizedBox.shrink();
    _cerceve = Size(fw, fh);
    final iw = img.width.toDouble();
    final ih = img.height.toDouble();
    _s0 = (fw / iw) > (fh / ih) ? fw / iw : fh / ih;
    final dw = iw * _s0;
    final dh = ih * _s0;

    if (!_basladi) {
      _basladi = true;
      // Fotoğraf başta ortalanmış olsun
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _tc.value = Matrix4.identity()..translate(-(dw - fw) / 2, -(dh - fh) / 2);
      });
    }

    return Center(
      child: SizedBox(
        width: fw,
        height: fh,
        child: Stack(
          fit: StackFit.expand,
          children: [
            InteractiveViewer(
              transformationController: _tc,
              constrained: false,
              minScale: 1,
              maxScale: 6,
              boundaryMargin: EdgeInsets.zero,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(width: dw, height: dh, child: RawImage(image: img, fit: BoxFit.fill)),
            ),
            if (widget.daire) IgnorePointer(child: CustomPaint(painter: _DaireKilavuzu())),
            IgnorePointer(child: Container(decoration: BoxDecoration(border: Border.all(color: Colors.white70, width: 1.5)))),
          ],
        ),
      ),
    );
  }
}

/// Profil için: çerçevenin dışında kalan (yuvarlağın dışı) köşeleri karartır, yuvarlağı çizer.
class _DaireKilavuzu extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final yol = Path()
      ..addRect(Offset.zero & size)
      ..addOval(Rect.fromCircle(center: size.center(Offset.zero), radius: size.shortestSide / 2))
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(yol, Paint()..color = Colors.black54);
    canvas.drawCircle(size.center(Offset.zero), size.shortestSide / 2, Paint()..color = Colors.white70..style = PaintingStyle.stroke..strokeWidth = 1.5);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
