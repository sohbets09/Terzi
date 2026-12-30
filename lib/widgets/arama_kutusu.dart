
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'terzi_app_bar.dart';

/// Üst çubuğun şeridinin içinde duran arama kutusu
class AramaKutusu extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  const AramaKutusu({super.key, required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => SizedBox(
        height: TerziAppBar.altYukseklik,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            textAlignVertical: TextAlignVertical.center,
            decoration: InputDecoration(
              hintText: l10n.search,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: value.text.isEmpty ? null : IconButton(icon: const Icon(Icons.close), onPressed: () { controller.clear(); onChanged(''); }),
              filled: true,
              fillColor: cs.surface,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: BorderSide.none),
            ),
          ),
        ),
      ),
    );
  }
}
