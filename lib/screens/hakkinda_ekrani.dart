import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_localizations.dart';
import '../services/tema_paleti.dart';
import '../widgets/terzi_app_bar.dart';

/// Sürüm yazısı. pubspec.yaml içindeki "version" ile aynı tutulmalı.
const String uygulamaSurumu = '1.0.0';

// ==================== BURAYI KENDİN DOLDUR ====================
// Aşağıdaki tırnakların içine kendi bilgilerini yaz. Boş ('') bıraktığın satır ekranda görünmez.
// Hepsi boşsa "Geliştirici" kartı hiç görünmez. Kullanıcı satıra dokununca bilgi kopyalanır.
const String gelistiriciAdi = 'Seyyidmuhammed Yomudov';
const String gelistiriciTelefon = '+99364550631';
const String gelistiriciTelegram = '+99364550631'; // Telegram numarası veya @kullanici
const String gelistiriciWhatsapp = '+99364550631'; // WhatsApp numarası
const String gelistiriciEposta = 'seyit550631@gmail.com';

// Not: dil değişince not da değişsin diye her dil için ayrı yazılır. Boş bırakılan dil için 'tk' gösterilir.
const Map<String, String> gelistiriciNot = {
  'tk': 'Pikirleriňiz we teklipleriňiz biziň üçin gymmatly. Täze wersiýalardan habarly bolmak üçin habarlaşyp duruň. Bizi saýlanyňyz üçin köp sag boluň!',
  'tr': 'Görüş ve önerileriniz bizim için çok değerli. Yeni sürümlerden haberdar olmak için iletişimde kalın. Bizi tercih ettiğiniz için teşekkür ederiz!',
  'ru': 'Ваши отзывы и предложения очень важны для нас. Оставайтесь на связи, чтобы узнавать о новых версиях. Спасибо, что выбрали нас!',
  'en': 'Your feedback and suggestions mean a lot to us. Stay in touch to hear about new versions. Thank you for choosing us!',
};
// ==============================================================

class HakkindaEkrani extends StatelessWidget {
  const HakkindaEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final renkler = TemaRenkleri.of(context);

    return Scaffold(
      appBar: TerziAppBar(title: Text(l10n.aboutApp)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
        children: [
          Center(
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(gradient: renkler.gradyan, borderRadius: BorderRadius.circular(26)),
              child: const Icon(Icons.checkroom, size: 54, color: Colors.white),
            ),
          ),
          const SizedBox(height: 14),
          Text(l10n.appName, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('${l10n.version} $uygulamaSurumu', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant)),
          const SizedBox(height: 20),
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(padding: const EdgeInsets.all(16), child: Text(l10n.aboutDesc, style: const TextStyle(fontSize: 15, height: 1.4))),
          ),
          if (_gelistiriciVar) ...[
            _gelistiriciKarti(context, cs, l10n),
            const SizedBox(height: 12),
          ],
          Card(
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _satir(cs, Icons.wifi_off, l10n.aboutOffline, l10n.aboutOfflineDesc),
                const Divider(height: 1),
                _satir(cs, Icons.backup_outlined, l10n.aboutBackup, l10n.aboutBackupDesc),
                const Divider(height: 1),
                _satir(cs, Icons.notifications_active_outlined, l10n.aboutReminder, l10n.aboutReminderDesc),
                const Divider(height: 1),
                _satir(cs, Icons.bar_chart, l10n.aboutStats, l10n.aboutStatsDesc),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static bool get _gelistiriciVar =>
      [gelistiriciAdi, gelistiriciTelefon, gelistiriciTelegram, gelistiriciWhatsapp, gelistiriciEposta, ...gelistiriciNot.values].any((e) => e.trim().isNotEmpty);

  Widget _gelistiriciKarti(BuildContext context, ColorScheme cs, AppLocalizations l10n) {
    final satirlar = <Widget>[];
    void ekle(IconData ikon, String baslik, String deger, {bool kopyala = true}) {
      if (deger.trim().isEmpty) return;
      if (satirlar.isNotEmpty) satirlar.add(const Divider(height: 1));
      satirlar.add(ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        leading: Icon(ikon, color: cs.primary),
        title: Text(deger, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: baslik.isEmpty ? null : Text(baslik),
        onTap: !kopyala
            ? null
            : () async {
                await Clipboard.setData(ClipboardData(text: deger));
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.copied)));
              },
      ));
    }

    ekle(Icons.person_outline, l10n.aboutDeveloper, gelistiriciAdi);
    ekle(Icons.phone, l10n.phone, gelistiriciTelefon);
    ekle(Icons.send_outlined, 'Telegram', gelistiriciTelegram);
    ekle(Icons.chat_outlined, 'WhatsApp', gelistiriciWhatsapp);
    ekle(Icons.mail_outline, 'E-mail', gelistiriciEposta);
    final dil = Localizations.localeOf(context).languageCode;
    final not = (gelistiriciNot[dil] ?? '').trim().isNotEmpty ? gelistiriciNot[dil]! : (gelistiriciNot['tk'] ?? '');

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        ...satirlar,
        // Teşekkür notu: seçili dile göre değişir, renkli zeminde kalp ile gösterilir
        if (not.trim().isNotEmpty)
          Container(
            width: double.infinity,
            color: cs.primaryContainer.withValues(alpha: 0.5),
            padding: const EdgeInsets.all(16),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.favorite, size: 20, color: cs.primary),
              const SizedBox(width: 12),
              Expanded(child: Text(not, style: const TextStyle(fontSize: 14, height: 1.4))),
            ]),
          ),
      ]),
    );
  }

  Widget _satir(ColorScheme cs, IconData ikon, String baslik, String aciklama) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(12)),
        child: Icon(ikon, size: 22, color: cs.onPrimaryContainer),
      ),
      title: Text(baslik, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(aciklama),
    );
  }
}
