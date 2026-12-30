import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../l10n/app_localizations.dart';
import '../screens/foto_duzenle_ekran.dart';
import '../services/foto_service.dart';

/// Fotoğrafın gösterileceği yerin şekli. Seçilen fotoğraf bu şekle göre yerleştirilir.
/// kart  = klasör / liste kartı (yatık dikdörtgen), kare = alt paneldeki kare kutu, daire = profil
enum FotoSekli { kart, kare, daire }

/// Kamera / galeri seçtirir, fotoğrafı yerleştirme ekranında ayarlatır, kaydeder ve kayıt değerini döndürür
/// (Android'de "f:dosya.jpg", web'de base64). İptal/hata olursa null.
Future<String?> fotoSec(BuildContext context, {double genislik = 800, int kalite = 70, FotoSekli sekil = FotoSekli.kart}) async {
  final l10n = AppLocalizations.of(context)!;
  final kaynak = await showModalBottomSheet<ImageSource>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(leading: const Icon(Icons.photo_camera), title: Text(l10n.takeWithCamera), onTap: () => Navigator.pop(ctx, ImageSource.camera)),
        ListTile(leading: const Icon(Icons.photo_library), title: Text(l10n.chooseFromGallery), onTap: () => Navigator.pop(ctx, ImageSource.gallery)),
      ]),
    ),
  );
  if (kaynak == null) return null;
  try {
    final picked = await ImagePicker().pickImage(source: kaynak, maxWidth: genislik, imageQuality: kalite);
    if (picked == null) return null;
    final Uint8List bytes = await picked.readAsBytes();
    if (!context.mounted) return null;

    final (oran, cikis) = switch (sekil) {
      FotoSekli.kart => (1.4, 700),
      FotoSekli.kare => (1.0, 800),
      FotoSekli.daire => (1.0, 400),
    };
    final Uint8List? sonuc = await Navigator.push<Uint8List>(
      context,
      MaterialPageRoute(builder: (_) => FotoDuzenleEkrani(bytes: bytes, oran: oran, daire: sekil == FotoSekli.daire, cikisGenislik: cikis)),
    );
    if (sonuc == null) return null;
    return await FotoService.kaydet(sonuc);
  } catch (_) {
    return null;
  }
}
