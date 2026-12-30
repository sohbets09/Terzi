import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/kisi.dart';
import '../services/foto_service.dart';
 
class KisiKarti extends StatelessWidget {
  final Kisi kisi; final VoidCallback onTap; final VoidCallback? onLongPress;
  const KisiKarti({super.key, required this.kisi, required this.onTap, this.onLongPress});
 
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final foto = FotoService.provider(kisi.fotograf);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap, onLongPress: onLongPress,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 3,
              child: Container(
                color: colorScheme.primaryContainer,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (foto != null) Image(image: foto, fit: BoxFit.cover, gaplessPlayback: true) else Center(child: Icon(Icons.folder, size: 64, color: colorScheme.onPrimaryContainer)),
                    // Klasör olduğunu belli eden küçük rozet (listelerden ayırmak için)
                    Positioned(top: 6, left: 6, child: Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: colorScheme.primary, shape: BoxShape.circle), child: Icon(Icons.folder, size: 14, color: colorScheme.onPrimary))),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(kisi.isim, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text('${kisi.kiyafetler.length} ${l10n.list}', style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}