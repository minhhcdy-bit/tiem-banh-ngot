class PickedMedia {
  final String name;
  final String dataUrl;
  final bool isVideo;
  const PickedMedia({required this.name, required this.dataUrl, required this.isVideo});
}

Future<PickedMedia?> pickMediaFromDevice({bool video = false}) async {
  return null;
}
