
import '../models/kisi.dart';

/// Bir ayın özeti
class AyOzeti {
  final int alinan;   // o ay alınan (oluşturulan) sipariş sayısı
  final int teslim;   // o ay teslim edilen sipariş sayısı
  final double tutar; // o ay teslim edilenlerin (fiyatı girilmiş) toplam parası
  const AyOzeti(this.alinan, this.teslim, this.tutar);
}

class IstatistikVerisi {
  final Map<int, AyOzeti> aylar;
  final int? enEskiAy;
  final int? enYeniAy;
  const IstatistikVerisi({required this.aylar, this.enEskiAy, this.enYeniAy});

  factory IstatistikVerisi.bos() => const IstatistikVerisi(aylar: {});
  AyOzeti ay(int anahtar) => aylar[anahtar] ?? const AyOzeti(0, 0, 0);
}

class IstatistikService {
  /// Ay anahtarı: yıl*12 + (ay-1). Böylece aylar sıralanabilir ve toplama/çıkarma ile gezilebilir.
  static int ayAnahtari(DateTime d) => d.year * 12 + d.month - 1;
  static int yilOf(int anahtar) => anahtar ~/ 12;
  static int ayOf(int anahtar) => anahtar % 12 + 1;

  /// - alınan: listenin oluşturulduğu aya göre (ayın 1'inden sonuna kadar)
  /// - teslim: "Teslim edildi" işaretlendiği aya göre
  /// - tutar: teslim edilen ve fiyatı girilmiş siparişlerin toplamı (teslim edildiği aya göre)
  static IstatistikVerisi hesapla(List<Kisi> kisiler) {
    final alinan = <int, int>{};
    final teslim = <int, int>{};
    final tutar = <int, double>{};
    int? enEski;
    int? enYeni;

    void izle(int a) {
      final e = enEski;
      final y = enYeni;
      if (e == null || a < e) enEski = a;
      if (y == null || a > y) enYeni = a;
    }

    for (final kisi in kisiler) {
      for (final k in kisi.kiyafetler) {
        final a = ayAnahtari(k.createdAt);
        alinan[a] = (alinan[a] ?? 0) + 1;
        izle(a);

        final te = k.teslimEdildi;
        if (te != null) {
          final t = ayAnahtari(te);
          teslim[t] = (teslim[t] ?? 0) + 1;
          izle(t);
          final f = k.fiyat;
          if (f != null) tutar[t] = (tutar[t] ?? 0) + f;
        }
      }
    }

    final aylar = <int, AyOzeti>{};
    final anahtarlar = <int>{...alinan.keys, ...teslim.keys, ...tutar.keys};
    for (final a in anahtarlar) {
      aylar[a] = AyOzeti(alinan[a] ?? 0, teslim[a] ?? 0, tutar[a] ?? 0);
    }
    return IstatistikVerisi(aylar: aylar, enEskiAy: enEski, enYeniAy: enYeni);
  }

  /// 12500 -> "12 500", 99.5 -> "99.5"
  static String sayiBicimi(double v) {
    final s = v == v.roundToDouble()
        ? v.toInt().toString()
        : v.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
    final parts = s.split('.');
    final tam = parts[0];
    final buf = StringBuffer();
    for (var i = 0; i < tam.length; i++) {
      if (i > 0 && (tam.length - i) % 3 == 0 && tam[i - 1] != '-') buf.write(' ');
      buf.write(tam[i]);
    }
    return parts.length > 1 ? '$buf.${parts[1]}' : buf.toString();
  }
}
