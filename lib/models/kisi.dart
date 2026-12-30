import 'kiyafet.dart';

class Kisi {
  String isim;
  List<Kiyafet> kiyafetler;
  String? fotograf;
  bool isStandalone;
  DateTime createdAt;

  Kisi({
    required this.isim,
    List<Kiyafet>? kiyafetler,
    this.fotograf,
    this.isStandalone = false,
    DateTime? createdAt,
  })  : kiyafetler = kiyafetler ?? [],
        createdAt = createdAt ?? DateTime.now();
}