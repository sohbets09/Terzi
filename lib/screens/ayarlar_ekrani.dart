import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/olcu_grubu.dart';
import '../services/settings_service.dart';
import '../services/tema_paleti.dart';
import '../services/yedek_service.dart';
import '../widgets/dil_secici.dart';
import '../widgets/olcu_sablonu_editoru.dart';
import '../widgets/terzi_app_bar.dart';
import 'hakkinda_ekrani.dart';

class AyarlarEkrani extends StatelessWidget {
  const AyarlarEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = SettingsService.instance;
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return Scaffold(
          appBar: TerziAppBar(title: Text(l10n.settings)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              // ---- Dil (her yerde aynı küçük boyut) ----
              _bolum(cs, ikon: Icons.language, baslik: l10n.language, child: Center(
                child: DilSecici(
                  secili: settings.locale.languageCode,
                  onSecildi: (kod) => settings.dilKaydet(kod),
                ),
              )),

              // ---- Tema rengi (5 gradyan) ----
              _bolum(cs, ikon: Icons.color_lens_outlined, baslik: l10n.themeColor, child: Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [for (var i = 0; i < TemaPaleti.hepsi.length; i++) _renkSecimi(cs, settings, i)],
              )),

              // ---- Ölçü şablonu ----
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: _ikonKutusu(cs, Icons.straighten),
                  title: Text(l10n.measurementsTemplate, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${settings.olcuGruplari.length} ${l10n.folders}, ${settings.tumOlculer.length} ${l10n.measurements}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OlcuSablonuEkrani())),
                ),
              ),

              // ---- Ölçü silme şekli ----
              _bolum(cs, ikon: Icons.delete_outline, baslik: l10n.deleteMeasurement, child: Column(
                children: [
                  RadioListTile<String>(contentPadding: EdgeInsets.zero, title: Text(l10n.swipe), value: 'swipe', groupValue: settings.olcuSilmeModu, onChanged: (v) => settings.olcuSilmeModuKaydet(v!)),
                  RadioListTile<String>(contentPadding: EdgeInsets.zero, title: Text(l10n.button), value: 'buton', groupValue: settings.olcuSilmeModu, onChanged: (v) => settings.olcuSilmeModuKaydet(v!)),
                  RadioListTile<String>(contentPadding: EdgeInsets.zero, title: Text(l10n.both), value: 'ikisi', groupValue: settings.olcuSilmeModu, onChanged: (v) => settings.olcuSilmeModuKaydet(v!)),
                ],
              )),

              // ---- Tema (açık / koyu / sistem) ----
              _bolum(cs, ikon: Icons.brightness_6_outlined, baslik: l10n.theme, child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _temaSecimi(settings, ThemeMode.light, Icons.light_mode, l10n.light),
                  _temaSecimi(settings, ThemeMode.dark, Icons.dark_mode, l10n.dark),
                  _temaSecimi(settings, ThemeMode.system, Icons.brightness_auto, l10n.system),
                ],
              )),

              // ---- Yedekleme ----
              _bolum(cs, ikon: Icons.backup_outlined, baslik: l10n.backup, child: Column(
                children: [
                  ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.ios_share), title: Text(l10n.backupCreate), subtitle: Text(l10n.backupCreateDesc), onTap: () => _yedekOlustur(context, l10n)),
                  const Divider(height: 1),
                  ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.restore), title: Text(l10n.backupRestore), subtitle: Text(l10n.backupRestoreDesc), onTap: () => _geriYukle(context, l10n)),
                ],
              )),

              // ---- Uygulama hakkında (en altta) ----
              Card(
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: _ikonKutusu(cs, Icons.info_outline),
                  title: Text(l10n.aboutApp, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${l10n.version} $uygulamaSurumu'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HakkindaEkrani())),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _ikonKutusu(ColorScheme cs, IconData ikon) {
    return Container(
      width: 38, height: 38,
      decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(12)),
      child: Icon(ikon, size: 22, color: cs.onPrimaryContainer),
    );
  }

  /// Başlıklı, yuvarlak köşeli kart
  Widget _bolum(ColorScheme cs, {required IconData ikon, required String baslik, required Widget child}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              _ikonKutusu(cs, ikon),
              const SizedBox(width: 12),
              Expanded(child: Text(baslik, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
            ]),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }

  /// Gradyanlı yuvarlak renk örneği; seçiliyse işaretli
  Widget _renkSecimi(ColorScheme cs, SettingsService settings, int i) {
    final p = TemaPaleti.hepsi[i];
    final secili = settings.temaRengi == i;
    return GestureDetector(
      onTap: () => settings.temaRengiKaydet(i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(colors: [p.koyu, p.acik], begin: Alignment.topLeft, end: Alignment.bottomRight),
          border: Border.all(color: secili ? cs.onSurface : Colors.transparent, width: 3),
          boxShadow: secili ? [BoxShadow(color: p.acik.withValues(alpha: 0.6), blurRadius: 10, spreadRadius: 1)] : null,
        ),
        child: secili ? const Icon(Icons.check, color: Colors.white) : null,
      ),
    );
  }

  Widget _temaSecimi(SettingsService settings, ThemeMode mod, IconData ikon, String yazi) {
    return ChoiceChip(
      avatar: Icon(ikon, size: 18),
      label: Text(yazi),
      selected: settings.themeMode == mod,
      onSelected: (_) => settings.temaKaydet(mod),
    );
  }

  // ---------- Yedekleme ----------
  void _bekle(BuildContext context, AppLocalizations l10n) {
    showDialog<void>(
      context: context, barrierDismissible: false,
      builder: (_) => PopScope(canPop: false, child: AlertDialog(content: Row(children: [const CircularProgressIndicator(), const SizedBox(width: 20), Expanded(child: Text(l10n.preparing))]))),
    );
  }

  Future<void> _yedekOlustur(BuildContext context, AppLocalizations l10n) async {
    final messenger = ScaffoldMessenger.of(context);
    var kapandi = false;
    void kapat() {
      if (!kapandi && context.mounted) {
        kapandi = true;
        Navigator.of(context, rootNavigator: true).pop();
      }
    }

    _bekle(context, l10n);
    try {
      final dosya = await YedekService.hazirla();
      kapat();
      await YedekService.paylas(dosya, l10n.appName); // web: indirir, telefon: paylaşım penceresi
    } catch (_) {
      kapat();
      messenger.showSnackBar(SnackBar(content: Text(l10n.backupFailed)));
    }
  }

  Future<void> _geriYukle(BuildContext context, AppLocalizations l10n) async {
    final messenger = ScaffoldMessenger.of(context);
    final onay = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: Text(l10n.restoreConfirmTitle), content: Text(l10n.restoreConfirmDesc),
      actions: [ TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)), FilledButton(style: FilledButton.styleFrom(backgroundColor: Colors.red), onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.backupRestore)) ],
    ));
    if (onay != true || !context.mounted) return;

    Uint8List? bytes;
    try { bytes = await YedekService.dosyaSec(); } catch (_) { messenger.showSnackBar(SnackBar(content: Text(l10n.backupFailed))); return; }
    if (bytes == null || !context.mounted) return;

    _bekle(context, l10n);
    var ok = false; var gecersiz = false;
    try { await YedekService.geriYukle(bytes); ok = true; } on FormatException { gecersiz = true; } catch (_) {}
    if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
    if (!ok) { messenger.showSnackBar(SnackBar(content: Text(gecersiz ? l10n.restoreInvalid : l10n.backupFailed))); return; }

    if (context.mounted) {
      await showDialog<void>(context: context, builder: (ctx) => AlertDialog(
        title: Text(l10n.restoreDone),
        actions: [ FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.close)) ],
      ));
    }
    SettingsService.instance.geriYuklendiBildir(); // tüm ekranlar yeni verilerle baştan kurulur
  }
}

class OlcuSablonuEkrani extends StatefulWidget {
  const OlcuSablonuEkrani({super.key});
  @override State<OlcuSablonuEkrani> createState() => _OlcuSablonuEkraniState();
}

class _OlcuSablonuEkraniState extends State<OlcuSablonuEkrani> {
  late List<OlcuGrubu> _gruplar;
  @override void initState() { super.initState(); _gruplar = SettingsService.instance.olcuGruplari.map((g) => g.kopya()).toList(); }

  void _kaydet(AppLocalizations l10n) {
    final tum = _gruplar.expand((g) => g.olculer).length;
    if (tum == 0) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.noMeasurements))); return; }
    SettingsService.instance.olcuGruplariKaydet(_gruplar); Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: TerziAppBar(title: Text(l10n.measurementsTemplate), actions: [ TextButton(onPressed: () => _kaydet(l10n), child: Text(l10n.save, style: const TextStyle(color: Colors.white))) ]),
      body: Padding(padding: const EdgeInsets.all(16), child: OlcuSablonuEditoru(baslangicGruplari: _gruplar, onDegisti: (liste) => _gruplar = liste)),
    );
  }
}