import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../l10n/app_localizations.dart';
import '../models/kisi.dart';
import '../models/kiyafet.dart';
import 'foto_service.dart';
import 'istatistik_service.dart';
import 'settings_service.dart';

/// Ölçü listesini / klasörü paylaşma. Telefonun kendi paylaşma menüsü açılır:
/// Telegram, WhatsApp, SHAREit, Bluetooth vb. telefonda kurulu ne varsa orada görünür.
/// - Mesaj olarak: düz yazı (Telegram, WhatsApp...)
/// - Dosya olarak: .txt dosyası + fotoğraflar (Bluetooth, SHAREit gibi sadece dosya alan yollar)
class PaylasimService {
  static String _sayi(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();
  static String _tarih(DateTime d) => '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  /// Tek listenin yazısı. [degerler]: ekranda yazılmış ama henüz kaydedilmemiş değerler (ölçü adı -> yazı).
  static String kiyafetMetni(Kiyafet k, String kisiIsim, AppLocalizations l10n, {Map<String, String>? degerler}) {
    final b = StringBuffer();
    b.writeln(kisiIsim.isEmpty ? k.isim : '$kisiIsim - ${k.isim}');
    if (k.telefon.isNotEmpty) b.writeln('${l10n.phone}: ${k.telefon}');
    if (k.adres.isNotEmpty) b.writeln('${l10n.address}: ${k.adres}');
    if (k.teslimTarihi != null) b.writeln('${l10n.filterDate}: ${_tarih(k.teslimTarihi!)}');
    if (k.fiyat != null) b.writeln('${l10n.price}: ${IstatistikService.sayiBicimi(k.fiyat!)} ${l10n.currency}');
    if (k.teslimEdildi != null) b.writeln('${l10n.delivered}: ${_tarih(k.teslimEdildi!)}');

    String? deger(String olcuIsim) {
      if (degerler != null) {
        final t = degerler[olcuIsim];
        return (t == null || t.isEmpty) ? null : t;
      }
      final d = k.olculer[olcuIsim]?.deger;
      return d == null ? null : _sayi(d);
    }

    void grupYaz(String grupIsim, List<String> isimler) {
      final satirlar = <String>[];
      for (final o in isimler) {
        final d = deger(o);
        if (d != null) satirlar.add('$o: $d ${l10n.unitCm}');
      }
      if (satirlar.isEmpty) return;
      b.writeln();
      b.writeln('[$grupIsim]');
      for (final s in satirlar) { b.writeln(s); }
    }

    // Ekrandaki sıra: şablon grupları, bu listeye özel gruplar, geri kalanlar
    final goruldu = <String>{};
    for (final g in SettingsService.instance.olcuGruplari) {
      final ekler = k.ekGrupEslesmesi.entries.where((e) => e.value == g.isim).map((e) => e.key);
      final isimler = <String>{...g.olculer, ...ekler}.where((o) => k.olculer.containsKey(o)).toList();
      if (isimler.isEmpty) continue;
      grupYaz(g.isim, isimler);
      goruldu.addAll(isimler);
    }
    for (final g in k.ozelGruplar) {
      final isimler = g.olculer.where((o) => k.olculer.containsKey(o)).toList();
      grupYaz(g.isim, isimler);
      goruldu.addAll(isimler);
    }
    final diger = k.olculer.keys.where((o) => !goruldu.contains(o)).toList();
    if (diger.isNotEmpty) grupYaz(l10n.otherGroup, diger);

    return b.toString().trimRight();
  }

  /// Klasörün yazısı: içindeki tüm listeler alt alta
  static String kisiMetni(Kisi kisi, AppLocalizations l10n) {
    final parcalar = <String>[];
    for (final k in kisi.kiyafetler) {
      parcalar.add(kiyafetMetni(k, kisi.isim, l10n));
    }
    if (parcalar.isEmpty) return kisi.isim;
    return parcalar.join('\n\n--------------------\n\n');
  }

  static List<String?> kiyafetFotolari(Kiyafet k) => [k.fotograf, k.icFotograf];
  static List<String?> kisiFotolari(Kisi kisi) => [for (final k in kisi.kiyafetler) ...kiyafetFotolari(k)];

  static String _dosyaAdi(String ad) {
    final t = ad.trim().replaceAll(RegExp(r'[\\/:*?"<>|\s]+'), '_');
    return t.isEmpty ? 'olcu' : t;
  }

  /// Paylaşma menüsünü açar: "Mesaj olarak" veya "Dosya olarak" sorar, sonra telefonun paylaşma menüsünü gösterir.
  static Future<void> paylas(BuildContext context, {required String metin, required String ad, List<String?> fotolar = const []}) async {
    final l10n = AppLocalizations.of(context)!;
    final mesajci = ScaffoldMessenger.of(context);

    // Web (Chrome testi) dosya paylaşamaz: doğrudan yazı
    String? secim = 'metin';
    if (!kIsWeb) {
      secim = await showModalBottomSheet<String>(
        context: context,
        builder: (ctx) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Align(alignment: Alignment.centerLeft, child: Text(l10n.share, style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold))),
            ),
            ListTile(leading: const Icon(Icons.chat_outlined), title: Text(l10n.shareText), subtitle: Text(l10n.shareTextDesc), onTap: () => Navigator.pop(ctx, 'metin')),
            ListTile(leading: const Icon(Icons.attach_file), title: Text(l10n.shareFile), subtitle: Text(l10n.shareFileDesc), onTap: () => Navigator.pop(ctx, 'dosya')),
          ]),
        ),
      );
    }
    if (secim == null) return;

    try {
      if (secim == 'metin') {
        await Share.share(metin, subject: ad);
        return;
      }
      final tmp = await getTemporaryDirectory();
      final yol = '${tmp.path}/${_dosyaAdi(ad)}.txt';
      await File(yol).writeAsString(metin, flush: true);
      final dosyalar = <XFile>[XFile(yol, mimeType: 'text/plain', name: '${_dosyaAdi(ad)}.txt')];

      final klasor = FotoService.klasor;
      if (klasor != null) {
        final goruldu = <String>{};
        for (final f in fotolar) {
          if (f == null || !FotoService.dosyaMi(f) || !goruldu.add(f)) continue;
          final foto = File('${klasor.path}/${f.substring(2)}');
          if (await foto.exists()) dosyalar.add(XFile(foto.path));
        }
      }
      await Share.shareXFiles(dosyalar, subject: ad);
    } catch (_) {
      mesajci.showSnackBar(SnackBar(content: Text(l10n.backupFailed)));
    }
  }
}
