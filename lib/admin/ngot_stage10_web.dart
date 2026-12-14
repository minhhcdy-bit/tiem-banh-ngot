import 'dart:html' as html;
import 'dart:typed_data';
import 'dart:convert';
import 'dart:math' as math;
html.AudioElement? _audio;
Future<void> ngotSound() async {
  if (_audio == null) {
    const count=4000;
    final data=ByteData(44+count*2);
    void str(int offset,String s){for(var i=0;i<s.length;i++){data.setUint8(offset+i,s.codeUnitAt(i));}}
    str(0,'RIFF');data.setUint32(4,36+count*2,Endian.little);str(8,'WAVE');str(12,'fmt ');data.setUint32(16,16,Endian.little);data.setUint16(20,1,Endian.little);data.setUint16(22,1,Endian.little);data.setUint32(24,8000,Endian.little);data.setUint32(28,16000,Endian.little);data.setUint16(32,2,Endian.little);data.setUint16(34,16,Endian.little);str(36,'data');data.setUint32(40,count*2,Endian.little);
    for(var i=0;i<count;i++){data.setInt16(44+i*2,(math.sin(i*2*math.pi*660/8000)*10000*(1-i/count)).round(),Endian.little);}
    _audio=html.AudioElement('data:audio/wav;base64,${base64Encode(data.buffer.asUint8List())}');
  }
  _audio!.currentTime=0;await _audio!.play();
}
void ngotDownload(Uint8List bytes,String name){final url=html.Url.createObjectUrlFromBlob(html.Blob([bytes],'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'));final a=html.AnchorElement(href:url)..download=name;html.document.body?.append(a);a.click();a.remove();Future<void>.delayed(const Duration(seconds:5),()=>html.Url.revokeObjectUrl(url));}
