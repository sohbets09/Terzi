import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/olcu_grubu.dart';
 
class OlcuSablonuEditoru extends StatefulWidget {
  final List<OlcuGrubu> baslangicGruplari; final ValueChanged<List<OlcuGrubu>> onDegisti;
  // true: kendi içinde kaydırmaz, içeriği kadar yer kaplar (bir kaydırma alanının içine konulabilir)
  final bool shrinkWrap;
  const OlcuSablonuEditoru({super.key, required this.baslangicGruplari, required this.onDegisti, this.shrinkWrap = false});
  @override State<OlcuSablonuEditoru> createState() => _OlcuSablonuEditoruState();
}
 
class _OlcuSablonuEditoruState extends State<OlcuSablonuEditoru> {
  late List<OlcuGrubu> _gruplar;
  @override void initState() { super.initState(); _gruplar = widget.baslangicGruplari.map((g) => g.kopya()).toList(); }
  void _bildir() => widget.onDegisti(_gruplar.map((g) => g.kopya()).toList());
 
  Future<void> _yeniGrup(AppLocalizations l10n) async {
    final controller = TextEditingController(); String? hata;
    final isim = await showDialog<String>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setSt) => AlertDialog(
      title: Text(l10n.addNewGroup),
      content: TextField(controller: controller, autofocus: true, textCapitalization: TextCapitalization.words, decoration: InputDecoration(labelText: l10n.groupName, border: const OutlineInputBorder(), errorText: hata), onChanged: (_) { if (hata != null) setSt(() => hata = null); }),
      actions: [ TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)), FilledButton(onPressed: () { final t = controller.text.trim(); if (t.isEmpty) { setSt(() => hata = l10n.nameEmpty); return; } if (_gruplar.any((g) => g.isim == t)) { setSt(() => hata = l10n.groupExists); return; } Navigator.pop(ctx, t); }, child: Text(l10n.add)) ],
    )));
    if (isim != null && isim.isNotEmpty) { setState(() => _gruplar.add(OlcuGrubu(isim: isim))); _bildir(); }
  }
 
  Future<void> _grupDuzenle(OlcuGrubu grup, AppLocalizations l10n) async {
    final controller = TextEditingController(text: grup.isim); String? hata;
    final yeni = await showDialog<String>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setSt) => AlertDialog(
      title: Text(l10n.renameGroup),
      content: TextField(controller: controller, autofocus: true, decoration: InputDecoration(labelText: l10n.groupName, border: const OutlineInputBorder(), errorText: hata), onChanged: (_) { if (hata != null) setSt(() => hata = null); }),
      actions: [ TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)), FilledButton(onPressed: () { final t = controller.text.trim(); if (t.isEmpty) { setSt(() => hata = l10n.nameEmpty); return; } if (_gruplar.any((g) => g != grup && g.isim == t)) { setSt(() => hata = l10n.nameExists); return; } Navigator.pop(ctx, t); }, child: Text(l10n.save)) ],
    )));
    if (yeni != null && yeni.isNotEmpty) { setState(() => grup.isim = yeni); _bildir(); }
  }
 
  Future<void> _grupSil(OlcuGrubu grup, AppLocalizations l10n) async {
    final onay = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: Text(l10n.deleteGroup), content: Text('"${grup.isim}" (${grup.olculer.length}) - ${l10n.delete}?'),
      actions: [ TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)), FilledButton(style: FilledButton.styleFrom(backgroundColor: Colors.red), onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.delete)) ],
    ));
    if (onay == true) { setState(() => _gruplar.remove(grup)); _bildir(); }
  }
 
  Future<void> _grupAc(OlcuGrubu grup, AppLocalizations l10n) async {
    final digerOlculer = _gruplar.where((g) => g != grup).expand((g) => g.olculer).toSet();
    await showDialog(context: context, builder: (ctx) => _GrupDetayDialog(grup: grup, tumOlcuIsimleri: digerOlculer, onDegisti: () { setState(() {}); _bildir(); }));
  }
 
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final kaydirmasiz = widget.shrinkWrap;
 
    final Widget icerik = _gruplar.isEmpty
        ? Center(child: Padding(padding: EdgeInsets.symmetric(vertical: kaydirmasiz ? 32 : 0), child: Text(l10n.noMeasurementsYet, textAlign: TextAlign.center, style: TextStyle(color: colorScheme.onSurfaceVariant))))
        : GridView.builder(
            shrinkWrap: kaydirmasiz,
            physics: kaydirmasiz ? const NeverScrollableScrollPhysics() : null,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 1.3),
            itemCount: _gruplar.length, itemBuilder: (context, i) {
              final grup = _gruplar[i];
              return _GrupKarti(grup: grup, onTap: () => _grupAc(grup, l10n), onLongPress: () async {
                final secim = await showModalBottomSheet<String>(context: context, builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [ ListTile(leading: const Icon(Icons.edit), title: Text(l10n.renameGroup), onTap: () => Navigator.pop(ctx, 'duzenle')), ListTile(leading: const Icon(Icons.delete_outline, color: Colors.red), title: Text(l10n.delete, style: const TextStyle(color: Colors.red)), onTap: () => Navigator.pop(ctx, 'sil')) ])));
                if (secim == 'duzenle') await _grupDuzenle(grup, l10n);
                if (secim == 'sil') await _grupSil(grup, l10n);
              });
            },
          );
 
    return Column(
      mainAxisSize: kaydirmasiz ? MainAxisSize.min : MainAxisSize.max,
      children: [
        SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: () => _yeniGrup(l10n), icon: const Icon(Icons.create_new_folder), label: Text(l10n.addNewGroup))),
        const SizedBox(height: 12),
        if (kaydirmasiz) icerik else Expanded(child: icerik),
      ],
    );
  }
}
 
class _GrupKarti extends StatelessWidget {
  final OlcuGrubu grup; final VoidCallback onTap; final VoidCallback onLongPress;
  const _GrupKarti({required this.grup, required this.onTap, required this.onLongPress});
  @override Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, onLongPress: onLongPress, child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Row(children: [ Icon(Icons.folder, color: colorScheme.primary, size: 20), const SizedBox(width: 6), Expanded(child: Text(grup.isim, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis)) ]),
        Text('${grup.olculer.length} ${l10n.measurements}', style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant)),
      ]))),
    );
  }
}
 
class _GrupDetayDialog extends StatefulWidget {
  final OlcuGrubu grup; final Set<String> tumOlcuIsimleri; final VoidCallback onDegisti;
  const _GrupDetayDialog({required this.grup, required this.tumOlcuIsimleri, required this.onDegisti});
  @override State<_GrupDetayDialog> createState() => _GrupDetayDialogState();
}
 
class _GrupDetayDialogState extends State<_GrupDetayDialog> {
  Future<void> _olcuEkle(AppLocalizations l10n) async {
    final controller = TextEditingController(); String? hata;
    final isim = await showDialog<String>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setSt) => AlertDialog(
      title: Text('${widget.grup.isim} — ${l10n.addMeasurement}'),
      content: TextField(controller: controller, autofocus: true, decoration: InputDecoration(labelText: l10n.measurementName, border: const OutlineInputBorder(), errorText: hata), onChanged: (_) { if (hata != null) setSt(() => hata = null); }),
      actions: [ TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)), FilledButton(onPressed: () { final t = controller.text.trim(); if (t.isEmpty) { setSt(() => hata = l10n.nameEmpty); return; } if (widget.grup.olculer.contains(t) || widget.tumOlcuIsimleri.contains(t)) { setSt(() => hata = l10n.measurementExists); return; } Navigator.pop(ctx, t); }, child: Text(l10n.add)) ],
    )));
    if (isim != null && isim.isNotEmpty) { setState(() => widget.grup.olculer.add(isim)); widget.onDegisti(); }
  }
 
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(widget.grup.isim),
      content: SizedBox(width: double.maxFinite, child: widget.grup.olculer.isEmpty ? Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Text(l10n.noMeasurementsYet)) : ListView.builder(shrinkWrap: true, itemCount: widget.grup.olculer.length, itemBuilder: (ctx, i) { final olcu = widget.grup.olculer[i]; return ListTile(dense: true, title: Text(olcu), trailing: IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () { setState(() => widget.grup.olculer.removeAt(i)); widget.onDegisti(); })); })),
      actions: [ TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.close)), FilledButton.icon(onPressed: () => _olcuEkle(l10n), icon: const Icon(Icons.add), label: Text(l10n.addMeasurement)) ],
    );
  }
}