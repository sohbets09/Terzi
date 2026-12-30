
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'foto_service.dart';
import 'settings_service.dart';
import 'web_indir_stub.dart' if (dart.library.js_interop) 'web_indir_web.dart';

/// Hazırlanan yedek dosyası: web'de bayt olarak, mobilde geçici dosya yolu olarak.
class YedekDosyasi {
  final String ad;
  final Uint8List? bytes;
  final String? yol;
  YedekDosyasi({required this.ad, this.bytes, this.yol});
}

/// Yedek dosyası (.terzi) biçimi:
///   "TERZIBK1" (8 bayt) + JSON uzunluğu (4 bayt) + JSON + fotoğraf baytları (JSON'daki sırayla)
/// JSON içinde tüm kayıtlar ve fotoğraf listesi bulunur.
class YedekService {
  static const _imza = 'TERZIBK1';
  static const _surum = 1;

  static const _metinAnahtarlari = [
    'kisiler', 'kullanici_adi', 'kullanici_soyadi', 'unvan', 'profil_foto', 'dukkan_adi', 'dukkan_telefon',
    'dukkan_adres', 'tema', 'tema_rengi', 'olcu_silme_modu', 'olcu_gruplari', 'dil_kodu',
  ];
  static const _listeAnahtarlari = ['olcu_sablonu', 'galeri_fotograflar'];

  static String _tarih() {
    final d = DateTime.now();
    String iki(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${iki(d.month)}-${iki(d.day)}';
  }

  /// Yedek dosyasını hazırlar.
  static Future<YedekDosyasi> hazirla() async {
    final p = await SharedPreferences.getInstance();

    final metinler = <String, String>{};
    for (final k in _metinAnahtarlari) { final v = p.getString(k); if (v != null) metinler[k] = v; }
    final listeler = <String, List<String>>{};
    for (final k in _listeAnahtarlari) { final v = p.getStringList(k); if (v != null) listeler[k] = v; }

    // Kayıtlarda geçen fotoğraf dosyalarını topla
    final dosyaAdlari = <String>{};
    void topla(dynamic r) { if (r is String && r.startsWith('f:')) dosyaAdlari.add(r.substring(2)); }
    topla(metinler['profil_foto']);
    for (final g in listeler['galeri_fotograflar'] ?? const <String>[]) { topla(g); }
    final kisilerJson = metinler['kisiler'];
    if (kisilerJson != null) {
      try {
        for (final k in jsonDecode(kisilerJson) as List) {
          topla(k['fotograf']);
          for (final y in (k['kiyafetler'] as List? ?? [])) { topla(y['fotograf']); topla(y['icFotograf']); }
        }
      } catch (_) {}
    }

    // Var olan dosyaların boyutlarını öğren
    final klasor = FotoService.klasor;
    final fotolar = <Map<String, dynamic>>[];
    final dosyalar = <File>[];
    if (klasor != null) {
      for (final ad in dosyaAdlari) {
        final f = File('${klasor.path}/$ad');
        if (await f.exists()) {
          fotolar.add({'ad': ad, 'boyut': await f.length()});
          dosyalar.add(f);
        }
      }
    }

    final meta = {'surum': _surum, 'tarih': DateTime.now().toIso8601String(), 'metinler': metinler, 'listeler': listeler, 'fotolar': fotolar};
    final metaBayt = utf8.encode(jsonEncode(meta));

    final bb = BytesBuilder(copy: false);
    bb.add(utf8.encode(_imza));
    final uzunluk = ByteData(4)..setUint32(0, metaBayt.length);
    bb.add(uzunluk.buffer.asUint8List());
    bb.add(metaBayt);
    for (final f in dosyalar) { bb.add(await f.readAsBytes()); }
    final bytes = bb.takeBytes();

    final ad = 'terzi_yedek_${_tarih()}.terzi';
    if (kIsWeb) return YedekDosyasi(ad: ad, bytes: bytes);

    final tmp = await getTemporaryDirectory();
    final dosya = File('${tmp.path}/$ad');
    await dosya.writeAsBytes(bytes, flush: true);
    return YedekDosyasi(ad: ad, yol: dosya.path);
  }

  /// Web'de dosyayı indirir, telefonda paylaşım penceresini açar.
  static Future<void> paylas(YedekDosyasi d, String konu) async {
    if (kIsWeb) {
      webIndir(d.bytes!, d.ad);
      return;
    }
    await Share.shareXFiles([XFile(d.yol!, name: d.ad, mimeType: 'application/octet-stream')], subject: konu);
  }

  /// Kullanıcıya yedek dosyası seçtirir; iptal edilirse null.
  static Future<Uint8List?> dosyaSec() async {
    final r = await FilePicker.platform.pickFiles(type: FileType.any, withData: true);
    if (r == null || r.files.isEmpty) return null;
    final f = r.files.single;
    if (f.bytes != null) return f.bytes;
    if (!kIsWeb && f.path != null) return await File(f.path!).readAsBytes();
    return null;
  }

  /// Yedeği geri yükler: mevcut TÜM veri silinir, yedektekiler yazılır.
  /// Dosya geçersizse FormatException fırlatır (hiçbir şey silinmeden).
  static Future<void> geriYukle(Uint8List data) async {
    final imzaBayt = utf8.encode(_imza);
    if (data.length < imzaBayt.length + 4) throw const FormatException('kisa');
    for (var i = 0; i < imzaBayt.length; i++) {
      if (data[i] != imzaBayt[i]) throw const FormatException('imza');
    }
    final bd = ByteData.sublistView(data);
    final metaUzunluk = bd.getUint32(imzaBayt.length);
    var offset = imzaBayt.length + 4;
    if (offset + metaUzunluk > data.length) throw const FormatException('meta');

    final Map<String, dynamic> meta;
    try {
      meta = jsonDecode(utf8.decode(Uint8List.sublistView(data, offset, offset + metaUzunluk))) as Map<String, dynamic>;
    } catch (_) {
      throw const FormatException('json');
    }
    offset += metaUzunluk;
    if ((meta['surum'] as int? ?? 0) > _surum) throw const FormatException('surum');

    final fotolar = (meta['fotolar'] as List? ?? []).cast<Map<String, dynamic>>();
    var toplam = 0;
    for (final f in fotolar) { toplam += f['boyut'] as int; }
    if (offset + toplam > data.length) throw const FormatException('foto');

    // --- Doğrulama bitti, artık yazabiliriz ---

    // 1) Fotoğraflar
    final klasor = FotoService.klasor;
    if (klasor != null) {
      for (final e in klasor.listSync()) { try { e.deleteSync(recursive: true); } catch (_) {} }
    }
    for (final f in fotolar) {
      final boyut = f['boyut'] as int;
      if (klasor != null) {
        final ad = (f['ad'] as String).split('/').last; // güvenlik: klasör dışına yazmasın
        await File('${klasor.path}/$ad').writeAsBytes(Uint8List.sublistView(data, offset, offset + boyut), flush: true);
      }
      offset += boyut;
    }

    // 2) Kayıtlar
    final p = await SharedPreferences.getInstance();
    for (final k in _metinAnahtarlari) { await p.remove(k); }
    for (final k in _listeAnahtarlari) { await p.remove(k); }
    final metinler = (meta['metinler'] as Map? ?? {}).cast<String, dynamic>();
    for (final e in metinler.entries) {
      if (_metinAnahtarlari.contains(e.key) && e.value is String) await p.setString(e.key, e.value as String);
    }
    final listeler = (meta['listeler'] as Map? ?? {}).cast<String, dynamic>();
    for (final e in listeler.entries) {
      if (_listeAnahtarlari.contains(e.key) && e.value is List) await p.setStringList(e.key, List<String>.from(e.value as List));
    }

    // 3) Ayarları belleğe yeniden yükle (ekranı yenilemek çağıran tarafın işi: geriYuklendiBildir)
    await SettingsService.instance.yukle();
  }
}
