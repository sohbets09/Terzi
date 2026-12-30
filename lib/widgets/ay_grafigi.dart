import 'dart:math' as math;
import 'package:flutter/material.dart';
 
/// Basit sütun grafiği (ek paket gerektirmez). Bir sütuna dokununca onSec çağrılır.
class AyGrafigi extends StatelessWidget {
  final List<String> etiketler;
  final List<double> degerler;
  final int seciliIndex;
  final ValueChanged<int> onSec;
  final String Function(double) bicim;
 
  const AyGrafigi({super.key, required this.etiketler, required this.degerler, required this.seciliIndex, required this.onSec, required this.bicim});
 
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final maks = degerler.fold<double>(0, (a, b) => math.max(a, b));
    const barYuksekligi = 110.0;
 
    return SizedBox(
      height: 170,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < degerler.length; i++)
            Expanded(
              child: InkWell(
                onTap: () => onSec(i),
                borderRadius: BorderRadius.circular(8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SizedBox(
                      height: 16,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(degerler[i] == 0 ? '' : bicim(degerler[i]), style: TextStyle(fontSize: 11, fontWeight: i == seciliIndex ? FontWeight.bold : FontWeight.normal)),
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      height: (degerler[i] <= 0 || maks <= 0) ? 2 : math.max(4, barYuksekligi * degerler[i] / maks),
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: i == seciliIndex ? cs.primary : cs.primary.withValues(alpha: 0.35),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(etiketler[i], style: TextStyle(fontSize: 11, fontWeight: i == seciliIndex ? FontWeight.bold : FontWeight.normal)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}