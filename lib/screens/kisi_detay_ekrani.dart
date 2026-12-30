


import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/kisi.dart';
import '../models/kiyafet.dart';
import '../models/olcu_degeri.dart';
import '../services/foto_service.dart';
import '../services/notification_service.dart';
import '../services/paylasim_service.dart';
import '../services/settings_service.dart';
import '../services/storage_service.dart';
import '../widgets/arama_kutusu.dart';
import '../widgets/foto_secici.dart';
import '../widgets/kiyafet_karti.dart';
import '../widgets/terzi_app_bar.dart';
import 'olcu_giris_ekrani.dart';

class KisiDetayEkrani extends StatefulWidget {
  final Kisi kisi; final List<Kisi> tumKisiler;
  const KisiDetayEkrani({super.key, required this.kisi, required this.tumKisiler});
  @override State<KisiDetayEkrani> createState() => _KisiDetayEkraniState();
}

class _KisiDetayEkraniState extends State<KisiDetayEkrani> {
  final _storage = StorageService();
  final _aramaController = TextEditingController();
  String _filtre = 'yeni';
  String _arama = '';

  @override void dispose() { _aramaController.dispose(); super.dispose(); }

  Future<void> _kaydet() async => await _storage.kisileriKaydet(widget.tumKisiler);

  String get _kisiAdiBildirim => widget.kisi.isStandalone ? '' : widget.kisi.isim;

  List<Kiyafet> _gorunenKiyafetler() {
    final q = _arama.trim().toLowerCase();
    final liste = widget.kisi.kiyafetler.where((k) => q.isEmpty || k.isim.toLowerCase().contains(q)).toList();
    switch (_filtre) {
      case 'eski':
        liste.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case 'teslim':
        liste.sort((a, b) {
          final ta = a.teslimTarihi; final tb = b.teslimTarihi;
          if (ta == null && tb == null) return 0;
          if (ta == null) return 1;
          if (tb == null) return -1;
          return ta.compareTo(tb);
        });
        break;
      default:
        liste.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    return liste;
  }

  Future<void> _kiyafetEkleDialog(AppLocalizations l10n) async {
    final controller = TextEditingController(); String? hataMesaji;
    final sonuc = await showDialog<String>(
      context: context, builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: Text(l10n.newClothing),
          content: TextField(controller: controller, autofocus: true, decoration: InputDecoration(labelText: l10n.clothingName, border: const OutlineInputBorder(), errorText: hataMesaji), onChanged: (_) { if (hataMesaji != null) setDialog(() => hataMesaji = null); }),
          actions: [ TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)), FilledButton(onPressed: () { final isim = controller.text.trim(); if (isim.isEmpty) { setDialog(() => hataMesaji = l10n.nameEmpty); return; } if (widget.kisi.kiyafetler.any((k) => k.isim == isim)) { setDialog(() => hataMesaji = l10n.nameExists); return; } Navigator.pop(ctx, isim); }, child: Text(l10n.add)) ],
        ),
      ),
    );
    if (sonuc != null && sonuc.isNotEmpty) {
      final yeniKiyafet = Kiyafet(isim: sonuc);
      for (final olcu in SettingsService.instance.tumOlculer) { yeniKiyafet.olculer[olcu] = OlcuDegeri(isim: olcu); }
      setState(() => widget.kisi.kiyafetler.add(yeniKiyafet)); await _kaydet();
    }
  }

  Future<void> _kiyafetMenu(Kiyafet kiyafet, AppLocalizations l10n) async {
    final secim = await showModalBottomSheet<String>(context: context, builder: (ctx) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(leading: const Icon(Icons.photo_camera), title: Text(kiyafet.fotograf == null ? l10n.addPhoto : l10n.changePhoto), onTap: () => Navigator.pop(ctx, 'foto')),
        ListTile(leading: const Icon(Icons.edit), title: Text(l10n.rename), onTap: () => Navigator.pop(ctx, 'duzenle')),
        ListTile(leading: const Icon(Icons.share), title: Text(l10n.share), onTap: () => Navigator.pop(ctx, 'paylas')),
        ListTile(leading: const Icon(Icons.delete_outline, color: Colors.red), title: Text(l10n.delete, style: const TextStyle(color: Colors.red)), onTap: () => Navigator.pop(ctx, 'sil')),
      ]),
    ));
    if (!mounted) return;
    if (secim == 'foto') {
      final foto = await fotoSec(context);
      if (foto != null && mounted) {
        final eski = kiyafet.fotograf;
        setState(() => kiyafet.fotograf = foto);
        await _kaydet();
        await FotoService.sil(eski);
      }
    }
    if(!mounted) return;
    if (secim == 'paylas') await PaylasimService.paylas(context, metin: PaylasimService.kiyafetMetni(kiyafet, widget.kisi.isim, l10n), ad: '${widget.kisi.isim} - ${kiyafet.isim}', fotolar: PaylasimService.kiyafetFotolari(kiyafet));
    if (secim == 'duzenle') await _kiyafetDuzenle(kiyafet, l10n);
    if (secim == 'sil') await _kiyafetSil(kiyafet, l10n);
  }

  Future<void> _kiyafetDuzenle(Kiyafet kiyafet, AppLocalizations l10n) async {
    final controller = TextEditingController(text: kiyafet.isim); String? hataMesaji;
    final sonuc = await showDialog<String>(
      context: context, builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: Text(l10n.rename),
          content: TextField(controller: controller, autofocus: true, decoration: InputDecoration(labelText: l10n.clothingName, border: const OutlineInputBorder(), errorText: hataMesaji), onChanged: (_) { if (hataMesaji != null) setDialog(() => hataMesaji = null); }),
          actions: [ TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)), FilledButton(onPressed: () { final yeni = controller.text.trim(); if (yeni.isEmpty) { setDialog(() => hataMesaji = l10n.nameEmpty); return; } if (widget.kisi.kiyafetler.any((k) => k != kiyafet && k.isim == yeni)) { setDialog(() => hataMesaji = l10n.nameExists); return; } Navigator.pop(ctx, yeni); }, child: Text(l10n.save)) ],
        ),
      ),
    );
    if (sonuc != null && sonuc.isNotEmpty) {
      setState(() => kiyafet.isim = sonuc);
      if (kiyafet.teslimTarihi != null && kiyafet.teslimEdildi == null) {
        await NotificationService.instance.teslimHatirlaticisiPlanla(id: kiyafet.bildirimId, kisiIsim: _kisiAdiBildirim, kiyafetIsim: kiyafet.isim, teslimTarihi: kiyafet.teslimTarihi!);
      }
      await _kaydet();
    }
  }

  Future<void> _kiyafetSil(Kiyafet kiyafet, AppLocalizations l10n) async {
    final onay = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: Text(l10n.delete), content: Text('"${kiyafet.isim}" ${l10n.confirmDelete}'),
      actions: [ TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)), FilledButton(style: FilledButton.styleFrom(backgroundColor: Colors.red), onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.delete)) ],
    ));
    if (onay == true) {
      await NotificationService.instance.bildirimiIptalEt(kiyafet.bildirimId);
      setState(() => widget.kisi.kiyafetler.remove(kiyafet));
      await _kaydet();
      await FotoService.silKiyafet(kiyafet);
    }
  }

  Widget _govde(AppLocalizations l10n) {
    if (widget.kisi.kiyafetler.isEmpty) return Center(child: Text(l10n.noLists));
    final liste = _gorunenKiyafetler();
    if (liste.isEmpty) return Center(child: Text(l10n.noResults));
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.85),
      itemCount: liste.length,
      itemBuilder: (context, index) {
        final kiyafet = liste[index];
        return KiyafetKarti(
          kiyafet: kiyafet,
          onTap: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => OlcuGirisEkrani(kiyafet: kiyafet, kisiIsim: widget.kisi.isim))); setState(() {}); await _kaydet(); },
          onLongPress: () => _kiyafetMenu(kiyafet, l10n),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: TerziAppBar(
        title: Text(widget.kisi.isim),
        actions: [
          PopupMenuButton<String>(initialValue: _filtre, icon: const Icon(Icons.filter_list), onSelected: (v) => setState(() => _filtre = v), itemBuilder: (ctx) => [ PopupMenuItem(value: 'yeni', child: Text(l10n.filterNew)), PopupMenuItem(value: 'eski', child: Text(l10n.filterOld)), PopupMenuItem(value: 'teslim', child: Text(l10n.filterDate)) ]),
        ],
        altKisim: AramaKutusu(controller: _aramaController, onChanged: (v) => setState(() => _arama = v)),
      ),
      body: _govde(l10n),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _kiyafetEkleDialog(l10n), icon: const Icon(Icons.add), label: Text(l10n.addList)),
    );
  }
}