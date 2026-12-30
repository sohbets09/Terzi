import 'package:flutter/material.dart';

/// Tema paleti: seed = düğme/vurgu renklerinin kaynağı, koyu -> açık = üst çubuğun gradyanı (kalın renkten açılarak gider)
class TemaPaleti {
  final Color seed;
  final Color koyu;
  final Color acik;
  const TemaPaleti(this.seed, this.koyu, this.acik);

  static const List<TemaPaleti> hepsi = [
    TemaPaleti(Color(0xFF8D6E63), Color(0xFF4E342E), Color(0xFF8D6E63)), // 0 Kahve (varsayılan)
    TemaPaleti(Color(0xFF1E88E5), Color(0xFF0B2F5B), Color(0xFF2F80D1)), // 1 Deniz mavisi
    TemaPaleti(Color(0xFF2E7D32), Color(0xFF0A3B2C), Color(0xFF2F9E6B)), // 2 Zümrüt yeşili
    TemaPaleti(Color(0xFFE64A19), Color(0xFF7A1A12), Color(0xFFE0592A)), // 3 Gün batımı
    TemaPaleti(Color(0xFF7B1FA2), Color(0xFF34145A), Color(0xFF8E44AD)), // 4 Mor
  ];

  static TemaPaleti al(int i) => hepsi[(i >= 0 && i < hepsi.length) ? i : 0];
}

/// Temaya eklenen özel renkler (üst çubuk gradyanı)
class TemaRenkleri extends ThemeExtension<TemaRenkleri> {
  final Color koyu;
  final Color acik;
  const TemaRenkleri({required this.koyu, required this.acik});

  LinearGradient get gradyan => LinearGradient(colors: [koyu, acik], begin: Alignment.centerLeft, end: Alignment.centerRight);

  static TemaRenkleri of(BuildContext context) =>
      Theme.of(context).extension<TemaRenkleri>() ?? const TemaRenkleri(koyu: Color(0xFF4E342E), acik: Color(0xFF8D6E63));

  @override
  TemaRenkleri copyWith({Color? koyu, Color? acik}) => TemaRenkleri(koyu: koyu ?? this.koyu, acik: acik ?? this.acik);

  @override
  TemaRenkleri lerp(ThemeExtension<TemaRenkleri>? other, double t) {
    if (other is! TemaRenkleri) return this;
    return TemaRenkleri(koyu: Color.lerp(koyu, other.koyu, t)!, acik: Color.lerp(acik, other.acik, t)!);
  }
}
