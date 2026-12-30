import 'dart:math' as math;
import 'package:flutter/material.dart';
 
/// Küçük bayrak çizimi (resim dosyası gerektirmez). kod: 'tr', 'tk', 'ru', 'en'
class Bayrak extends StatelessWidget {
  final String kod;
  final double genislik;
  const Bayrak({super.key, required this.kod, required this.genislik});
 
  @override
  Widget build(BuildContext context) {
    return Container(
      width: genislik,
      height: genislik * 0.68,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.black26, width: 0.8)),
      child: CustomPaint(painter: _BayrakPainter(kod)),
    );
  }
}
 
class _BayrakPainter extends CustomPainter {
  final String kod;
  _BayrakPainter(this.kod);
 
  static const _beyazRenk = Colors.white;
 
  Path _yildiz(Offset c, double r, double donus) {
    final p = Path();
    final ic = r * 0.382;
    for (var i = 0; i < 10; i++) {
      final rad = i.isEven ? r : ic;
      final a = donus + i * math.pi / 5;
      final nokta = Offset(c.dx + rad * math.cos(a), c.dy + rad * math.sin(a));
      if (i == 0) { p.moveTo(nokta.dx, nokta.dy); } else { p.lineTo(nokta.dx, nokta.dy); }
    }
    p.close();
    return p;
  }
 
  void _tr(Canvas canvas, Size s) {
    final kirmizi = Paint()..color = const Color(0xFFE30A17);
    final beyaz = Paint()..color = _beyazRenk;
    canvas.drawRect(Offset.zero & s, kirmizi);
    final r = s.height * 0.30;
    final c = Offset(s.width * 0.38, s.height * 0.5);
    canvas.drawCircle(c, r, beyaz);
    canvas.drawCircle(c.translate(r * 0.28, 0), r * 0.8, kirmizi);
    canvas.drawPath(_yildiz(Offset(s.width * 0.64, s.height * 0.5), s.height * 0.16, -math.pi / 2 + math.pi / 10), beyaz);
  }
 
  void _ru(Canvas canvas, Size s) {
    final h = s.height / 3;
    canvas.drawRect(Rect.fromLTWH(0, 0, s.width, h), Paint()..color = _beyazRenk);
    canvas.drawRect(Rect.fromLTWH(0, h, s.width, h), Paint()..color = const Color(0xFF0039A6));
    canvas.drawRect(Rect.fromLTWH(0, 2 * h, s.width, h + 1), Paint()..color = const Color(0xFFD52B1E));
  }
 
  void _tk(Canvas canvas, Size s) {
    final yesil = Paint()..color = const Color(0xFF00843D);
    final beyaz = Paint()..color = _beyazRenk;
    canvas.drawRect(Offset.zero & s, yesil);
 
    // Halı deseni şeridi
    final bant = Rect.fromLTWH(s.width * 0.10, 0, s.width * 0.17, s.height);
    canvas.drawRect(bant, Paint()..color = const Color(0xFFD22630));
    final desen = Paint()..color = const Color(0xFFF2C14E);
    final d = s.width * 0.045;
    for (var i = 0; i < 3; i++) {
      final cy = s.height * (0.2 + 0.3 * i);
      final cx = bant.center.dx;
      final p = Path()
        ..moveTo(cx, cy - d)
        ..lineTo(cx + d, cy)
        ..lineTo(cx, cy + d)
        ..lineTo(cx - d, cy)
        ..close();
      canvas.drawPath(p, desen);
    }
 
    // Hilal ve beş yıldız
    final c = Offset(s.width * 0.48, s.height * 0.30);
    final r = s.height * 0.17;
    canvas.drawCircle(c, r, beyaz);
    canvas.drawCircle(c.translate(r * 0.3, -r * 0.05), r * 0.8, yesil);
    for (var i = 0; i < 5; i++) {
      final a = -0.9 + i * 0.45;
      canvas.drawCircle(Offset(c.dx + math.cos(a) * r * 1.9, c.dy + math.sin(a) * r * 1.9), 1.1, beyaz);
    }
  }
 
  void _en(Canvas canvas, Size s) {
    final kirmizi = Paint()..color = const Color(0xFFB22234);
    final beyaz = Paint()..color = _beyazRenk;
    const n = 13;
    final sh = s.height / n;
    for (var i = 0; i < n; i++) {
      canvas.drawRect(Rect.fromLTWH(0, i * sh, s.width, sh + 0.5), i.isEven ? kirmizi : beyaz);
    }
    final canton = Rect.fromLTWH(0, 0, s.width * 0.44, sh * 7);
    canvas.drawRect(canton, Paint()..color = const Color(0xFF3C3B6E));
    for (var i = 0; i < 3; i++) {
      for (var j = 0; j < 4; j++) {
        canvas.drawCircle(Offset(canton.width * (0.15 + 0.23 * j), canton.height * (0.2 + 0.3 * i)), 0.9, beyaz);
      }
    }
  }
 
  @override
  void paint(Canvas canvas, Size size) {
    switch (kod) {
      case 'tr': _tr(canvas, size); break;
      case 'ru': _ru(canvas, size); break;
      case 'tk': _tk(canvas, size); break;
      case 'en': _en(canvas, size); break;
      default: canvas.drawRect(Offset.zero & size, Paint()..color = Colors.grey);
    }
  }
 
  @override
  bool shouldRepaint(covariant _BayrakPainter old) => old.kod != kod;
}