class OlcuGecmis {
  final double deger;
  final DateTime tarih;
  OlcuGecmis({required this.deger, required this.tarih});
}

class OlcuDegeri {
  final String isim;
  double? deger;
  List<OlcuGecmis> gecmis;

  OlcuDegeri({required this.isim, this.deger, List<OlcuGecmis>? gecmis})
      : gecmis = gecmis ?? [];

  void degerGuncelle(double? yeni) {
    if (yeni == null) {
      deger = null;
      return;
    }
    if (deger != null && deger != yeni) {
      gecmis.add(OlcuGecmis(deger: deger!, tarih: DateTime.now()));
    }
    deger = yeni;
  }
}