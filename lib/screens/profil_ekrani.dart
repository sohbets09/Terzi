

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../services/foto_service.dart';
import '../services/istatistik_service.dart';
import '../services/settings_service.dart';
import '../services/storage_service.dart';
import '../services/tema_paleti.dart';
import '../widgets/ay_grafigi.dart';
import '../widgets/foto_secici.dart';
import 'ayarlar_ekrani.dart';

class ProfilEkrani extends StatefulWidget {
  /// Profil sekmesine her geçişte artar; değişince istatistikler yeniden hesaplanır.
  final int yenilemeSayaci;
  const ProfilEkrani({super.key, this.yenilemeSayaci = 0});
  @override State<ProfilEkrani> createState() => _ProfilEkraniState();
}

class _ProfilEkraniState extends State<ProfilEkrani> {
  final _storage = StorageService();
  IstatistikVerisi _veri = IstatistikVerisi.bos();
  late int _secilenAy;   // ay anahtarı (yıl*12 + ay-1)
  late int _pencereSonu; // grafikte görünen 6 ayın sonuncusu
  String _grafikTuru = 'gelir'; // gelir | alinan | teslim

  @override
  void initState() {
    super.initState();
    final simdi = IstatistikService.ayAnahtari(DateTime.now());
    _secilenAy = simdi;
    _pencereSonu = simdi;
    _yukle();
  }

  @override
  void didUpdateWidget(ProfilEkrani old) {
    super.didUpdateWidget(old);
    if (old.yenilemeSayaci != widget.yenilemeSayaci) _yukle();
  }

  Future<void> _yukle() async {
    final kisiler = await _storage.kisileriYukle();
    if (!mounted) return;
    final veri = IstatistikService.hesapla(kisiler);
    setState(() {
      _veri = veri;
      final (minAy, maxAy) = _sinirlar();
      _secilenAy = _secilenAy.clamp(minAy, maxAy).toInt();
      _ayiGorunurYap();
    });
  }

  /// Ay seçici sınırları: en eski veri ayından (veya 2 yıl öncesinden) 12 ay sonrasına kadar gezilebilir.
  /// Veri olmayan aylar boş (0) görünür. Hiçbir şey sıfırlanmaz; her ayın verisi kendi ayında durur.
  (int, int) _sinirlar() {
    final simdi = IstatistikService.ayAnahtari(DateTime.now());
    final minAy = math.min(_veri.enEskiAy ?? simdi, simdi - 24);
    final maxAy = math.max(_veri.enYeniAy ?? simdi, simdi + 12);
    return (minAy, maxAy);
  }

  void _ayiGorunurYap() {
    if (_secilenAy > _pencereSonu) {
      _pencereSonu = _secilenAy;
    } else if (_secilenAy < _pencereSonu - 5) {
      _pencereSonu = _secilenAy + 5;
    }
  }

  void _sec(int ay) => setState(() { _secilenAy = ay; _ayiGorunurYap(); });

  String _ayYazisi(AppLocalizations l10n, int anahtar) => '${l10n.monthName(IstatistikService.ayOf(anahtar))} ${IstatistikService.yilOf(anahtar)}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = SettingsService.instance;
    final cs = Theme.of(context).colorScheme;
    final renkler = TemaRenkleri.of(context);

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            // Bu ekranda alt şerit kendi yuvarlak şeridini çiziyor; çubuğun kendisi düz kalır.
            // Toplam yükseklik (60 + 70) diğer ekranlardaki TerziAppBar ile aynı.
            shape: const RoundedRectangleBorder(),
            flexibleSpace: Container(decoration: BoxDecoration(gradient: renkler.gradyan)),
            title: Text(l10n.myProfile),
            actions: [IconButton(icon: const Icon(Icons.settings), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AyarlarEkrani())))],
          ),
          body: ListView(
            padding: EdgeInsets.zero,
            children: [
              // Üst renkli şerit + üstüne binen profil kartı
              Stack(
                children: [
                  Positioned(
                    top: 0, left: 0, right: 0, height: 70,
                    child: Container(decoration: BoxDecoration(gradient: renkler.gradyan, borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)))),
                  ),
                  Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: _profilKarti(context, l10n, settings, cs)),
                ],
              ),
              const SizedBox(height: 16),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: _istatistikKarti(l10n, cs)),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  // ---------- Profil kartı ----------
  Widget _profilKarti(BuildContext context, AppLocalizations l10n, SettingsService s, ColorScheme cs) {
    final foto = FotoService.provider(s.profilFoto);
    final altBaslik = [s.unvan, s.dukkanAdi].where((e) => e.isNotEmpty).join(' - ');
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _profilDuzenle(context, l10n),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () async {
                  final yeni = await fotoSec(context, genislik: 500, sekil: FotoSekli.daire);
                  if (yeni != null) {
                    final eski = s.profilFoto;
                    await s.profilFotoKaydet(yeni);
                    await FotoService.sil(eski);
                  }
                },
                child: Stack(children: [
                  CircleAvatar(radius: 44, backgroundColor: cs.primaryContainer, backgroundImage: foto, child: foto == null ? Icon(Icons.person, size: 52, color: cs.onPrimaryContainer) : null),
                  Positioned(right: 0, bottom: 0, child: CircleAvatar(radius: 14, backgroundColor: cs.primary, child: Icon(Icons.photo_camera, size: 14, color: cs.onPrimary))),
                ]),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.tamAd.isEmpty ? l10n.notSpecified : s.tamAd, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(altBaslik.isEmpty ? l10n.unvanHint : altBaslik, style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 8),
                    Row(children: [
                      Icon(Icons.phone, size: 16, color: cs.primary),
                      const SizedBox(width: 6),
                      Expanded(child: Text(s.dukkanTelefon.isEmpty ? l10n.notSpecified : s.dukkanTelefon, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis)),
                    ]),
                    const SizedBox(height: 4),
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Icon(Icons.location_on, size: 16, color: cs.primary),
                      const SizedBox(width: 6),
                      Expanded(child: Text(s.dukkanAdres.isEmpty ? l10n.notSpecified : s.dukkanAdres, style: const TextStyle(fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis)),
                    ]),
                  ],
                ),
              ),
              Icon(Icons.edit, size: 18, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _profilDuzenle(BuildContext context, AppLocalizations l10n) async {
    final s = SettingsService.instance;
    final ad = TextEditingController(text: s.kullaniciAdi);
    final soyad = TextEditingController(text: s.kullaniciSoyadi);
    final unvan = TextEditingController(text: s.unvan);
    final dukkan = TextEditingController(text: s.dukkanAdi);
    final tel = TextEditingController(text: s.dukkanTelefon);
    final adres = TextEditingController(text: s.dukkanAdres);

    InputDecoration dekor(String etiket, {String? ipucu}) => InputDecoration(labelText: etiket, hintText: ipucu, border: const OutlineInputBorder(), isDense: true);

    final kaydet = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.editProfile, style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextField(controller: ad, textCapitalization: TextCapitalization.words, decoration: dekor(l10n.personName)),
                const SizedBox(height: 12),
                TextField(controller: soyad, textCapitalization: TextCapitalization.words, decoration: dekor(l10n.lastName)),
                const SizedBox(height: 12),
                TextField(controller: unvan, textCapitalization: TextCapitalization.words, decoration: dekor(l10n.unvan, ipucu: l10n.unvanHint)),
                const SizedBox(height: 12),
                TextField(controller: dukkan, textCapitalization: TextCapitalization.words, decoration: dekor(l10n.shopName)),
                const SizedBox(height: 12),
                TextField(controller: tel, keyboardType: TextInputType.phone, decoration: dekor(l10n.shopPhone)),
                const SizedBox(height: 12),
                TextField(controller: adres, maxLines: 2, textCapitalization: TextCapitalization.sentences, decoration: dekor(l10n.shopAddress)),
                const SizedBox(height: 16),
                FilledButton(onPressed: () => Navigator.pop(ctx, true), style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)), child: Text(l10n.save)),
              ],
            ),
          ),
        ),
      ),
    );

    if (kaydet == true) {
      if (ad.text.trim().isNotEmpty) await s.kullaniciAdiKaydet(ad.text.trim());
      await s.kullaniciSoyadiKaydet(soyad.text.trim());
      await s.unvanKaydet(unvan.text.trim());
      await s.dukkanAdiKaydet(dukkan.text.trim());
      await s.dukkanTelefonKaydet(tel.text.trim());
      await s.dukkanAdresKaydet(adres.text.trim());
    }
  }

  // ---------- İstatistik kartı: ay seçici + 4 gösterge + grafik ----------
  Widget _istatistikKarti(AppLocalizations l10n, ColorScheme cs) {
    final (minAy, maxAy) = _sinirlar();
    final ay = _veri.ay(_secilenAy);
    final onceki = _veri.ay(_secilenAy - 1);
    final oncekiAyAdi = l10n.monthName(IstatistikService.ayOf(_secilenAy - 1));

    // 4. gösterge: geçen aya göre kazanç değişimi (yüzde)
    final Color yesil = Colors.green.shade700;
    final Color kirmizi = Colors.red.shade700;
    Widget yuzdeDeger;
    String yuzdeAciklama;
    if (onceki.tutar > 0) {
      final fark = ay.tutar - onceki.tutar;
      final yuzde = (fark / onceki.tutar * 100).round();
      final renk = yuzde >= 0 ? yesil : kirmizi;
      yuzdeDeger = Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(yuzde >= 0 ? Icons.arrow_upward : Icons.arrow_downward, size: 22, color: renk),
        Text('${yuzde >= 0 ? '+' : '-'}${l10n.percentText(yuzde.abs())}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: renk)),
      ]);
      yuzdeAciklama = '${fark >= 0 ? '+' : '-'}${IstatistikService.sayiBicimi(fark.abs())} ${l10n.currency} · ${l10n.vsMonthFor(oncekiAyAdi)}';
    } else if (ay.tutar > 0) {
      yuzdeDeger = Text('—', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: cs.onPrimaryContainer));
      yuzdeAciklama = l10n.noPrevData;
    } else {
      yuzdeDeger = Text(l10n.percentText(0), style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: cs.onPrimaryContainer));
      yuzdeAciklama = l10n.growthDesc;
    }

    // Grafik verisi
    final anahtarlar = [for (var i = 0; i < 6; i++) _pencereSonu - 5 + i];
    final etiketler = [for (final a in anahtarlar) l10n.monthShort(IstatistikService.ayOf(a))];
    final degerler = [
      for (final a in anahtarlar)
        switch (_grafikTuru) {
          'alinan' => _veri.ay(a).alinan.toDouble(),
          'teslim' => _veri.ay(a).teslim.toDouble(),
          _ => _veri.ay(a).tutar,
        }
    ];
    final seciliIndex = anahtarlar.indexOf(_secilenAy);

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.bar_chart, color: cs.primary),
              const SizedBox(width: 8),
              Text(l10n.statistics, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 12),
            Center(child: _aySecici(cs, l10n, _secilenAy > minAy ? () => _sec(_secilenAy - 1) : null, _secilenAy < maxAy ? () => _sec(_secilenAy + 1) : null)),
            const SizedBox(height: 16),

            // 4 gösterge (hepsi seçili aya göre, para manat ile)
            IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                _kutu(cs, ikon: Icons.payments_outlined, baslik: l10n.income, deger: Text('${IstatistikService.sayiBicimi(ay.tutar)} ${l10n.currency}', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: cs.onPrimaryContainer)), aciklama: l10n.incomeDesc),
                const SizedBox(width: 12),
                _kutu(cs, ikon: Icons.inventory_2_outlined, baslik: l10n.ordersReceived, deger: Text('${ay.alinan}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: cs.onPrimaryContainer)), aciklama: l10n.ordersReceivedDesc),
              ]),
            ),
            const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                _kutu(cs, ikon: Icons.assignment_turned_in_outlined, baslik: l10n.deliveredCount, deger: Text('${ay.teslim}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: cs.onPrimaryContainer)), aciklama: l10n.deliveredCountDesc),
                const SizedBox(width: 12),
                _kutu(cs, ikon: Icons.percent, baslik: l10n.percentTitle, deger: yuzdeDeger, aciklama: yuzdeAciklama),
              ]),
            ),
            const SizedBox(height: 18),

            // Grafik türü
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final (kod, etiket) in [('gelir', l10n.income), ('alinan', l10n.ordersReceived), ('teslim', l10n.deliveredCount)])
                  ChoiceChip(label: Text(etiket), selected: _grafikTuru == kod, onSelected: (_) => setState(() => _grafikTuru = kod)),
              ],
            ),
            const SizedBox(height: 8),
            if (_grafikTuru == 'gelir') Align(alignment: Alignment.centerRight, child: Text(l10n.currency, style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant))),
            AyGrafigi(
              etiketler: etiketler,
              degerler: degerler,
              seciliIndex: seciliIndex,
              onSec: (i) => _sec(anahtarlar[i]),
              bicim: (v) => IstatistikService.sayiBicimi(v),
            ),
            const SizedBox(height: 12),
            Text(l10n.statsNote, style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }

  Widget _kutu(ColorScheme cs, {required IconData ikon, required String baslik, required Widget deger, required String aciklama}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(ikon, size: 18, color: cs.onPrimaryContainer),
              const SizedBox(width: 6),
              Flexible(child: Text(baslik, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: cs.onPrimaryContainer), maxLines: 1, overflow: TextOverflow.ellipsis)),
            ]),
            const SizedBox(height: 8),
            FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: deger),
            const SizedBox(height: 4),
            Text(aciklama, style: TextStyle(fontSize: 10.5, color: cs.onPrimaryContainer.withValues(alpha: 0.75)), maxLines: 3, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  Widget _aySecici(ColorScheme cs, AppLocalizations l10n, VoidCallback? onceki, VoidCallback? sonraki) {
    Widget ok(IconData ikon, VoidCallback? onTap) => Material(
          color: onTap != null ? cs.primary : cs.primary.withValues(alpha: 0.3),
          child: InkWell(onTap: onTap, child: SizedBox(width: 42, height: 42, child: Icon(ikon, color: cs.onPrimary))),
        );
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        color: cs.primaryContainer,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ok(Icons.chevron_left, onceki),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 22), child: Text(_ayYazisi(l10n, _secilenAy), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: cs.onPrimaryContainer))),
            ok(Icons.chevron_right, sonraki),
          ],
        ),
      ),
    );
  }
}
