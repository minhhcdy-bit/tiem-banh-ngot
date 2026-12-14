import 'dart:async';
import 'dart:html' as html;
Future<List<String>> pickReferencePhotos(int count) async {
 final input=html.FileUploadInputElement()..accept='image/png,image/jpeg,image/webp'..multiple=true;
 final done=Completer<List<String>>();
 final change=input.onChange.listen((_) async {
  try {final files=input.files??[]; if(files.length>count)throw Exception('Chỉ được chọn tối đa $count ảnh.');
   final result=<String>[];
   for(final f in files){if(f.size>2097152||!['image/png','image/jpeg','image/webp'].contains(f.type))throw Exception('Chỉ nhận PNG, JPG, WEBP tối đa 2 MB/ảnh.');
    final reader=html.FileReader(); final loaded=reader.onLoadEnd.first;reader.readAsDataUrl(f);await loaded;final data=reader.result;if(data is! String||!data.startsWith('data:image/'))throw Exception('Không đọc được ảnh');result.add(data);}
   if(!done.isCompleted)done.complete(result);
  }catch(e){if(!done.isCompleted)done.completeError(e);}
 });
 final cancel=input.on['cancel'].listen((_){if(!done.isCompleted)done.complete([]);});
 input.click();try{return await done.future.timeout(const Duration(minutes:5));}finally{await change.cancel();await cancel.cancel();}
}
