class OlcuGrubu {
  String isim;
  List<String> olculer;

  OlcuGrubu({required this.isim, List<String>? olculer})
      : olculer = olculer ?? [];

  OlcuGrubu kopya() => OlcuGrubu(isim: isim, olculer: List.from(olculer));
}