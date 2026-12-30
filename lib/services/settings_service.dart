import 'package:flutter/material.dart';
import '../models/olcu_grubu.dart';
import 'storage_service.dart';

class SettingsService extends ChangeNotifier {
  static final SettingsService instance = SettingsService._();
  SettingsService._();

  final _storage = StorageService();

  String _kullaniciAdi = '';
  String _kullaniciSoyadi = '';
  String _unvan = '';
  String? _profilFoto;
  String _dukkanAdi = '';
  String _dukkanTelefon = '';
  String _dukkanAdres = '';
  List<OlcuGrubu> _olcuGruplari = [];
  ThemeMode _themeMode = ThemeMode.system;
  int _temaRengi = 0;
  String _olcuSilmeModu = 'swipe';
  Locale _locale = const Locale('tr');
  int _yenilemeSayaci = 0;

  String get kullaniciAdi => _kullaniciAdi;
  String get kullaniciSoyadi => _kullaniciSoyadi;
  String get unvan => _unvan;
  String? get profilFoto => _profilFoto;
  /// Ad + soyad (soyad boşsa sadece ad)
  String get tamAd => [_kullaniciAdi, _kullaniciSoyadi].where((s) => s.isNotEmpty).join(' ');
  String get dukkanAdi => _dukkanAdi;
  String get dukkanTelefon => _dukkanTelefon;
  String get dukkanAdres => _dukkanAdres;
  List<OlcuGrubu> get olcuGruplari => List.unmodifiable(_olcuGruplari);
  ThemeMode get themeMode => _themeMode;
  int get temaRengi => _temaRengi;
  String get olcuSilmeModu => _olcuSilmeModu;
  Locale get locale => _locale;
  int get yenilemeSayaci => _yenilemeSayaci;

  List<String> get tumOlculer => _olcuGruplari.expand((g) => g.olculer).toList();
  bool get onboardingTamamlandi => tumOlculer.isNotEmpty;

  Future<void> yukle() async {
    _kullaniciAdi = await _storage.kullaniciAdiYukle() ?? '';
    _kullaniciSoyadi = await _storage.kullaniciSoyadiYukle() ?? '';
    _unvan = await _storage.unvanYukle() ?? '';
    _profilFoto = await _storage.profilFotoYukle();
    _dukkanAdi = await _storage.dukkanAdiYukle() ?? '';
    _dukkanTelefon = await _storage.dukkanTelefonYukle() ?? '';
    _dukkanAdres = await _storage.dukkanAdresYukle() ?? '';
    _olcuGruplari = await _storage.olcuGruplariYukle();
    _olcuSilmeModu = await _storage.silmeModuYukle() ?? 'swipe';
    final tema = await _storage.temaYukle();
    _themeMode = switch (tema) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    _temaRengi = int.tryParse(await _storage.temaRengiYukle() ?? '') ?? 0;
    final dil = await _storage.dilYukle();
    _locale = Locale(dil ?? 'tr');
    notifyListeners();
  }

  /// Yedek geri yüklendikten sonra tüm uygulamayı baştan kurdurur (ekranlar verileri yeniden okur).
  void geriYuklendiBildir() { _yenilemeSayaci++; notifyListeners(); }

  Future<void> kullaniciAdiKaydet(String isim) async { _kullaniciAdi = isim; await _storage.kullaniciAdiKaydet(isim); notifyListeners(); }
  Future<void> kullaniciSoyadiKaydet(String soyad) async { _kullaniciSoyadi = soyad; await _storage.kullaniciSoyadiKaydet(soyad); notifyListeners(); }
  Future<void> unvanKaydet(String unvan) async { _unvan = unvan; await _storage.unvanKaydet(unvan); notifyListeners(); }
  Future<void> profilFotoKaydet(String? foto) async { _profilFoto = foto; await _storage.profilFotoKaydet(foto); notifyListeners(); }
  Future<void> dukkanAdiKaydet(String isim) async { _dukkanAdi = isim; await _storage.dukkanAdiKaydet(isim); notifyListeners(); }
  Future<void> dukkanTelefonKaydet(String tel) async { _dukkanTelefon = tel; await _storage.dukkanTelefonKaydet(tel); notifyListeners(); }
  Future<void> dukkanAdresKaydet(String adres) async { _dukkanAdres = adres; await _storage.dukkanAdresKaydet(adres); notifyListeners(); }
  Future<void> olcuGruplariKaydet(List<OlcuGrubu> gruplar) async { _olcuGruplari = gruplar.map((g) => g.kopya()).toList(); await _storage.olcuGruplariKaydet(_olcuGruplari); notifyListeners(); }
  Future<void> temaKaydet(ThemeMode mode) async { _themeMode = mode; await _storage.temaKaydet(mode.name); notifyListeners(); }
  Future<void> temaRengiKaydet(int indeks) async { _temaRengi = indeks; await _storage.temaRengiKaydet('$indeks'); notifyListeners(); }
  Future<void> olcuSilmeModuKaydet(String mode) async { _olcuSilmeModu = mode; await _storage.silmeModuKaydet(mode); notifyListeners(); }
  Future<void> dilKaydet(String kod) async { _locale = Locale(kod); await _storage.dilKaydet(kod); notifyListeners(); }
}