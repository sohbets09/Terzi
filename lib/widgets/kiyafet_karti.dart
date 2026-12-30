import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/kiyafet.dart';
import '../services/foto_service.dart';
 
class KiyafetKarti extends StatelessWidget {
  final Kiyafet kiyafet; final VoidCallback onTap; final VoidCallback? onLongPress;
  const KiyafetKarti({super.key, required this.kiyafet, required this.onTap, this.onLongPress});
 
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final foto = FotoService.provider(kiyafet.fotograf);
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
                color: colorScheme.secondaryContainer,
                child: Stack(
                  children: [
                    if (foto != null) Positioned.fill(child: Image(image: foto, fit: BoxFit.cover, gaplessPlayback: true)) else Center(child: Icon(Icons.checkroom, size: 64, color: colorScheme.onSecondaryContainer)),
                    if (kiyafet.teslimEdildi != null)
                      Positioned(top: 6, right: 6, child: _teslimEdildiRozeti())
                    else if (kiyafet.teslimTarihi != null)
                      Positioned(top: 6, right: 6, child: _teslimRozeti(l10n)),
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
                    Text(kiyafet.isim, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(kiyafet.olculer.isEmpty ? l10n.noMeasurements : '${kiyafet.doluOlcuSayisi}/${kiyafet.olculer.length} ${l10n.measurements}', style: TextStyle(fontSize: 11, color: colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
 
  /// Teslim edilmiş liste: yeşil yuvarlak içinde onay işareti
  Widget _teslimEdildiRozeti() {
    return Container(
      width: 38, height: 38, alignment: Alignment.center,
      decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
      child: const Icon(Icons.check, color: Colors.white, size: 22),
    );
  }
 
  /// Yuvarlak rozet: kalan gün sayısı + "g" (örn. 5g, 0g, -2g)
  /// Kırmızı: gecikmiş, turuncu: bugün/yarın, yeşil: daha var
  Widget _teslimRozeti(AppLocalizations l10n) {
    final kalan = kiyafet.kalanGun!;
    final Color bg = kalan < 0 ? Colors.red : (kalan <= 1 ? Colors.orange : Colors.green);
    return Container(
      width: 38, height: 38, padding: const EdgeInsets.all(3), alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: FittedBox(fit: BoxFit.scaleDown, child: Text('$kalan${l10n.dayShort}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
    );
  }
}