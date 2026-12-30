
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'bayrak.dart';

/// Bir dil seçeneği: [yon] artı (+) şeklindeki düzenekte hangi uçta durduğunu gösterir.
class DilSecenegi {
  final String kod;
  final String ad; // dilin kendi adıyla yazılışı (çeviri gerektirmez)
  final Offset yon; // (0,-1)=yukarı, (-1,0)=sol, (1,0)=sağ, (0,1)=aşağı
  final bool aktif;
  const DilSecenegi(this.kod, this.ad, this.yon, {this.aktif = true});
}

/// Araba vites kolu gibi dil seçici: yuvarlak halka artı şeklindeki yolda gezer.
/// Bir uçtan başka uca geçerken önce ortaya gelir, sonra yeni uca gider.
/// Halkanın içinden altındaki bayrak görünür. Halka varınca dil değişir.
class DilSecici extends StatefulWidget {
  /// Her yerde aynı boyut kullanılsın diye tek sabit
  static const double standartBoyut = 104;

  final String secili;
  final ValueChanged<String> onSecildi;
  final double boyut;
  final bool adGoster;
  const DilSecici({super.key, required this.secili, required this.onSecildi, this.boyut = standartBoyut, this.adGoster = true});

  /// Artı (+) şeklindeki düzenek: yukarı English, sol Türkçe, sağ Русский, aşağı Türkmençe.
  static const List<DilSecenegi> secenekler = [
    DilSecenegi('en', 'English', Offset(0, -1)),
    DilSecenegi('tr', 'Türkçe', Offset(-1, 0)),
    DilSecenegi('ru', 'Русский', Offset(1, 0)),
    DilSecenegi('tk', 'Türkmençe', Offset(0, 1)),
  ];

  @override
  State<DilSecici> createState() => _DilSeciciState();
}

class _DilSeciciState extends State<DilSecici> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  Offset _konum = Offset.zero; // merkeze göre; uçlar -1..1 (px için _mesafe ile çarpılır)
  String _kod = 'tr';
  List<Offset> _yol = const [];
  double _yolUzunlugu = 0;
  DilSecenegi? _hedef;

  bool _suruklemede = false;
  Offset _surukleBasKonum = Offset.zero;
  Offset _surukleBasPointer = Offset.zero;
  double _mesafe = 1; // uç ile merkez arası piksel (build'de hesaplanır)

  DilSecenegi _bul(String kod) => DilSecici.secenekler.firstWhere((s) => s.kod == kod, orElse: () => DilSecici.secenekler[1]);
  bool _aktifMi(Offset yon) => DilSecici.secenekler.any((s) => s.yon == yon && s.aktif);

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this)..addListener(_adim)..addStatusListener(_durum);
    final s = _bul(widget.secili);
    _kod = s.kod;
    _konum = s.yon;
  }

  @override
  void didUpdateWidget(DilSecici old) {
    super.didUpdateWidget(old);
    if (!_ctrl.isAnimating && !_suruklemede && widget.secili != _kod) {
      final s = _bul(widget.secili);
      setState(() { _kod = s.kod; _konum = s.yon; });
    }
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  // ---------- Animasyon: şimdiki yer -> (gerekirse orta) -> hedef ----------
  void _git(DilSecenegi hedef) {
    if (!hedef.aktif) return;
    _ctrl.stop();
    final bas = _konum;
    if ((bas - hedef.yon).distance < 0.01) {
      if (_kod != hedef.kod) { _kod = hedef.kod; widget.onSecildi(hedef.kod); }
      return;
    }
    final yol = <Offset>[bas];
    final basDikey = bas.dx.abs() < 0.001;
    final basYatay = bas.dy.abs() < 0.001;
    final hedefDikey = hedef.yon.dx == 0;
    final ayniEksen = hedefDikey ? basDikey : basYatay;
    if (!ayniEksen) yol.add(Offset.zero); // önce ortaya gel (vites kolu gibi)
    yol.add(hedef.yon);

    var uzunluk = 0.0;
    for (var i = 0; i < yol.length - 1; i++) { uzunluk += (yol[i + 1] - yol[i]).distance; }
    _yol = yol;
    _yolUzunlugu = uzunluk;
    _hedef = hedef;
    _ctrl.duration = Duration(milliseconds: (260 + uzunluk * 220).round());
    _ctrl.forward(from: 0);
  }

  Offset _noktaBul(double d) {
    for (var i = 0; i < _yol.length - 1; i++) {
      final a = _yol[i];
      final b = _yol[i + 1];
      final len = (b - a).distance;
      if (d <= len || i == _yol.length - 2) {
        return len == 0 ? b : Offset.lerp(a, b, (d / len).clamp(0.0, 1.0).toDouble())!;
      }
      d -= len;
    }
    return _yol.isEmpty ? _konum : _yol.last;
  }

  void _adim() {
    final t = Curves.easeInOutCubic.transform(_ctrl.value);
    setState(() => _konum = _noktaBul(t * _yolUzunlugu));
  }

  void _durum(AnimationStatus durum) {
    if (durum == AnimationStatus.completed && _hedef != null) {
      final h = _hedef!;
      setState(() { _konum = h.yon; _kod = h.kod; });
      widget.onSecildi(h.kod);
    }
  }

  // ---------- Sürükleme: halka sadece artı şeklindeki yolda kalır ----------
  Offset _iskeleyeSikistir(Offset p) {
    final xMin = _aktifMi(const Offset(-1, 0)) ? -1.0 : 0.0;
    final xMax = _aktifMi(const Offset(1, 0)) ? 1.0 : 0.0;
    final yMin = _aktifMi(const Offset(0, -1)) ? -1.0 : 0.0;
    final yMax = _aktifMi(const Offset(0, 1)) ? 1.0 : 0.0;
    final yatay = Offset(p.dx.clamp(xMin, xMax).toDouble(), 0);
    final dikey = Offset(0, p.dy.clamp(yMin, yMax).toDouble());
    return (p - yatay).distance <= (p - dikey).distance ? yatay : dikey;
  }

  void _surukleBasla(DragStartDetails d) {
    _ctrl.stop();
    _suruklemede = true;
    _surukleBasKonum = _konum;
    _surukleBasPointer = d.globalPosition;
  }

  void _surukleGuncelle(DragUpdateDetails d) {
    final fark = (d.globalPosition - _surukleBasPointer) / _mesafe;
    setState(() => _konum = _iskeleyeSikistir(_surukleBasKonum + fark));
  }

  void _surukleBitir(DragEndDetails d) {
    _suruklemede = false;
    DilSecenegi? en;
    var enMesafe = double.infinity;
    for (final s in DilSecici.secenekler) {
      if (!s.aktif) continue;
      final m = (s.yon - _konum).distance;
      if (m < enMesafe) { enMesafe = m; en = s; }
    }
    if (en != null) _git(en);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return LayoutBuilder(builder: (context, c) {
      final s = math.min(widget.boyut, c.maxWidth.isFinite ? c.maxWidth : widget.boyut);
      final merkez = s / 2;
      _mesafe = s * 0.33;
      final bayrakW = s * 0.20;
      final bayrakH = bayrakW * 0.68;
      final k = s * 0.34;
      const dokunmaPayi = 8.0;

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: s,
            height: s,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                CustomPaint(size: Size(s, s), painter: _ArtiPainter(dolgu: cs.surface, cizgi: cs.outline)),
                for (final o in DilSecici.secenekler)
                  Positioned(
                    left: merkez + o.yon.dx * _mesafe - bayrakW / 2 - dokunmaPayi,
                    top: merkez + o.yon.dy * _mesafe - bayrakH / 2 - dokunmaPayi,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _git(o),
                      child: Padding(
                        padding: const EdgeInsets.all(dokunmaPayi),
                        child: Opacity(opacity: o.aktif ? 1 : 0.3, child: Bayrak(kod: o.kod, genislik: bayrakW)),
                      ),
                    ),
                  ),
                // Halka: ortası boş, altındaki bayrak görünür
                Positioned(
                  left: merkez + _konum.dx * _mesafe - k / 2,
                  top: merkez + _konum.dy * _mesafe - k / 2,
                  width: k,
                  height: k,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanStart: _surukleBasla,
                    onPanUpdate: _surukleGuncelle,
                    onPanEnd: _surukleBitir,
                    child: const CustomPaint(painter: _HalkaPainter()),
                  ),
                ),
              ],
            ),
          ),
          if (widget.adGoster) ...[
            const SizedBox(height: 4),
            Text(_bul(_kod).ad, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ],
      );
    });
  }
}

/// Artı (+) şeklindeki, köşeleri yuvarlak zemin
class _ArtiPainter extends CustomPainter {
  final Color dolgu;
  final Color cizgi;
  _ArtiPainter({required this.dolgu, required this.cizgi});

  Path _yuvarlakCokgen(List<Offset> pts, List<double> radii) {
    final n = pts.length;
    final path = Path();
    for (var i = 0; i < n; i++) {
      final prev = pts[(i - 1 + n) % n];
      final cur = pts[i];
      final next = pts[(i + 1) % n];
      final v1 = prev - cur;
      final v2 = next - cur;
      final r = math.min(radii[i], math.min(v1.distance, v2.distance) / 2);
      final a = cur + v1 / v1.distance * r;
      final b = cur + v2 / v2.distance * r;
      if (i == 0) { path.moveTo(a.dx, a.dy); } else { path.lineTo(a.dx, a.dy); }
      path.quadraticBezierTo(cur.dx, cur.dy, b.dx, b.dy);
    }
    path.close();
    return path;
  }

  Path _artiYolu(double s) {
    final c = s / 2;
    final a = s * 0.19; // kolun yarı kalınlığı
    final e = s / 2 - 1.5; // kolun ucu
    final pts = [
      Offset(c - a, c - e), Offset(c + a, c - e), Offset(c + a, c - a), // üst kol
      Offset(c + e, c - a), Offset(c + e, c + a), Offset(c + a, c + a), // sağ kol
      Offset(c + a, c + e), Offset(c - a, c + e), Offset(c - a, c + a), // alt kol
      Offset(c - e, c + a), Offset(c - e, c - a), Offset(c - a, c - a), // sol kol
    ];
    final dis = s * 0.13;
    final ic = s * 0.07;
    return _yuvarlakCokgen(pts, [dis, dis, ic, dis, dis, ic, dis, dis, ic, dis, dis, ic]);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final yol = _artiYolu(size.width);
    canvas.drawShadow(yol, Colors.black, 2, false);
    canvas.drawPath(yol, Paint()..color = dolgu);
    canvas.drawPath(yol, Paint()..color = cizgi..style = PaintingStyle.stroke..strokeWidth = math.max(1.2, size.width * 0.012)..strokeJoin = StrokeJoin.round);
  }

  @override
  bool shouldRepaint(covariant _ArtiPainter old) => old.dolgu != dolgu || old.cizgi != cizgi;
}

/// Ortası boş halka (içinden bayrak görünsün diye dolgu ve dolgulu gölge YOK). Boyutla orantılı çizilir.
class _HalkaPainter extends CustomPainter {
  const _HalkaPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final w = size.width * 0.09;
    final r = size.width / 2 - w / 2 - 1;
    // Sadece halkanın gölgesi
    canvas.drawCircle(c.translate(0, size.width * 0.03), r, Paint()..color = Colors.black45..style = PaintingStyle.stroke..strokeWidth = w..maskFilter = MaskFilter.blur(BlurStyle.normal, size.width * 0.05));
    canvas.drawCircle(c, r, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = w);
    canvas.drawCircle(c, r + w / 2, Paint()..color = Colors.black26..style = PaintingStyle.stroke..strokeWidth = 0.8);
  }

  @override
  bool shouldRepaint(covariant _HalkaPainter old) => false;
}
