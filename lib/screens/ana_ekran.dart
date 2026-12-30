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
import '../widgets/kisi_karti.dart';
import '../widgets/kiyafet_karti.dart';
import '../widgets/terzi_app_bar.dart';
import 'ayarlar_ekrani.dart';
import 'kisi_detay_ekrani.dart';
import 'olcu_giris_ekrani.dart';

class AnaEkran extends StatefulWidget {
  const AnaEkran({super.key});
  @override State<AnaEkran> createState() => _AnaEkranState();
}

class _AnaEkranState extends State<AnaEkran> {
  final List<Kisi> _kisiler = [];
  final _storage = StorageService();
  final _aramaController = TextEditingController();
  bool _yukleniyor = true;
  String _filtre = 'yeni';
  String _arama = '';

  @override void initState() { super.initState(); _kisileriYukle(); }
  @override void dispose() { _aramaController.dispose(); super.dispose(); }

  Future<void> _kisileriYukle() async {
    final liste = await _storage.kisileriYukle();
    if (!mounted) return;
    setState(() { _kisiler..clear()..addAll(liste); _getStandaloneKisi(); _yukleniyor = false; });
  }

  Kisi _getStandaloneKisi() {
    return _kisiler.firstWhere((k) => k.isStandalone, orElse: () {
      final ad = AppLocalizations.forLocale(SettingsService.instance.locale).standalone;
      final yeni = Kisi(isim: ad, isStandalone: true); _kisiler.add(yeni); return yeni;
    });
  }

  Future<void> _tumunuKaydet() async => await _storage.kisileriKaydet(_kisiler);

  // ---------- Ekleme ----------
  Future<void> _kisiEkleDialog(AppLocalizations l10n) async {
    final controller = TextEditingController(); String? hataMesaji;
    final sonuc = await showDialog<String>(
      context: context, builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: Text(l10n.newPerson),
          content: TextField(controller: controller, autofocus: true, decoration: InputDecoration(labelText: l10n.personName, border: const OutlineInputBorder(), errorText: hataMesaji), onChanged: (_) { if (hataMesaji != null) setDialog(() => hataMesaji = null); }),
          actions: [ TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)), FilledButton(onPressed: () { final isim = controller.text.trim(); if (isim.isEmpty) { setDialog(() => hataMesaji = l10n.nameEmpty); return; } if (_kisiler.any((k) => k.isim == isim && !k.isStandalone)) { setDialog(() => hataMesaji = l10n.nameExists); return; } Navigator.pop(ctx, isim); }, child: Text(l10n.add)) ],
        ),
      ),
    );
    if (sonuc != null && sonuc.isNotEmpty) { setState(() => _kisiler.add(Kisi(isim: sonuc))); await _tumunuKaydet(); }
  }

  Future<void> _hizliListeEkle(AppLocalizations l10n) async {
    final standalone = _getStandaloneKisi(); final isimController = TextEditingController(); String? hata;
    final sonuc = await showDialog<bool>(
      context: context, builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: Text(l10n.newClothing),
          content: TextField(controller: isimController, autofocus: true, decoration: InputDecoration(labelText: l10n.clothingName, border: const OutlineInputBorder(), errorText: hata), onChanged: (_) { if (hata != null) setDialog(() => hata = null); }),
          actions: [ TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)), FilledButton(onPressed: () { final t = isimController.text.trim(); if (t.isEmpty) { setDialog(() => hata = l10n.nameEmpty); return; } if (standalone.kiyafetler.any((k) => k.isim == t)) { setDialog(() => hata = l10n.nameExists); return; } Navigator.pop(ctx, true); }, child: Text(l10n.add)) ],
        ),
      ),
    );
    if (sonuc == true) {
      final yeniKiyafet = Kiyafet(isim: isimController.text.trim());
      for (final olcu in SettingsService.instance.tumOlculer) { yeniKiyafet.olculer[olcu] = OlcuDegeri(isim: olcu); }
      setState(() => standalone.kiyafetler.add(yeniKiyafet)); await _tumunuKaydet();
    }
  }

  // ---------- Klasör menüsü (uzun basma) ----------
  Future<void> _kisiMenu(Kisi kisi, AppLocalizations l10n) async {
    final secim = await showModalBottomSheet<String>(context: context, builder: (ctx) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(leading: const Icon(Icons.photo_camera), title: Text(kisi.fotograf == null ? l10n.addPhoto : l10n.changePhoto), onTap: () => Navigator.pop(ctx, 'foto')),
        ListTile(leading: const Icon(Icons.edit), title: Text(l10n.rename), onTap: () => Navigator.pop(ctx, 'duzenle')),
        ListTile(leading: const Icon(Icons.share), title: Text(l10n.share), onTap: () => Navigator.pop(ctx, 'paylas')),
        ListTile(leading: const Icon(Icons.delete_outline, color: Colors.red), title: Text(l10n.delete, style: const TextStyle(color: Colors.red)), onTap: () => Navigator.pop(ctx, 'sil')),
      ]),
    ));
    if (!mounted) return;
    if (secim == 'foto') {
      final foto = await fotoSec(context);
      if (foto != null && mounted) {
        final eski = kisi.fotograf;
        setState(() => kisi.fotograf = foto);
        await _tumunuKaydet();
        await FotoService.sil(eski);
      }
    }
    if(!mounted)return;
    if (secim == 'paylas') await PaylasimService.paylas(context, metin: PaylasimService.kisiMetni(kisi, l10n), ad: kisi.isim, fotolar: PaylasimService.kisiFotolari(kisi));
    if (secim == 'duzenle') await _kisiAdiDegistir(kisi, l10n);
    if (secim == 'sil') await _kisiSil(kisi, l10n);
  }

  Future<void> _kisiAdiDegistir(Kisi kisi, AppLocalizations l10n) async {
    final controller = TextEditingController(text: kisi.isim); String? hata;
    final sonuc = await showDialog<String>(
      context: context, builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: Text(l10n.rename),
          content: TextField(controller: controller, autofocus: true, decoration: InputDecoration(labelText: l10n.personName, border: const OutlineInputBorder(), errorText: hata), onChanged: (_) { if (hata != null) setDialog(() => hata = null); }),
          actions: [ TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)), FilledButton(onPressed: () { final yeni = controller.text.trim(); if (yeni.isEmpty) { setDialog(() => hata = l10n.nameEmpty); return; } if (_kisiler.any((k) => k != kisi && !k.isStandalone && k.isim == yeni)) { setDialog(() => hata = l10n.nameExists); return; } Navigator.pop(ctx, yeni); }, child: Text(l10n.save)) ],
        ),
      ),
    );
    if (sonuc != null && sonuc.isNotEmpty) {
      setState(() => kisi.isim = sonuc);
      await _tumunuKaydet();
      for (final k in kisi.kiyafetler) {
        if (k.teslimTarihi != null && k.teslimEdildi == null) { await NotificationService.instance.teslimHatirlaticisiPlanla(id: k.bildirimId, kisiIsim: kisi.isim, kiyafetIsim: k.isim, teslimTarihi: k.teslimTarihi!); }
      }
    }
  }

  Future<void> _kisiSil(Kisi kisi, AppLocalizations l10n) async {
    final onay = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: Text(l10n.deleteFolder), content: Text('"${kisi.isim}" ${l10n.confirmDelete}'),
      actions: [ TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)), FilledButton(style: FilledButton.styleFrom(backgroundColor: Colors.red), onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.delete)) ],
    ));
    if (onay == true) {
      for (final k in kisi.kiyafetler) { await NotificationService.instance.bildirimiIptalEt(k.bildirimId); }
      setState(() => _kisiler.remove(kisi));
      await _tumunuKaydet();
      await FotoService.silKisi(kisi); // önce kayıt, sonra dosyalar
    }
  }

  // ---------- Liste (bağımsız) menüsü (uzun basma) ----------
  Future<void> _listeMenu(Kiyafet kiyafet, AppLocalizations l10n) async {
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
        await _tumunuKaydet();
        await FotoService.sil(eski);
      }
    }
    if(!mounted) return;
    if (secim == 'paylas') await PaylasimService.paylas(context, metin: PaylasimService.kiyafetMetni(kiyafet, '', l10n), ad: kiyafet.isim, fotolar: PaylasimService.kiyafetFotolari(kiyafet));
    if (secim == 'duzenle') await _listeAdiDegistir(kiyafet, l10n);
    if (secim == 'sil') await _listeSil(kiyafet, l10n);
  }

  Future<void> _listeAdiDegistir(Kiyafet kiyafet, AppLocalizations l10n) async {
    final standalone = _getStandaloneKisi();
    final controller = TextEditingController(text: kiyafet.isim); String? hata;
    final sonuc = await showDialog<String>(
      context: context, builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: Text(l10n.rename),
          content: TextField(controller: controller, autofocus: true, decoration: InputDecoration(labelText: l10n.clothingName, border: const OutlineInputBorder(), errorText: hata), onChanged: (_) { if (hata != null) setDialog(() => hata = null); }),
          actions: [ TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)), FilledButton(onPressed: () { final yeni = controller.text.trim(); if (yeni.isEmpty) { setDialog(() => hata = l10n.nameEmpty); return; } if (standalone.kiyafetler.any((k) => k != kiyafet && k.isim == yeni)) { setDialog(() => hata = l10n.nameExists); return; } Navigator.pop(ctx, yeni); }, child: Text(l10n.save)) ],
        ),
      ),
    );
    if (sonuc != null && sonuc.isNotEmpty) {
      setState(() => kiyafet.isim = sonuc);
      if (kiyafet.teslimTarihi != null && kiyafet.teslimEdildi == null) { await NotificationService.instance.teslimHatirlaticisiPlanla(id: kiyafet.bildirimId, kisiIsim: '', kiyafetIsim: kiyafet.isim, teslimTarihi: kiyafet.teslimTarihi!); }
      await _tumunuKaydet();
    }
  }

  Future<void> _listeSil(Kiyafet kiyafet, AppLocalizations l10n) async {
    final onay = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: Text(l10n.delete), content: Text('"${kiyafet.isim}" ${l10n.confirmDelete}'),
      actions: [ TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)), FilledButton(style: FilledButton.styleFrom(backgroundColor: Colors.red), onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.delete)) ],
    ));
    if (onay == true) {
      await NotificationService.instance.bildirimiIptalEt(kiyafet.bildirimId);
      setState(() => _getStandaloneKisi().kiyafetler.remove(kiyafet));
      await _tumunuKaydet();
      await FotoService.silKiyafet(kiyafet);
    }
  }

  // ---------- Sıralama yardımcıları ----------
  DateTime? _enYakinTeslim(Kisi k) {
    DateTime? en;
    for (final x in k.kiyafetler) { final t = x.teslimTarihi; if (t != null && (en == null || t.isBefore(en))) en = t; }
    return en;
  }

  int _tarihKarsilastir(DateTime? a, DateTime? b) {
    if (a == null && b == null) return 0;
    if (a == null) return 1;
    if (b == null) return -1;
    return a.compareTo(b);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: TerziAppBar(
        title: Text(l10n.appName),
        actions: [
          PopupMenuButton<String>(initialValue: _filtre, icon: const Icon(Icons.filter_list), onSelected: (v) => setState(() => _filtre = v), itemBuilder: (ctx) => [ PopupMenuItem(value: 'yeni', child: Text(l10n.filterNew)), PopupMenuItem(value: 'eski', child: Text(l10n.filterOld)), PopupMenuItem(value: 'teslim', child: Text(l10n.filterDate)) ]),
          IconButton(icon: const Icon(Icons.settings), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AyarlarEkrani()))),
        ],
        altKisim: AramaKutusu(controller: _aramaController, onChanged: (v) => setState(() => _arama = v)),
      ),
      body: _yukleniyor ? const Center(child: CircularProgressIndicator()) : _buildIcerik(l10n),
      floatingActionButton: Row(
        mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FloatingActionButton.extended(heroTag: 'fab_klasor', onPressed: () => _kisiEkleDialog(l10n), icon: const Icon(Icons.create_new_folder), label: Text(l10n.folder)),
          const SizedBox(width: 12),
          FloatingActionButton.extended(heroTag: 'fab_liste', onPressed: () => _hizliListeEkle(l10n), icon: const Icon(Icons.add), label: Text(l10n.list)),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildIcerik(AppLocalizations l10n) {
    final q = _arama.trim().toLowerCase();
    bool esles(String s) => q.isEmpty || s.toLowerCase().contains(q);

    // Ana ekranda: klasörler + bağımsız listeler (klasör içindeki listeler sadece klasörün içinde görünür)
    final klasorler = _kisiler.where((k) => !k.isStandalone && esles(k.isim)).toList();
    final listeler = _getStandaloneKisi().kiyafetler.where((k) => esles(k.isim)).toList();

    if (_filtre == 'teslim') {
      klasorler.sort((a, b) => _tarihKarsilastir(_enYakinTeslim(a), _enYakinTeslim(b)));
      listeler.sort((a, b) => _tarihKarsilastir(a.teslimTarihi, b.teslimTarihi));
    } else {
      final yeniOnce = _filtre == 'yeni';
      klasorler.sort((a, b) => yeniOnce ? b.createdAt.compareTo(a.createdAt) : a.createdAt.compareTo(b.createdAt));
      listeler.sort((a, b) => yeniOnce ? b.createdAt.compareTo(a.createdAt) : a.createdAt.compareTo(b.createdAt));
    }

    final toplam = klasorler.length + listeler.length;
    if (toplam == 0) return Center(child: Text(q.isEmpty ? l10n.emptyHome : l10n.noResults));

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.85),
      itemCount: toplam,
      itemBuilder: (context, index) {
        if (index < klasorler.length) {
          final kisi = klasorler[index];
          return KisiKarti(
            kisi: kisi,
            onTap: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => KisiDetayEkrani(kisi: kisi, tumKisiler: _kisiler))); setState(() {}); await _tumunuKaydet(); },
            onLongPress: () => _kisiMenu(kisi, l10n),
          );
        }
        final kiyafet = listeler[index - klasorler.length];
        return KiyafetKarti(
          kiyafet: kiyafet,
          onTap: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => OlcuGirisEkrani(kiyafet: kiyafet, kisiIsim: ''))); setState(() {}); await _tumunuKaydet(); },
          onLongPress: () => _listeMenu(kiyafet, l10n),
        );
      },
    );
  }
}
