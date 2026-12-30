import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;
 
/// Tarayıcıda dosyayı "İndirilenler" klasörüne indirir.
void webIndir(Uint8List bytes, String ad) {
  final blob = web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: 'application/octet-stream'));
  final url = web.URL.createObjectURL(blob);
  final a = web.document.createElement('a') as web.HTMLAnchorElement;
  a.href = url;
  a.download = ad;
  web.document.body!.appendChild(a);
  a.click();
  a.remove();
  web.URL.revokeObjectURL(url);
}