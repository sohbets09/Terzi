import 'package:flutter/material.dart';
import '../services/tema_paleti.dart';

/// Tüm ekranlarda aynı yükseklikte üst çubuk (profildeki gibi): üstte başlık satırı, altında yuvarlak şerit.
/// Alt köşeler yuvarlak. Şeridin içine istenirse bir şey konur (örn. arama kutusu). Tema renginin gradyanı ile boyanır.
class TerziAppBar extends StatelessWidget implements PreferredSizeWidget {
  static const double ustYukseklik = 60;
  static const double altYukseklik = 70;
  static const double koseYaricapi = 28;

  final Widget title;
  final List<Widget>? actions;
  final Widget? altKisim;
  const TerziAppBar({super.key, required this.title, this.actions, this.altKisim});

  @override
  Size get preferredSize => const Size.fromHeight(ustYukseklik + altYukseklik);

  @override
  Widget build(BuildContext context) {
    final renkler = TemaRenkleri.of(context);
    const sekil = RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(koseYaricapi)),
    );
    return AppBar(
      title: title,
      actions: actions,
      toolbarHeight: ustYukseklik,
      shape: sekil,
      clipBehavior: Clip.antiAlias,
      scrolledUnderElevation: 2,
      surfaceTintColor: Colors.transparent,
      flexibleSpace: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(koseYaricapi)),
        child: Container(decoration: BoxDecoration(gradient: renkler.gradyan)),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(altYukseklik),
        child: SizedBox(height: altYukseklik, child: altKisim),
      ),
    );
  }
}
