import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/kisi.dart';
import '../models/kiyafet.dart';
import 'storage_service.dart';
 
/// Fotoğraf saklama:
/// - Android/iOS: fotoğraflar uygulama klasöründe dosya olarak tutulur, kayıtta "f:dosyaadi.jpg" yazar.
/// - Web (Chrome testi): dosya sistemi yok, eskisi gibi base64 metin olarak tutulur.
/// Kayıttaki değer "f:" ile başlıyorsa dosya, değilse base64'tür (eski veriler de çalışmaya devam eder).
class FotoService {
  static const _onek = 'f:';
  static Directory? _dir;
  static int _sayac = 0;
 
  static Directory? get klasor => _dir;
  static bool get dosyaModu => !kIsWeb && _dir != null;
  static bool dosyaMi(String? ref) => ref != null && ref.startsWith(_onek);
 
  static Future<void> init() async {
    if (kIsWeb) return;
    try {
      final base = await getApplicationDocumentsDirectory();
      final d = Directory('${base.path}/fotolar');
      if (!await d.exists()) await d.create(recursive: true);
      _dir = d;
    } catch (_) {
      _dir = null;
    }
  }
 
  /// Fotoğraf baytlarını kaydeder, kayda yazılacak değeri döndürür.
  static Future<String> kaydet(Uint8List bytes) async {
    if (!dosyaModu) return base64Encode(bytes);
    final ad = '${DateTime.now().microsecondsSinceEpoch}_${_sayac++}.jpg';
    await File('${_dir!.path}/$ad').writeAsBytes(bytes, flush: true);
    return '$_onek$ad';
  }
 
  /// Ekranda göstermek için ImageProvider. Fotoğraf yoksa/bulunamazsa null.
  static ImageProvider? provider(String? ref) {
    if (ref == null || ref.isEmpty) return null;
    if (ref.startsWith(_onek)) {
      final d = _dir;
      if (d == null) return null;
      final f = File('${d.path}/${ref.substring(_onek.length)}');
      return f.existsSync() ? FileImage(f) : null;
    }
    try {
      return MemoryImage(base64Decode(ref));
    } catch (_) {
      return null;
    }
  }
 
  static Future<void> sil(String? ref) async {
    if (!dosyaModu || ref == null || !ref.startsWith(_onek)) return;
    try {
      final f = File('${_dir!.path}/${ref.substring(_onek.length)}');
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }
 
  static Future<void> silKiyafet(Kiyafet k) async {
    await sil(k.fotograf);
    await sil(k.icFotograf);
  }
 
  static Future<void> silKisi(Kisi k) async {
    await sil(k.fotograf);
    for (final y in k.kiyafetler) { await silKiyafet(y); }
  }
 
  /// Uygulama açılışında: eski base64 fotoğrafları dosyaya taşır.
  /// Önce dosyalar yazılır, sonra kayıt güncellenir; yarıda kesilirse veri kaybolmaz.
  static Future<void> eskiFotolariTasi() async {
    if (!dosyaModu) return;
    try {
      var degisti = false;
      Future<String?> donustur(String? ref) async {
        if (ref == null || ref.isEmpty || ref.startsWith(_onek)) return ref;
        try {
          final yeni = await kaydet(base64Decode(ref));
          degisti = true;
          return yeni;
        } catch (_) {
          return ref;
        }
      }
 
      // Klasör ve liste fotoğrafları
      final storage = StorageService();
      final kisiler = await storage.kisileriYukle();
      for (final k in kisiler) {
        k.fotograf = await donustur(k.fotograf);
        for (final y in k.kiyafetler) {
          y.fotograf = await donustur(y.fotograf);
          y.icFotograf = await donustur(y.icFotograf);
        }
      }
      if (degisti && kisiler.isNotEmpty) await storage.kisileriKaydet(kisiler);
 
      final p = await SharedPreferences.getInstance();
 
      // Galeri
      final galeri = p.getStringList('galeri_fotograflar');
      if (galeri != null && galeri.any((e) => !e.startsWith(_onek))) {
        final yeniListe = <String>[];
        for (final e in galeri) { yeniListe.add(await donustur(e) ?? e); }
        await p.setStringList('galeri_fotograflar', yeniListe);
      }
 
      // Profil fotoğrafı
      final profil = p.getString('profil_foto');
      if (profil != null && !profil.startsWith(_onek)) {
        final yeni = await donustur(profil);
        if (yeni != null) await p.setString('profil_foto', yeni);
      }
    } catch (_) {}
  }
}