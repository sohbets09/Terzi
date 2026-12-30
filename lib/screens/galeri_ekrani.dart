

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_localizations.dart';
import '../services/foto_service.dart';
import '../widgets/terzi_app_bar.dart';

class GaleriEkrani extends StatefulWidget {
  const GaleriEkrani({super.key});
  @override State<GaleriEkrani> createState() => _GaleriEkraniState();
}

class _GaleriEkraniState extends State<GaleriEkrani> {
  static const _key = 'galeri_fotograflar';
  List<String> _fotograflar = []; bool _yukleniyor = true;

  @override void initState() { super.initState(); _yukle(); }
  Future<void> _yukle() async { final p = await SharedPreferences.getInstance(); final liste = p.getStringList(_key) ?? []; if (!mounted) return; setState(() { _fotograflar = liste; _yukleniyor = false; }); }
  Future<void> _kaydet() async { final p = await SharedPreferences.getInstance(); await p.setStringList(_key, _fotograflar); }

  Future<void> _kaynakSec(AppLocalizations l10n) async {
    final source = await showModalBottomSheet<ImageSource>(context: context, builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [ ListTile(leading: const Icon(Icons.photo_camera), title: Text(l10n.takeWithCamera), onTap: () => Navigator.pop(ctx, ImageSource.camera)), ListTile(leading: const Icon(Icons.photo_library), title: Text(l10n.selectMultipleFromGallery), onTap: () => Navigator.pop(ctx, ImageSource.gallery)) ])));
    if (source == null) return; await _fotografEkle(source);
  }

  Future<void> _fotografEkle(ImageSource source) async {
    try {
      final picker = ImagePicker();
      if (source == ImageSource.gallery) {
        final picked = await picker.pickMultiImage(maxWidth: 900, imageQuality: 75); if (picked.isEmpty) return;
        for (final file in picked) { final bytes = await file.readAsBytes(); _fotograflar.add(await FotoService.kaydet(bytes)); }
      } else {
        final picked = await picker.pickImage(source: source, maxWidth: 900, imageQuality: 75); if (picked == null) return;
        final bytes = await picked.readAsBytes(); _fotograflar.add(await FotoService.kaydet(bytes));
      }
      setState(() {}); await _kaydet();
    } catch (e) { if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'))); }
  }

  Future<void> _fotografSil(int index, AppLocalizations l10n) async {
    final onay = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: Text(l10n.deletePhoto), content: Text(l10n.deletePhotoConfirm),
      actions: [ TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)), FilledButton(style: FilledButton.styleFrom(backgroundColor: Colors.red), onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.delete)) ],
    ));
    if (onay == true) {
      final ref = _fotograflar[index];
      setState(() => _fotograflar.removeAt(index));
      await _kaydet();
      await FotoService.sil(ref);
    }
  }

  // Fotoğrafa dokununca büyür (ölçü ekranındaki gibi): iki parmakla yakınlaştırılır
  void _buyut(int index, AppLocalizations l10n) {
    final p = FotoService.provider(_fotograflar[index]);
    if (p == null) return;
    showDialog(context: context, builder: (ctx) => Dialog(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Flexible(child: InteractiveViewer(child: Image(image: p))),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Wrap(alignment: WrapAlignment.end, spacing: 8, children: [
            TextButton.icon(onPressed: () { Navigator.pop(ctx); _fotografSil(index, l10n); }, icon: const Icon(Icons.delete_outline, color: Colors.red), label: Text(l10n.delete, style: const TextStyle(color: Colors.red))),
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.close)),
          ]),
        ),
      ]),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: TerziAppBar(title: Text(l10n.gallery)),
      body: _yukleniyor ? const Center(child: CircularProgressIndicator()) : _fotograflar.isEmpty ? _bosDurum(context, l10n) : GridView.builder(
        padding: const EdgeInsets.all(12), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 8, mainAxisSpacing: 8),
        itemCount: _fotograflar.length, itemBuilder: (context, i) {
          final p = FotoService.provider(_fotograflar[i]);
          return GestureDetector(
            onTap: () => _buyut(i, l10n),
            onLongPress: () => _fotografSil(i, l10n),
            child: ClipRRect(borderRadius: BorderRadius.circular(12), child: p != null ? Image(image: p, fit: BoxFit.cover, gaplessPlayback: true) : Container(color: Colors.black12, child: const Icon(Icons.broken_image))),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _kaynakSec(l10n), icon: const Icon(Icons.add_photo_alternate), label: Text(l10n.addPhoto)),
    );
  }

  Widget _bosDurum(BuildContext context, AppLocalizations l10n) {
    return Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [ Icon(Icons.photo_library_outlined, size: 120, color: Theme.of(context).colorScheme.primary), const SizedBox(height: 24), Text(l10n.noPhotos, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)) ])));
  }
}
