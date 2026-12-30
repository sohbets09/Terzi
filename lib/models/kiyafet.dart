import 'olcu_degeri.dart';
import 'olcu_grubu.dart';

class Kiyafet {
  String isim;
  Map<String, OlcuDegeri> olculer;
  String telefon;
  String adres;
  DateTime? teslimTarihi;
  DateTime createdAt;
  List<OlcuGrubu> ozelGruplar;
  Map<String, String> ekGrupEslesmesi;
  String? fotograf;
  String? icFotograf;
  double? fiyat;
  DateTime? teslimEdildi;

  Kiyafet({
    required this.isim,
    Map<String, OlcuDegeri>? olculer,
    this.telefon = '',
    this.adres = '',
    this.teslimTarihi,
    DateTime? createdAt,
    List<OlcuGrubu>? ozelGruplar,
    Map<String, String>? ekGrupEslesmesi,
    this.fotograf,
    this.icFotograf,
    this.fiyat,
    this.teslimEdildi,
  })  : olculer = olculer ?? {},
        createdAt = createdAt ?? DateTime.now(),
        ozelGruplar = ozelGruplar ?? [],
        ekGrupEslesmesi = ekGrupEslesmesi ?? {};

  int get doluOlcuSayisi => olculer.values.where((o) => o.deger != null).length;

  int get bildirimId => createdAt.millisecondsSinceEpoch % 2147483647;

  int? get kalanGun {
    if (teslimTarihi == null) return null;
    final now = DateTime.now();
    final bugun = DateTime(now.year, now.month, now.day);
    final hedef = DateTime(teslimTarihi!.year, teslimTarihi!.month, teslimTarihi!.day);
    return hedef.difference(bugun).inDays;
  }
}
