import 'dart:convert';
const ngotPressKey = 'press.articles';
const ngotPressDefaults = <Map<String,dynamic>>[
  {'id': 'press-1', 'source': 'Thanh Niên', 'title': 'Độc đáo bánh kem điêu khắc của cô gái 9X quê Cà Mau', 'url': 'https://thanhnien.vn/doc-dao-banh-kem-dieu-khac-cua-co-gai-9x-que-ca-mau-1851392588.htm', 'image': 'assets/images/press_thanh_nien.png', 'fallback': 'https://thanhnien.mediacdn.vn/Uploaded/duyphuc/2021_10_19/anh-2-9157.png', 'logo': '', 'visible': true, 'pin': 0, 'x': 0, 'y': 0, 'zoom': 1},
  {'id': 'press-2', 'source': 'VietnamNet', 'title': '9X Cà Mau làm bánh kem hình tôm, cua, cá', 'url': 'https://vietnamnet.vn/9x-ca-mau-lam-banh-kem-hinh-tom-cua-ca-nhieu-nguoi-ngo-ngang-817534.html', 'image': 'assets/images/press_vietnamnet.jpg', 'fallback': 'https://vnn-imgs-f.vgcloud.vn/2022/02/22/07/6-1.jpg', 'logo': '', 'visible': true, 'pin': 0, 'x': 0, 'y': 0, 'zoom': 1},
  {'id': 'press-3', 'source': 'Dân Việt', 'title': 'Bỏ ngành tài chính, 9X thành công với nghề nặn cua, cá', 'url': 'https://danviet.vn/bo-nganh-tai-chinh-9x-ca-mau-thanh-cong-voi-nghe-nan-cua-ca-20211120232320249-d987833.html', 'image': 'assets/images/press_dan_viet.jpeg', 'fallback': 'https://danviet.ex-cdn.com/files/f1/296231569849192448/2021/11/20/img20211114153320-16374243367441301669600-16374249177191074615606.jpeg', 'logo': '', 'visible': true, 'pin': 0, 'x': 0, 'y': 0, 'zoom': 1},
  {'id': 'press-4', 'source': 'Báo Cà Mau', 'title': 'Nghệ thuật điêu khắc bánh kem', 'url': 'https://baocamau.vn/nghe-thuat-dieu-khac-banh-kem-a1910.html', 'image': 'assets/images/press_ca_mau.webp', 'fallback': '', 'logo': '', 'visible': true, 'pin': 0, 'x': 0, 'y': 0, 'zoom': 1},
];
bool ngotPressUrl(String v) {final u=Uri.tryParse(v);return u!=null && u.scheme=='https' && u.host.isNotEmpty && u.userInfo.isEmpty;}
List<Map<String,dynamic>> ngotPressRows(String? raw) {
  if(raw!=null){try{final v=jsonDecode(raw);if(v is List)return v.whereType<Map>().map((r)=>Map<String,dynamic>.from(r)).toList();}catch(_) {}}
  return ngotPressDefaults.map((r)=>Map<String,dynamic>.from(r)).toList();
}
List<Map<String,dynamic>> ngotPressOrdered(List<Map<String,dynamic>> rows){final indexed=rows.asMap().entries.toList();indexed.sort((a,b){final n=((b.value['pin'] as num?)??0).compareTo((a.value['pin'] as num?)??0);return n!=0?n:a.key.compareTo(b.key);});return indexed.map((e)=>e.value).toList();}
