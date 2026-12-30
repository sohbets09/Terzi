
import 'package:flutter/material.dart';
import '../services/tema_paleti.dart';

/// Ekranların arka planı: Telegram sohbetindeki gibi çok silik terzi çizgileri
/// (makas, iğne-iplik, metre, askı, düğme, gömlek). Çizgi rengi tema rengine göre değişir.
/// Hazır resim dosyası kullanmaz; çizgiler kodla çizilir (APK büyümez).
class TerziArkaPlan extends StatelessWidget {
  final Widget child;
  const TerziArkaPlan({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final koyuMu = tema.brightness == Brightness.dark;
    final renkler = TemaRenkleri.of(context);
    // Açık temada koyu ton, koyu temada açık ton; çok silik (şeffaflık düşük)
    final cizgiRengi = (koyuMu ? renkler.acik : renkler.koyu).withValues(alpha: koyuMu ? 0.15 : 0.09);
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: tema.colorScheme.surface),
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(painter: _NagisPainter(cizgiRengi)),
          ),
        ),
        child,
      ],
    );
  }
}

/// Sayfa geçişi: her yeni ekranı TerziArkaPlan ile sarar. Böylece ekran kodlarına dokunmak gerekmez.
/// (Scaffold arka planı şeffaf yapıldı; geçiş sırasında iki ekran üst üste karışmasın diye
/// arka plan her sayfanın kendisiyle birlikte hareket eder.)
class TerziSayfaGecisi extends PageTransitionsBuilder {
  const TerziSayfaGecisi();

  static const PageTransitionsBuilder _temel = ZoomPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return _temel.buildTransitions<T>(route, context, animation, secondaryAnimation, TerziArkaPlan(child: child));
  }
}

class _NagisPainter extends CustomPainter {
  final Color renk;
  const _NagisPainter(this.renk);

  static const double _hucre = 92; // bir çizginin kapladığı kare
  static const double _kutu = 50; // her çizginin kendi çizim alanı

  @override
  void paint(Canvas canvas, Size size) {
    final boya = Paint()
      ..color = renk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final satirSayisi = (size.height / _hucre).ceil() + 1;
    final sutunSayisi = (size.width / _hucre).ceil() + 2;

    for (var r = 0; r < satirSayisi; r++) {
      final kayma = r.isOdd ? _hucre / 2 : 0.0; // tek satırlar yarım kaydırılır
      for (var c = -1; c < sutunSayisi; c++) {
        final tur = (r * 2 + (c + 1) * 3) % 6;
        final aci = (((r * 7 + (c + 1) * 5) % 9) - 4) * 0.13; // hafif eğik, düzensiz
        final x = c * _hucre + kayma + (_hucre - _kutu) / 2;
        final y = r * _hucre + (_hucre - _kutu) / 2;
        canvas.save();
        canvas.translate(x + _kutu / 2, y + _kutu / 2);
        canvas.rotate(aci);
        canvas.translate(-_kutu / 2, -_kutu / 2);
        switch (tur) {
          case 0:
            _makas(canvas, boya);
            break;
          case 1:
            _igne(canvas, boya);
            break;
          case 2:
            _metre(canvas, boya);
            break;
          case 3:
            _aski(canvas, boya);
            break;
          case 4:
            _dugme(canvas, boya);
            break;
          default:
            _gomlek(canvas, boya);
        }
        canvas.restore();
      }
    }
  }

  void _makas(Canvas c, Paint p) {
    c.drawCircle(const Offset(12, 38), 6, p);
    c.drawCircle(const Offset(38, 38), 6, p);
    c.drawLine(const Offset(16, 33), const Offset(38, 6), p);
    c.drawLine(const Offset(34, 33), const Offset(12, 6), p);
  }

  void _igne(Canvas c, Paint p) {
    c.drawLine(const Offset(8, 44), const Offset(40, 8), p);
    c.drawCircle(const Offset(38, 10), 2, p);
    final iplik = Path()
      ..moveTo(38, 10)
      ..cubicTo(52, 20, 30, 30, 40, 46);
    c.drawPath(iplik, p);
  }

  void _metre(Canvas c, Paint p) {
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(3, 14, 44, 22), const Radius.circular(5)), p);
    for (var i = 0; i < 6; i++) {
      final x = 11.0 + i * 6.5;
      c.drawLine(Offset(x, 14), Offset(x, i.isEven ? 23 : 19), p);
    }
    c.drawCircle(const Offset(40, 29), 2.5, p);
  }

  void _aski(Canvas c, Paint p) {
    final kanca = Path()
      ..moveTo(25, 22)
      ..cubicTo(25, 16, 31, 16, 31, 10)
      ..cubicTo(31, 4, 20, 4, 20, 10);
    c.drawPath(kanca, p);
    final govde = Path()
      ..moveTo(25, 22)
      ..lineTo(4, 40)
      ..lineTo(46, 40)
      ..close();
    c.drawPath(govde, p);
  }

  void _dugme(Canvas c, Paint p) {
    c.drawCircle(const Offset(25, 25), 16, p);
    c.drawCircle(const Offset(25, 25), 11, p);
    c.drawCircle(const Offset(21, 21), 1.4, p);
    c.drawCircle(const Offset(29, 21), 1.4, p);
    c.drawCircle(const Offset(21, 29), 1.4, p);
    c.drawCircle(const Offset(29, 29), 1.4, p);
  }

  void _gomlek(Canvas c, Paint p) {
    final yol = Path()
      ..moveTo(17, 6)
      ..lineTo(5, 14)
      ..lineTo(10, 22)
      ..lineTo(15, 19)
      ..lineTo(15, 44)
      ..lineTo(35, 44)
      ..lineTo(35, 19)
      ..lineTo(40, 22)
      ..lineTo(45, 14)
      ..lineTo(33, 6)
      ..quadraticBezierTo(25, 15, 17, 6)
      ..close();
    c.drawPath(yol, p);
  }

  @override
  bool shouldRepaint(covariant _NagisPainter old) => old.renk != renk;
}
