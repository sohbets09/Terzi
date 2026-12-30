import 'package:flutter/material.dart';
import 'l10n/app_localizations.dart';
import 'screens/main_nav_screen.dart';
import 'screens/onboarding_ekrani.dart';
import 'services/foto_service.dart';
import 'services/notification_service.dart';
import 'services/settings_service.dart';
import 'services/tema_paleti.dart';
import 'widgets/terzi_arka_plan.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SettingsService.instance.yukle();
  await FotoService.init();
  await FotoService.eskiFotolariTasi(); // eski (base64) fotoğrafları dosyaya taşır; sadece bir kez iş yapar
  await NotificationService.instance.init();
  runApp(const TerziApp());
}

class TerziApp extends StatelessWidget {
  const TerziApp({super.key});

  ThemeData _tema(TemaPaleti palet, Brightness parlaklik) {
    // Tüm ekranların üst çubuğu: alt köşeleri yuvarlak
    const ustCubukSekli = RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)));
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: palet.seed, brightness: parlaklik),
      extensions: [TemaRenkleri(koyu: palet.koyu, acik: palet.acik)],
      // Ekran arka planı şeffaf: altında silik terzi çizgileri görünür (TerziArkaPlan, sayfa geçişi ile eklenir)
      scaffoldBackgroundColor: Colors.transparent,
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: TerziSayfaGecisi(),
        TargetPlatform.iOS: TerziSayfaGecisi(),
        TargetPlatform.windows: TerziSayfaGecisi(),
        TargetPlatform.macOS: TerziSayfaGecisi(),
        TargetPlatform.linux: TerziSayfaGecisi(),
        TargetPlatform.fuchsia: TerziSayfaGecisi(),
      }),
      appBarTheme: AppBarTheme(backgroundColor: palet.koyu, foregroundColor: Colors.white, centerTitle: true, elevation: 2, toolbarHeight: 60, shape: ustCubukSekli),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = SettingsService.instance;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final palet = TemaPaleti.al(settings.temaRengi);
        return MaterialApp(
          // Sadece yedek geri yüklenince tüm uygulama baştan kurulur.
          key: ValueKey(settings.yenilemeSayaci),
          onGenerateTitle: (context) => AppLocalizations.of(context)!.appName,
          debugShowCheckedModeBanner: false,
          theme: _tema(palet, Brightness.light),
          darkTheme: _tema(palet, Brightness.dark),
          themeMode: settings.themeMode,
          locale: settings.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: settings.onboardingTamamlandi ? const MainNavScreen() : const OnboardingEkrani(),
        );
      },
    );
  }
}