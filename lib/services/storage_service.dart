import 'dart:convert';
import 'dart:ui' show Locale;
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_localizations.dart';
import '../models/kisi.dart';
import '../models/kiyafet.dart';
import '../models/olcu_degeri.dart';
import '../models/olcu_grubu.dart';

class StorageService {
  static const _keyKisiler = 'kisiler';
  static const _keyKullaniciAdi = 'kullanici_adi';
  static const _keyKullaniciSoyadi = 'kullanici_soyadi';
  static const _keyUnvan = 'unvan';
  static const _keyProfilFoto = 'profil_foto';
  static const _keyDukkanAdi = 'dukkan_adi';
  static const _keyDukkanTelefon = 'dukkan_telefon';
  static const _keyDukkanAdres = 'dukkan_adres';
  static const _keyOlcuSablonu = 'olcu_sablonu';
  static const _keyTema = 'tema';
  static const _keyTemaRengi = 'tema_rengi';
  static const _keySilmeModu = 'olcu_silme_modu';
  static const _keyOlcuGruplari = 'olcu_gruplari';
  static const _keyDil = 'dil_kodu';

  Future<void> kisileriKaydet(List<Kisi> kisiler) async {
    final prefs = await SharedPreferences.getInstance();
    final json = kisiler.map(_kisiToJson).toList();
    await prefs.setString(_keyKisiler, jsonEncode(json));
  }

  Future<List<Kisi>> kisileriYukle() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(_keyKisiler);
    if (str == null || str.isEmpty) return [];
    try {
      final liste = jsonDecode(str) as List;
      return liste.map((j) => _kisiFromJson(j as Map<String, dynamic>)).toList();
    } catch (_) { return []; }
  }

  Map<String, dynamic> _kisiToJson(Kisi k) => {
        'isim': k.isim, 'fotograf': k.fotograf, 'isStandalone': k.isStandalone,
        'createdAt': k.createdAt.toIso8601String(), 'kiyafetler': k.kiyafetler.map(_kiyafetToJson).toList(),
      };

  Kisi _kisiFromJson(Map<String, dynamic> j) {
    final kiyafetler = (j['kiyafetler'] as List? ?? []).map((x) => _kiyafetFromJson(x as Map<String, dynamic>)).toList();
    return Kisi(
      isim: j['isim'] as String, kiyafetler: kiyafetler, fotograf: j['fotograf'] as String?,
      isStandalone: j['isStandalone'] as bool? ?? false, createdAt: j['createdAt'] != null ? DateTime.parse(j['createdAt'] as String) : DateTime.now(),
    );
  }

  Map<String, dynamic> _kiyafetToJson(Kiyafet k) => {
        'isim': k.isim, 'telefon': k.telefon, 'adres': k.adres,
        'teslimTarihi': k.teslimTarihi?.toIso8601String(), 'createdAt': k.createdAt.toIso8601String(),
        'fotograf': k.fotograf, 'icFotograf': k.icFotograf, 'fiyat': k.fiyat,
        'teslimEdildi': k.teslimEdildi?.toIso8601String(),
        'ozelGruplar': k.ozelGruplar.map((g) => {'isim': g.isim, 'olculer': g.olculer}).toList(),
        'ekGrup': k.ekGrupEslesmesi,
        'olculer': k.olculer.map((key, value) => MapEntry(key, _olcuToJson(value))),
      };

  Kiyafet _kiyafetFromJson(Map<String, dynamic> j) {
    final olculer = <String, OlcuDegeri>{};
    final map = (j['olculer'] as Map<String, dynamic>? ?? {});
    map.forEach((key, value) { olculer[key] = _olcuFromJson(key, value as Map<String, dynamic>); });

    final ozelGruplar = <OlcuGrubu>[];
    final ozelList = (j['ozelGruplar'] as List? ?? []);
    for (var g in ozelList) {
      ozelGruplar.add(OlcuGrubu(isim: g['isim'], olculer: List<String>.from(g['olculer'] ?? [])));
    }

    final ekGrup = <String, String>{};
    (j['ekGrup'] as Map? ?? {}).forEach((key, value) { ekGrup[key.toString()] = value.toString(); });

    return Kiyafet(
      isim: j['isim'] as String, olculer: olculer, telefon: j['telefon'] as String? ?? '',
      adres: j['adres'] as String? ?? '', teslimTarihi: j['teslimTarihi'] != null ? DateTime.tryParse(j['teslimTarihi'] as String) : null,
      createdAt: j['createdAt'] != null ? DateTime.parse(j['createdAt'] as String) : DateTime.now(),
      ozelGruplar: ozelGruplar, ekGrupEslesmesi: ekGrup, fotograf: j['fotograf'] as String?, icFotograf: j['icFotograf'] as String?,
      fiyat: (j['fiyat'] as num?)?.toDouble(),
      teslimEdildi: j['teslimEdildi'] != null ? DateTime.tryParse(j['teslimEdildi'] as String) : null,
    );
  }

  Map<String, dynamic> _olcuToJson(OlcuDegeri o) => {'deger': o.deger, 'gecmis': o.gecmis.map((g) => {'deger': g.deger, 'tarih': g.tarih.toIso8601String()}).toList()};

  OlcuDegeri _olcuFromJson(String isim, Map<String, dynamic> j) {
    final gecmis = (j['gecmis'] as List? ?? []).map((g) => OlcuGecmis(deger: (g['deger'] as num).toDouble(), tarih: DateTime.parse(g['tarih'] as String))).toList();
    return OlcuDegeri(isim: isim, deger: j['deger'] != null ? (j['deger'] as num).toDouble() : null, gecmis: gecmis);
  }

  Future<String?> kullaniciAdiYukle() async { final p = await SharedPreferences.getInstance(); return p.getString(_keyKullaniciAdi); }
  Future<void> kullaniciAdiKaydet(String isim) async { final p = await SharedPreferences.getInstance(); await p.setString(_keyKullaniciAdi, isim); }
  Future<String?> kullaniciSoyadiYukle() async { final p = await SharedPreferences.getInstance(); return p.getString(_keyKullaniciSoyadi); }
  Future<void> kullaniciSoyadiKaydet(String soyad) async { final p = await SharedPreferences.getInstance(); await p.setString(_keyKullaniciSoyadi, soyad); }
  Future<String?> unvanYukle() async { final p = await SharedPreferences.getInstance(); return p.getString(_keyUnvan); }
  Future<void> unvanKaydet(String unvan) async { final p = await SharedPreferences.getInstance(); await p.setString(_keyUnvan, unvan); }
  Future<String?> profilFotoYukle() async { final p = await SharedPreferences.getInstance(); return p.getString(_keyProfilFoto); }
  Future<void> profilFotoKaydet(String? foto) async {
    final p = await SharedPreferences.getInstance();
    if (foto == null) { await p.remove(_keyProfilFoto); } else { await p.setString(_keyProfilFoto, foto); }
  }
  Future<String?> dukkanAdiYukle() async { final p = await SharedPreferences.getInstance(); return p.getString(_keyDukkanAdi); }
  Future<void> dukkanAdiKaydet(String isim) async { final p = await SharedPreferences.getInstance(); await p.setString(_keyDukkanAdi, isim); }
  Future<String?> dukkanTelefonYukle() async { final p = await SharedPreferences.getInstance(); return p.getString(_keyDukkanTelefon); }
  Future<void> dukkanTelefonKaydet(String tel) async { final p = await SharedPreferences.getInstance(); await p.setString(_keyDukkanTelefon, tel); }
  Future<String?> dukkanAdresYukle() async { final p = await SharedPreferences.getInstance(); return p.getString(_keyDukkanAdres); }
  Future<void> dukkanAdresKaydet(String adres) async { final p = await SharedPreferences.getInstance(); await p.setString(_keyDukkanAdres, adres); }
  Future<String?> temaYukle() async { final p = await SharedPreferences.getInstance(); return p.getString(_keyTema); }
  Future<void> temaKaydet(String mode) async { final p = await SharedPreferences.getInstance(); await p.setString(_keyTema, mode); }
  Future<String?> temaRengiYukle() async { final p = await SharedPreferences.getInstance(); return p.getString(_keyTemaRengi); }
  Future<void> temaRengiKaydet(String indeks) async { final p = await SharedPreferences.getInstance(); await p.setString(_keyTemaRengi, indeks); }
  Future<String?> silmeModuYukle() async { final p = await SharedPreferences.getInstance(); return p.getString(_keySilmeModu); }
  Future<void> silmeModuKaydet(String mode) async { final p = await SharedPreferences.getInstance(); await p.setString(_keySilmeModu, mode); }
  Future<String?> dilYukle() async { final p = await SharedPreferences.getInstance(); return p.getString(_keyDil); }
  Future<void> dilKaydet(String kod) async { final p = await SharedPreferences.getInstance(); await p.setString(_keyDil, kod); }

  Future<List<OlcuGrubu>> olcuGruplariYukle() async {
    final p = await SharedPreferences.getInstance();
    final json = p.getString(_keyOlcuGruplari);
    if (json != null && json.isNotEmpty) {
      try {
        final liste = jsonDecode(json) as List;
        return liste.map((j) { final m = j as Map<String, dynamic>; return OlcuGrubu(isim: m['isim'] as String, olculer: List<String>.from(m['olculer'] ?? [])); }).toList();
      } catch (_) {}
    }
    // Eski sürümden geçiş: tek liste -> "Genel" grubu (kullanıcının diline göre)
    final eski = p.getStringList(_keyOlcuSablonu);
    if (eski != null && eski.isNotEmpty) {
      final dil = p.getString(_keyDil) ?? 'tr';
      return [OlcuGrubu(isim: AppLocalizations.forLocale(Locale(dil)).general, olculer: eski)];
    }
    return [];
  }

  Future<void> olcuGruplariKaydet(List<OlcuGrubu> gruplar) async {
    final p = await SharedPreferences.getInstance();
    final json = gruplar.map((g) => {'isim': g.isim, 'olculer': g.olculer}).toList();
    await p.setString(_keyOlcuGruplari, jsonEncode(json));
  }
}
