

import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/olcu_grubu.dart';
import '../services/foto_service.dart';
import '../services/settings_service.dart';
import '../widgets/dil_secici.dart';
import '../widgets/foto_secici.dart';
import '../widgets/olcu_sablonu_editoru.dart';

class OnboardingEkrani extends StatefulWidget {
  const OnboardingEkrani({super.key});
  @override State<OnboardingEkrani> createState() => _OnboardingEkraniState();
}

class _OnboardingEkraniState extends State<OnboardingEkrani> {
  List<OlcuGrubu> _gruplar = [];
  final _adController = TextEditingController();
  final _soyadController = TextEditingController();
  String? _foto;
  String? _adHata;

  @override
  void dispose() { _adController.dispose(); _soyadController.dispose(); super.dispose(); }

  Future<void> _fotoSec() async {
    final foto = await fotoSec(context, genislik: 500, sekil: FotoSekli.daire);
    if (foto != null && mounted) {
      final eski = _foto;
      setState(() => _foto = foto);
      await FotoService.sil(eski);
    }
  }

  Future<void> _kaydetVeBasla(AppLocalizations l10n) async {
    final ad = _adController.text.trim();
    if (ad.isEmpty) { setState(() => _adHata = l10n.nameEmpty); return; }
    final tumOlculer = _gruplar.expand((g) => g.olculer).length;
    if (tumOlculer == 0) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.noMeasurements))); return; }

    final settings = SettingsService.instance;
    // Profil bilgileri profile gider; ölçü grupları en son kaydedilir (ekran ondan sonra değişir)
    await settings.kullaniciAdiKaydet(ad);
    await settings.kullaniciSoyadiKaydet(_soyadController.text.trim());
    if (_foto != null) await settings.profilFotoKaydet(_foto);
    await settings.olcuGruplariKaydet(_gruplar);
  }

  Widget _fotoAlani(ColorScheme colorScheme) {
    final p = FotoService.provider(_foto);
    return Center(
      child: GestureDetector(
        onTap: _fotoSec,
        child: Stack(
          children: [
            CircleAvatar(
              radius: 60, backgroundColor: colorScheme.primaryContainer,
              backgroundImage: p,
              child: p == null ? Icon(Icons.photo_camera, size: 48, color: colorScheme.onPrimaryContainer) : null,
            ),
            Positioned(right: 0, bottom: 0, child: CircleAvatar(radius: 16, backgroundColor: colorScheme.primary, child: Icon(Icons.photo_camera, size: 16, color: colorScheme.onPrimary))),
          ],
        ),
      ),
    );
  }

  Widget _alan({required TextEditingController controller, required String hint, String? hata, ValueChanged<String>? onChanged, TextInputAction action = TextInputAction.next}) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: TextField(
          controller: controller, textAlign: TextAlign.center, textCapitalization: TextCapitalization.words, textInputAction: action, onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint, errorText: hata, isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(28)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Üst bölüm: ortada başlık, sağ üst köşede küçük dil seçici (her yerde aynı boyut)
                      Stack(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(height: 20),
                              Icon(Icons.straighten, size: 64, color: colorScheme.primary),
                              const SizedBox(height: 24),
                              Text(l10n.welcome, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                              const SizedBox(height: 4),
                              Text(l10n.welcomeSubtitle, style: Theme.of(context).textTheme.bodyLarge, textAlign: TextAlign.center),
                            ],
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: DilSecici(
                              secili: SettingsService.instance.locale.languageCode,
                              onSecildi: (kod) => SettingsService.instance.dilKaydet(kod),
                              adGoster: false,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _fotoAlani(colorScheme),
                      const SizedBox(height: 8),
                      Text(l10n.profilePhotoOptional, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      _alan(controller: _adController, hint: l10n.firstNameHint, hata: _adHata, onChanged: (_) { if (_adHata != null) setState(() => _adHata = null); }),
                      const SizedBox(height: 12),
                      _alan(controller: _soyadController, hint: l10n.lastNameHint, action: TextInputAction.done),
                      const SizedBox(height: 16),
                      OlcuSablonuEditoru(shrinkWrap: true, baslangicGruplari: const [], onDegisti: (liste) => _gruplar = liste),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(onPressed: () => _kaydetVeBasla(l10n), style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)), child: Text(l10n.saveAndStart)),
            ],
          ),
        ),
      ),
    );
  }
}
