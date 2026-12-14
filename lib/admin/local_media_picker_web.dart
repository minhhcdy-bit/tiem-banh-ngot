import 'dart:async';
import 'dart:html' as html;

class PickedMedia {
  final String name;
  final String dataUrl;
  final bool isVideo;
  const PickedMedia({required this.name, required this.dataUrl, required this.isVideo});
}

Future<PickedMedia?> pickMediaFromDevice({bool video = false}) async {
  final input = html.FileUploadInputElement();
  input.accept = video ? 'video/*' : 'image/*,video/*';
  input.multiple = false;
  input.click();

  final completer = Completer<PickedMedia?>();
  input.onChange.first.then((_) {
    final file = input.files?.isNotEmpty == true ? input.files!.first : null;
    if (file == null) {
      completer.complete(null);
      return;
    }
    final reader = html.FileReader();
    reader.readAsDataUrl(file);
    reader.onLoad.first.then((_) {
      completer.complete(
        PickedMedia(
          name: file.name,
          dataUrl: reader.result as String,
          isVideo: file.type.startsWith('video/'),
        ),
      );
    });
    reader.onError.first.then((_) => completer.complete(null));
  });

  return completer.future;
}
