import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'ana_ekran.dart';
import 'galeri_ekrani.dart';
import 'profil_ekrani.dart';
 
class MainNavScreen extends StatefulWidget {
  const MainNavScreen({super.key});
  @override State<MainNavScreen> createState() => _MainNavScreenState();
}
 
class _MainNavScreenState extends State<MainNavScreen> {
  int _index = 0;
  int _profilSayaci = 0; // Profil sekmesine her geçişte artar: istatistikler yeniden hesaplanır
 
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ekranlar = <Widget>[const AnaEkran(), const GaleriEkrani(), ProfilEkrani(yenilemeSayaci: _profilSayaci)];
    return Scaffold(
      body: IndexedStack(index: _index, children: ekranlar),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() { _index = i; if (i == 2) _profilSayaci++; }),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.straighten), label: l10n.measurements),
          NavigationDestination(icon: const Icon(Icons.checkroom), label: l10n.gallery),
          NavigationDestination(icon: const Icon(Icons.person), label: l10n.profile),
        ],
      ),
    );
  }
}