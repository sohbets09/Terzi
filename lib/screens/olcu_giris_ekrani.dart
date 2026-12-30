
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_localizations.dart';
import '../models/kiyafet.dart';
import '../models/olcu_degeri.dart';
import '../models/olcu_grubu.dart';
import '../services/foto_service.dart';
import '../services/istatistik_service.dart';
import '../services/settings_service.dart';
import '../services/notification_service.dart';
import '../services/paylasim_service.dart';
import '../widgets/foto_secici.dart';
import '../widgets/terzi_app_bar.dart';

class OlcuGirisEkrani extends StatefulWidget {
  final Kiyafet kiyafet;
  final String kisiIsim;
  const OlcuGirisEkrani({super.key, required this.kiyafet, required this.kisiIsim});
  @override
  State<OlcuGirisEkrani> createState() => _OlcuGirisEkraniState();
}

class _OlcuGirisEkraniState extends State<OlcuGirisEkrani> {
  // Alttaki kare kutular: 3 = iri kareler (2 sıra), 6 = tek sıra küçük kareler
  static const int _panelSutun = 3;
  static const double _panelMaksKare = 88;

  final Map<String, TextEditingController> _controllers = {};
  bool _degisiklikVar = false;

  @override
  void initState() {
    super.initState();
    for (final olcu in widget.kiyafet.olculer.values) { _controllers[olcu.isim] = TextEditingController(text: _formatla(olcu.deger)); }
  }

  @override
  void dispose() { for (final c in _controllers.values) { c.dispose(); } super.dispose(); }

  bool get _kaydirmaAktif => SettingsService.instance.olcuSilmeModu != 'buton';
  bool get _silButonuGoster => SettingsService.instance.olcuSilmeModu != 'swipe';

  String _formatla(double? v) { if (v == null) return ''; if (v == v.roundToDouble()) return v.toInt().toString(); return v.toString(); }

  double? _hesapla(String text) {
    var t = text.trim().replaceAll(',', '.').replaceAll('×', '*').replaceAll('÷', '/').replaceAll(' ', '');
    if (t.isEmpty) return null;
    final simple = double.tryParse(t); if (simple != null) return simple;
    for (final op in ['+', '-', '*', '/']) {
      final searchStart = t.startsWith('-') ? 1 : 0; final idx = t.indexOf(op, searchStart);
      if (idx > 0 && idx < t.length - 1) {
        final a = double.tryParse(t.substring(0, idx)); final b = double.tryParse(t.substring(idx + 1));
        if (a != null && b != null) { switch (op) { case '+': return a + b; case '-': return a - b; case '*': return a * b; case '/': return b != 0 ? a / b : null; } }
      }
    }
    return null;
  }

  void _kaydet(AppLocalizations l10n, {bool cikisYap = true}) {
    for (final olcu in widget.kiyafet.olculer.values) {
      final text = _controllers[olcu.isim]!.text.trim();
      if (text.isNotEmpty && _hesapla(text) == null) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${olcu.isim}: ${l10n.invalidExpression}'))); return; }
    }
    for (final olcu in widget.kiyafet.olculer.values) {
      final text = _controllers[olcu.isim]!.text.trim();
      olcu.degerGuncelle(text.isEmpty ? null : _hesapla(text));
    }
    setState(() => _degisiklikVar = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.saved)));
    if (cikisYap) Navigator.pop(context);
  }

  // ---------- Grup ekleme (+ butonu): grup adı + ölçüleri ----------
  Future<void> _grupEkle() async {
    final sonuc = await showDialog<_YeniGrupSonuc>(
      context: context,
      builder: (ctx) => _YeniGrupDialog(
        mevcutGrupIsimleri: {...SettingsService.instance.olcuGruplari.map((g) => g.isim), ...widget.kiyafet.ozelGruplar.map((g) => g.isim)},
        mevcutOlculer: widget.kiyafet.olculer.keys.toSet(),
      ),
    );
    if (sonuc == null) return;
    setState(() {
      widget.kiyafet.ozelGruplar.add(OlcuGrubu(isim: sonuc.isim, olculer: List<String>.from(sonuc.olculer)));
      for (final o in sonuc.olculer) {
        widget.kiyafet.olculer[o] = OlcuDegeri(isim: o);
        _controllers[o] = TextEditingController();
      }
      _degisiklikVar = true;
    });
  }

  void _olcuSil(OlcuDegeri olcu, AppLocalizations l10n) {
    final metin = _controllers[olcu.isim]?.text ?? '';
    OlcuGrubu? ozelGrup; int ozelIndex = -1;
    for (final g in widget.kiyafet.ozelGruplar) {
      final i = g.olculer.indexOf(olcu.isim);
      if (i >= 0) { ozelGrup = g; ozelIndex = i; break; }
    }
    final grupRef = ozelGrup; final indexRef = ozelIndex;
    final ekGrup = widget.kiyafet.ekGrupEslesmesi[olcu.isim];

    setState(() {
      widget.kiyafet.olculer.remove(olcu.isim);
      _controllers.remove(olcu.isim)?.dispose();
      if (grupRef != null) grupRef.olculer.removeAt(indexRef);
      widget.kiyafet.ekGrupEslesmesi.remove(olcu.isim);
      _degisiklikVar = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(l10n.measurementDeleted),
      action: SnackBarAction(label: l10n.undo, onPressed: () {
        setState(() {
          widget.kiyafet.olculer[olcu.isim] = olcu;
          _controllers[olcu.isim] = TextEditingController(text: metin);
          if (grupRef != null) grupRef.olculer.insert(indexRef.clamp(0, grupRef.olculer.length), olcu.isim);
          if (ekGrup != null) widget.kiyafet.ekGrupEslesmesi[olcu.isim] = ekGrup;
        });
      }),
    ));
  }

  // Bu listeyi paylaş: ekranda yazılı (kaydedilmemiş) değerler dahil
  Future<void> _paylas(AppLocalizations l10n) async {
    final degerler = <String, String>{};
    for (final e in _controllers.entries) {
      final v = _hesapla(e.value.text);
      if (v != null) degerler[e.key] = _formatla(v);
    }
    final k = widget.kiyafet;
    await PaylasimService.paylas(
      context,
      metin: PaylasimService.kiyafetMetni(k, widget.kisiIsim, l10n, degerler: degerler),
      ad: widget.kisiIsim.isEmpty ? k.isim : '${widget.kisiIsim} - ${k.isim}',
      fotolar: PaylasimService.kiyafetFotolari(k),
    );
  }

  void _gecmisGoster(OlcuDegeri olcu, AppLocalizations l10n) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text('${olcu.isim} — ${l10n.history}'),
      content: SizedBox(width: double.maxFinite, child: olcu.gecmis.isEmpty ? Text(l10n.noHistory) : ListView.builder(shrinkWrap: true, itemCount: olcu.gecmis.length, itemBuilder: (ctx, i) { final g = olcu.gecmis[olcu.gecmis.length - 1 - i]; return ListTile(title: Text('${_formatla(g.deger)} ${l10n.unitCm}'), subtitle: Text(_tarihFormat(g.tarih))); })),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.close))],
    ));
  }

  String _tarihFormat(DateTime d) => '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  String _sadeceTarih(DateTime d) => '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  Future<void> _tarihSec() async {
    final now = DateTime.now();
    final bugun = DateTime(now.year, now.month, now.day);
    final mevcut = widget.kiyafet.teslimTarihi;
    final baslangic = mevcut ?? bugun.add(const Duration(days: 7));
    // Kayıtlı tarih geçmişte kalmışsa takvim hata vermesin: ilk tarih onu da kapsasın
    final ilk = baslangic.isBefore(bugun) ? DateTime(baslangic.year, baslangic.month, baslangic.day) : bugun;
    var son = bugun.add(const Duration(days: 365 * 2));
    if (baslangic.isAfter(son)) son = baslangic;
    final secilen = await showDatePicker(context: context, initialDate: baslangic, firstDate: ilk, lastDate: son);
    if (secilen != null) {
      setState(() { widget.kiyafet.teslimTarihi = secilen; _degisiklikVar = true; });
      if (widget.kiyafet.teslimEdildi == null) {
        NotificationService.instance.teslimHatirlaticisiPlanla(id: widget.kiyafet.bildirimId, kisiIsim: widget.kisiIsim, kiyafetIsim: widget.kiyafet.isim, teslimTarihi: secilen);
      }
    }
  }

  void _tarihTemizle() { setState(() { widget.kiyafet.teslimTarihi = null; _degisiklikVar = true; }); NotificationService.instance.bildirimiIptalEt(widget.kiyafet.bildirimId); }

  /// "Teslim edildi" işareti: açılınca şu anki an kaydedilir (istatistik bu aya sayar), tekrar basınca kalkar.
  void _teslimDegistir() {
    final k = widget.kiyafet;
    setState(() {
      k.teslimEdildi = k.teslimEdildi == null ? DateTime.now() : null;
      _degisiklikVar = true;
    });
    if (k.teslimEdildi != null) {
      NotificationService.instance.bildirimiIptalEt(k.bildirimId);
    } else if (k.teslimTarihi != null) {
      NotificationService.instance.teslimHatirlaticisiPlanla(id: k.bildirimId, kisiIsim: widget.kisiIsim, kiyafetIsim: k.isim, teslimTarihi: k.teslimTarihi!);
    }
  }

  Future<void> _telefonDuzenle(AppLocalizations l10n) async {
    final controller = TextEditingController(text: widget.kiyafet.telefon);
    final sonuc = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: Text(l10n.phone), content: TextField(controller: controller, keyboardType: TextInputType.phone, autofocus: true, decoration: InputDecoration(labelText: l10n.phone, border: const OutlineInputBorder())),
      actions: [ TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)), FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: Text(l10n.save)) ],
    ));
    if (sonuc != null) setState(() { widget.kiyafet.telefon = sonuc; _degisiklikVar = true; });
  }

  Future<void> _adresDuzenle(AppLocalizations l10n) async {
    final controller = TextEditingController(text: widget.kiyafet.adres);
    final sonuc = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: Text(l10n.address), content: TextField(controller: controller, maxLines: 3, autofocus: true, decoration: InputDecoration(labelText: l10n.address, border: const OutlineInputBorder())),
      actions: [ TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)), FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: Text(l10n.save)) ],
    ));
    if (sonuc != null) setState(() { widget.kiyafet.adres = sonuc; _degisiklikVar = true; });
  }

  // Fiyat: boş bırakılırsa silinir
  Future<void> _fiyatDuzenle(AppLocalizations l10n) async {
    final controller = TextEditingController(text: _formatla(widget.kiyafet.fiyat));
    String? hata;
    final sonuc = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: Text(l10n.price),
          content: TextField(
            controller: controller, autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
            decoration: InputDecoration(labelText: l10n.price, suffixText: l10n.currency, helperText: l10n.priceClearHint, border: const OutlineInputBorder(), errorText: hata),
            onChanged: (_) { if (hata != null) setDialog(() => hata = null); },
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
            FilledButton(onPressed: () {
              final t = controller.text.trim().replaceAll(',', '.');
              if (t.isNotEmpty && double.tryParse(t) == null) { setDialog(() => hata = l10n.invalidExpression); return; }
              Navigator.pop(ctx, t);
            }, child: Text(l10n.save)),
          ],
        ),
      ),
    );
    if (sonuc != null) {
      setState(() { widget.kiyafet.fiyat = sonuc.isEmpty ? null : double.parse(sonuc); _degisiklikVar = true; });
    }
  }

  // İç fotoğraf: ekle / değiştir (kamera veya galeri)
  Future<void> _fotografEkleVeyaDegistir() async {
    final foto = await fotoSec(context, genislik: 1000, kalite: 75, sekil: FotoSekli.kare);
    if (foto != null && mounted) {
      final eski = widget.kiyafet.icFotograf;
      setState(() { widget.kiyafet.icFotograf = foto; _degisiklikVar = true; });
      await FotoService.sil(eski);
    }
  }

  void _fotografBuyut(AppLocalizations l10n) {
    final p = FotoService.provider(widget.kiyafet.icFotograf);
    if (p == null) return;
    showDialog(context: context, builder: (ctx) => Dialog(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Flexible(child: InteractiveViewer(child: Image(image: p))),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Wrap(alignment: WrapAlignment.end, spacing: 8, children: [
            TextButton.icon(onPressed: () { Navigator.pop(ctx); _fotografEkleVeyaDegistir(); }, icon: const Icon(Icons.photo_camera), label: Text(l10n.changePhoto)),
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.close)),
          ]),
        ),
      ]),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = widget.kisiIsim.isEmpty ? widget.kiyafet.isim : '${widget.kisiIsim} - ${widget.kiyafet.isim}';
    // Klavye açıkken alt panel gizlenir (yazmaya yer kalsın)
    final klavyeAcik = MediaQuery.of(context).viewInsets.bottom > 0;

    return PopScope(
      canPop: !_degisiklikVar,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await showDialog<void>(
          context: context, builder: (ctx) => AlertDialog(
            title: Text(l10n.unsavedChanges), content: Text(l10n.unsavedChangesDesc),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
              TextButton(onPressed: () { Navigator.pop(ctx); Navigator.pop(context); }, child: Text(l10n.discard)),
              FilledButton(onPressed: () { Navigator.pop(ctx); _kaydet(l10n); }, child: Text(l10n.save)),
            ],
          ),
        );
      },
      child: Scaffold(
        appBar: TerziAppBar(
          title: Text(title, overflow: TextOverflow.ellipsis),
          actions: [
            IconButton(icon: const Icon(Icons.share), onPressed: () => _paylas(l10n)),
            IconButton(icon: const Icon(Icons.add), onPressed: _grupEkle),
            IconButton(icon: const Icon(Icons.save), onPressed: () => _kaydet(l10n)),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildGruplar(l10n),
                  const SizedBox(height: 24),
                ],
              ),
            ),
            if (!klavyeAcik) _altPanel(l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildGruplar(AppLocalizations l10n) {
    final globalGruplar = SettingsService.instance.olcuGruplari;
    final ozelGruplar = widget.kiyafet.ozelGruplar;
    final kiyafetOlculeri = widget.kiyafet.olculer;
    final grupWidgetler = <Widget>[];
    final gosterilenOlculer = <String>{};

    // 1) Şablon (global) gruplar
    for (final grup in globalGruplar) {
      final ekler = widget.kiyafet.ekGrupEslesmesi.entries.where((e) => e.value == grup.isim).map((e) => e.key);
      final isimler = <String>{...grup.olculer, ...ekler}.where((o) => kiyafetOlculeri.containsKey(o)).toList();
      if (isimler.isEmpty) continue;
      grupWidgetler.add(_buildGrupKarti(grup.isim, isimler, l10n));
      gosterilenOlculer.addAll(isimler);
    }

    // 2) Bu listeye özel gruplar
    for (final grup in ozelGruplar) {
      final isimler = grup.olculer.where((o) => kiyafetOlculeri.containsKey(o)).toList();
      grupWidgetler.add(_buildGrupKarti(grup.isim, isimler, l10n));
      gosterilenOlculer.addAll(isimler);
    }

    // 3) Hiçbir gruba girmeyenler
    final diger = kiyafetOlculeri.keys.where((o) => !gosterilenOlculer.contains(o)).toList();
    if (diger.isNotEmpty) grupWidgetler.add(_buildGrupKarti(l10n.otherGroup, diger, l10n));

    if (grupWidgetler.isEmpty) return Center(child: Text(l10n.noMeasurements));
    return Wrap(spacing: 12, runSpacing: 12, children: grupWidgetler);
  }

  Widget _buildGrupKarti(String isim, List<String> olculer, AppLocalizations l10n) {
    final colorScheme = Theme.of(context).colorScheme;
    final cardWidth = (MediaQuery.of(context).size.width - 32 - 12) / 2;

    return Container(
      width: cardWidth,
      constraints: const BoxConstraints(minHeight: 200),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(border: Border.all(color: colorScheme.outline), borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [ Container(width: 3, height: 14, decoration: BoxDecoration(color: colorScheme.primary, borderRadius: BorderRadius.circular(2))), const SizedBox(width: 6), Expanded(child: Text(isim, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis)) ]),
          const SizedBox(height: 12),
          ...olculer.map((o) => _buildOlcuSatiri(o, colorScheme, l10n)),
        ],
      ),
    );
  }

  Widget _buildOlcuSatiri(String olcuIsim, ColorScheme colorScheme, AppLocalizations l10n) {
    // Alt boşluk (8) satırın içinde kalır; kırmızı arka plan da aynı boşlukla çizilir.
    final icerik = Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(border: Border.all(color: colorScheme.outline), borderRadius: BorderRadius.circular(8)),
      child: IntrinsicHeight(
        child: Row(children: [
          Expanded(flex: 5, child: InkWell(onLongPress: () => _gecmisGoster(widget.kiyafet.olculer[olcuIsim]!, l10n), child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8), child: Text(olcuIsim, style: const TextStyle(fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis)))),
          VerticalDivider(width: 1, thickness: 1, color: colorScheme.outline),
          Expanded(
            flex: 4,
            child: TextField(
              controller: _controllers[olcuIsim], textAlign: TextAlign.center, style: const TextStyle(fontSize: 13), keyboardType: TextInputType.text,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,+\-*/×÷]'))],
              onChanged: (_) { if (!_degisiklikVar) setState(() => _degisiklikVar = true); },
              decoration: InputDecoration(
                border: InputBorder.none, isDense: true, hintText: l10n.unitCm, hintStyle: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5)),
                suffixText: l10n.unitCm, suffixStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey), contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
          if (_silButonuGoster) Container(width: 28, height: double.infinity, decoration: BoxDecoration(border: Border(left: BorderSide(color: colorScheme.outline))), child: InkWell(onTap: () => _olcuSil(widget.kiyafet.olculer[olcuIsim]!, l10n), child: const Icon(Icons.close, size: 14, color: Colors.red))),
        ]),
      ),
    );

    Widget silArka(Alignment hiza) => Container(
      margin: const EdgeInsets.only(bottom: 8),
      alignment: hiza,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(8)),
      child: const Icon(Icons.delete, color: Colors.white),
    );

    // ClipRect: kaydırılan satır grubun kutusundan dışarı çıkmaz, yandaki grubun üstüne binmez.
    return ClipRect(
      child: Dismissible(
        key: ValueKey('olcu_$olcuIsim'), direction: _kaydirmaAktif ? DismissDirection.horizontal : DismissDirection.none,
        onDismissed: (_) => _olcuSil(widget.kiyafet.olculer[olcuIsim]!, l10n),
        background: silArka(Alignment.centerLeft),
        secondaryBackground: silArka(Alignment.centerRight),
        child: icerik,
      ),
    );
  }

  // ---------- Ekranın en altında sabit duran, KARE (1:1) kutular ----------
  // Sıra: fotoğraf | telefon | adres | tarih | fiyat | teslim edildi
  Widget _altPanel(AppLocalizations l10n) {
    final cs = Theme.of(context).colorScheme;
    final k = widget.kiyafet;
    final foto = FotoService.provider(k.icFotograf);
    final teslim = k.teslimEdildi != null;

    return Material(
      elevation: 8,
      color: cs.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: LayoutBuilder(builder: (context, c) {
            const bosluk = 8.0;
            final kare = math.min(_panelMaksKare, ((c.maxWidth - bosluk * (_panelSutun - 1)) / _panelSutun).floorToDouble());
            final genislik = kare * _panelSutun + bosluk * (_panelSutun - 1);
            return Center(
              child: SizedBox(
                width: genislik,
                child: Wrap(
                  spacing: bosluk,
                  runSpacing: bosluk,
                  children: [
                    _kareKutu(cs, kare, ikon: Icons.add_a_photo, metin: l10n.addPhoto, foto: foto, onTap: foto == null ? _fotografEkleVeyaDegistir : () => _fotografBuyut(l10n)),
                    _kareKutu(cs, kare, ikon: Icons.phone, metin: k.telefon.isEmpty ? l10n.phone : k.telefon, dolu: k.telefon.isNotEmpty, onTap: () => _telefonDuzenle(l10n)),
                    _kareKutu(cs, kare, ikon: Icons.home, metin: k.adres.isEmpty ? l10n.address : k.adres, dolu: k.adres.isNotEmpty, onTap: () => _adresDuzenle(l10n)),
                    _kareKutu(cs, kare, ikon: Icons.event, metin: k.teslimTarihi == null ? l10n.date : _sadeceTarih(k.teslimTarihi!), dolu: k.teslimTarihi != null, onTap: _tarihSec, onLongPress: k.teslimTarihi != null ? _tarihTemizle : null),
                    _kareKutu(cs, kare, ikon: Icons.payments_outlined, metin: k.fiyat == null ? l10n.price : '${IstatistikService.sayiBicimi(k.fiyat!)} ${l10n.currency}', dolu: k.fiyat != null, onTap: () => _fiyatDuzenle(l10n)),
                    _kareKutu(cs, kare, ikon: teslim ? Icons.check_circle : Icons.radio_button_unchecked, metin: l10n.delivered, aktif: teslim, onTap: _teslimDegistir),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _kareKutu(ColorScheme cs, double kare, {required IconData ikon, required String metin, required VoidCallback onTap, VoidCallback? onLongPress, bool dolu = false, bool aktif = false, ImageProvider? foto}) {
    final ikonRenk = aktif ? cs.onPrimary : cs.primary;
    final yaziRenk = aktif ? cs.onPrimary : cs.onSurface;
    final zemin = aktif ? cs.primary : (dolu ? cs.primaryContainer.withValues(alpha: 0.5) : null);
    return SizedBox(
      width: kare,
      height: kare,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: zemin,
            border: Border.all(color: aktif ? cs.primary : cs.outline),
            borderRadius: BorderRadius.circular(14),
            image: foto != null ? DecorationImage(image: foto, fit: BoxFit.cover) : null,
          ),
          child: foto != null
              ? null
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(ikon, size: kare * 0.30, color: ikonRenk),
                    SizedBox(height: kare * 0.04),
                    SizedBox(
                      width: kare - 8,
                      child: FittedBox(fit: BoxFit.scaleDown, child: Text(metin, style: TextStyle(fontSize: 11, color: yaziRenk), maxLines: 1, textAlign: TextAlign.center)),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

// ======= Yeni grup penceresi: grup adı + ölçü adları =======
class _YeniGrupSonuc {
  final String isim;
  final List<String> olculer;
  _YeniGrupSonuc(this.isim, this.olculer);
}

class _YeniGrupDialog extends StatefulWidget {
  final Set<String> mevcutGrupIsimleri;
  final Set<String> mevcutOlculer;
  const _YeniGrupDialog({required this.mevcutGrupIsimleri, required this.mevcutOlculer});
  @override
  State<_YeniGrupDialog> createState() => _YeniGrupDialogState();
}

class _YeniGrupDialogState extends State<_YeniGrupDialog> {
  final _isimC = TextEditingController();
  final _olcuC = TextEditingController();
  final List<String> _olculer = [];
  String? _isimHata;
  String? _olcuHata;

  @override
  void dispose() { _isimC.dispose(); _olcuC.dispose(); super.dispose(); }

  // Yazılı ölçü adını listeye ekler. Hata varsa false döner.
  bool _olcuEkle() {
    final l10n = AppLocalizations.of(context)!;
    final t = _olcuC.text.trim();
    if (t.isEmpty) return true;
    if (_olculer.contains(t) || widget.mevcutOlculer.contains(t)) { setState(() => _olcuHata = l10n.measurementExists); return false; }
    setState(() { _olculer.add(t); _olcuC.clear(); _olcuHata = null; });
    return true;
  }

  void _tamam() {
    final l10n = AppLocalizations.of(context)!;
    final isim = _isimC.text.trim();
    if (isim.isEmpty) { setState(() => _isimHata = l10n.nameEmpty); return; }
    if (widget.mevcutGrupIsimleri.contains(isim)) { setState(() => _isimHata = l10n.groupExists); return; }
    if (!_olcuEkle()) return;
    if (_olculer.isEmpty) { setState(() => _olcuHata = l10n.noMeasurements); return; }
    Navigator.pop(context, _YeniGrupSonuc(isim, List<String>.from(_olculer)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.addNewGroup),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _isimC, autofocus: true, textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: l10n.groupName, border: const OutlineInputBorder(), errorText: _isimHata),
                onChanged: (_) { if (_isimHata != null) setState(() => _isimHata = null); },
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _olcuC, textInputAction: TextInputAction.done,
                      decoration: InputDecoration(labelText: l10n.measurementName, border: const OutlineInputBorder(), errorText: _olcuHata),
                      onChanged: (_) { if (_olcuHata != null) setState(() => _olcuHata = null); },
                      onSubmitted: (_) => _olcuEkle(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(padding: const EdgeInsets.only(top: 4), child: IconButton.filled(onPressed: _olcuEkle, icon: const Icon(Icons.add))),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                children: _olculer.map((o) => InputChip(label: Text(o), onDeleted: () => setState(() => _olculer.remove(o)))).toList(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(onPressed: _tamam, child: Text(l10n.add)),
      ],
    );
  }
}
