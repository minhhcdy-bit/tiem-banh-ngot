import 'ngot_visual_scope.dart';
import 'ngot_media.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const ngotCmsFields = <String, (String, String, String)>{
  "home.about.label": ("Trang chủ", "Nhãn giới thiệu", "VỀ NGỌT"),
  "home.about.title": ("Trang chủ", "Tiêu đề giới thiệu", "Mỗi chiếc bánh, một câu chuyện riêng."),
  "home.about.body": ("Trang chủ", "Mô tả giới thiệu", "Bánh thiết kế dành cho những khoảnh khắc đặc biệt."),
  "home.contact.label": ("Trang chủ", "Nhãn liên hệ", "LIÊN HỆ"),
  "home.contact.title": ("Trang chủ", "Tiêu đề liên hệ trang chủ", "NGỌT – CUSTOM CAKE"),
  "home.contact.body": ("Trang chủ", "Mô tả liên hệ trang chủ", "Thông tin liên hệ sẽ được cập nhật."),
  "home.collection.eyebrow": ("Trang chủ", "Slogan bộ sưu tập", "HANDCRAFTED WITH LOVE"),
  "home.card.birthday.name": ("Trang chủ", "Tên thẻ Bánh sinh nhật", "Bánh sinh nhật"),
  "home.card.birthday.cta": ("Trang chủ", "Nút khám phá – Bánh sinh nhật", "Khám phá"),
  "home.card.event.name": ("Trang chủ", "Tên thẻ Bánh sự kiện", "Bánh sự kiện"),
  "home.card.event.cta": ("Trang chủ", "Nút khám phá – Bánh sự kiện", "Khám phá"),
  "home.card.custom.name": ("Trang chủ", "Tên thẻ Bánh thiết kế", "Bánh thiết kế"),
  "home.card.custom.cta": ("Trang chủ", "Nút khám phá – Bánh thiết kế", "Khám phá"),
  "footer.brand": ("Trang chủ", "Tên thương hiệu chân trang", "NGỌT"),
  "footer.subbrand": ("Trang chủ", "Dòng chữ chân trang", "CUSTOM CAKE"),
  "footer.copyright": ("Trang chủ", "Bản quyền chân trang", "© 2026 NGỌT – CUSTOM CAKE"),

  "hero.eyebrow": ("Trang chủ", "Dòng chữ nhỏ", "DÀNH CHO NHỮNG KHOẢNH KHẮC ĐẶC BIỆT"),
  "hero.title": ("Trang chủ", "Tiêu đề chính", "Ngọt ngào trong\ntừng khoảnh khắc."),
  "hero.subtitle": ("Trang chủ", "Mô tả chính", "Mỗi chiếc bánh, một câu chuyện riêng."),
  "hero.cta": ("Trang chủ", "Nút đặt bánh", "Đặt bánh ngay"),
  "home.collection.title": ("Trang chủ", "Tiêu đề bộ sưu tập", "Bộ sưu tập của Ngọt"),
  "home.collection.subtitle": ("Trang chủ", "Mô tả bộ sưu tập", "Khám phá những chiếc bánh dành riêng cho bạn."),
  "footer.tagline": ("Trang chủ", "Khẩu hiệu cuối trang", "Ngọt ngào trong từng khoảnh khắc."),
  "about.title": ("Về Ngọt", "Tiêu đề câu chuyện", "Câu chuyện của Ngọt"),
  "about.tagline": ("Về Ngọt", "Khẩu hiệu", "Ngọt ngào trong từng khoảnh khắc."),
  "about.story": ("Về Ngọt", "Câu chuyện thương hiệu", "Ra đời từ cuối năm 2019 tại Cà Mau, Ngọt – CUSTOM CAKE mang trong mình mong muốn biến những chiếc bánh thành món quà lưu giữ cảm xúc và những kỷ niệm đáng nhớ."),
  "about.cta": ("Về Ngọt", "Nút khám phá", "Khám phá hành trình của Ngọt →"),
  "about.brand.label": ("Về Ngọt", "Nhãn thương hiệu", "VỀ THƯƠNG HIỆU"),
  "about.brand.p1": ("Về Ngọt", "Giới thiệu thương hiệu 1", "Ngọt bắt đầu từ năm 2019, ở một góc nhỏ của Cà Mau, với một ý nghĩ giản dị: mỗi chiếc bánh nên mang theo câu chuyện của người đặt nó."),
  "about.brand.p2": ("Về Ngọt", "Giới thiệu thương hiệu 2", "Từ chiếc bánh cá khô bổi đầu tiên, một món quê được nặn bằng kem, Ngọt hiểu rằng khách không chỉ tìm một chiếc bánh đẹp. Khách tìm một cách để nói điều khó nói thành lời: lời chúc dành cho mẹ, lời hẹn với người thương, niềm vui ngày con tròn tuổi."),
  "about.brand.p3": ("Về Ngọt", "Giới thiệu thương hiệu 3", "Ở Ngọt, chiếc bánh không thuộc về riêng ai. Có người đứng ở quầy, lắng nghe khách kể, ghi lại từng màu, từng chữ. Có người thức sớm nhóm lò, nướng những lớp bánh đầu ngày. Có người đánh kem, chà láng, kiên nhẫn đến khi mặt bánh mịn như lụa. Có người nặn từng cánh hoa, từng nhân vật nhỏ xíu. Có người cẩn thận đặt bánh vào hộp, thắt nơ, gửi đi. Và có những người lặng lẽ phía sau, để mọi việc luôn được chu toàn."),
  "about.brand.p4": ("Về Ngọt", "Giới thiệu thương hiệu 4", "Mỗi chiếc bánh rời Ngọt là kết quả của nhiều đôi tay như thế: tỉ mỉ, lặng lẽ và thương nghề."),
  "about.brand.p5": ("Về Ngọt", "Giới thiệu thương hiệu 5", "Bảy năm qua, Ngọt được kể lại qua hàng nghìn chiếc bánh mỗi năm. Điều Ngọt giữ gìn nhất vẫn là khoảnh khắc khách mở hộp và mỉm cười."),
  "about.brand.p6": ("Về Ngọt", "Giới thiệu thương hiệu 6", "Nay, Ngọt mở thêm một ô cửa, tiembanhngot.vn, để khách ghé xem những câu chuyện đã được kể, và kể cho Ngọt nghe câu chuyện tiếp theo."),
  "about.brand.closing": ("Về Ngọt", "Câu kết thương hiệu", "Mỗi chiếc bánh, một câu chuyện ngọt ngào."),
  "about.categories": ("Về Ngọt", "Tiêu đề danh mục", "Đa dạng cho mọi khoảnh khắc"),
  "about.categories.label": ("Về Ngọt", "Nhãn danh mục", "SẢN PHẨM CỦA NGỌT"),
  "contact.title": ("Liên hệ", "Tiêu đề liên hệ", "Hẹn gặp bạn tại Ngọt"),
  "contact.subtitle": ("Liên hệ", "Mô tả liên hệ", "Nơi những ý tưởng ngọt ngào trở thành hiện thực."),
  "collection.label": ("Bộ sưu tập", "Nhãn", "BỘ SƯU TẬP NGỌT"),
  "collection.title": ("Bộ sưu tập", "Tiêu đề", "Danh mục bánh"),
  "collection.subtitle": ("Bộ sưu tập", "Mô tả", "Khám phá những mẫu bánh được yêu thích nhất tại Ngọt."),
  "collection.cta": ("Bộ sưu tập", "Nút khám phá", "Khám phá ngay →"),
  "collection.quote": ("Bộ sưu tập", "Lời nhắc báo giá", "Liên hệ Ngọt để xác nhận mẫu bánh và báo giá."),
  "press.label": ("Báo chí", "Nhãn", "BÁO CHÍ & TRUYỀN THÔNG"),
  "press.title": ("Báo chí", "Tiêu đề", "Ngọt qua góc nhìn báo chí"),
  "press.subtitle": ("Báo chí", "Mô tả", "Hành trình đam mê, sáng tạo và nghệ thuật làm bánh."),
  "policy.line.0": ("Chính sách", "Đoạn 1", "CHÍNH SÁCH GIAO HÀNG"),
  "policy.line.1": ("Chính sách", "Đoạn 2", "TIỆM BÁNH NGỌT"),
  "policy.line.2": ("Chính sách", "Đoạn 3", "Ngọt gửi bánh tận tay – Trao trọn vị ngọt yêu thương."),
  "policy.line.3": ("Chính sách", "Đoạn 4", "1. Phạm vi giao hàng"),
  "policy.line.4": ("Chính sách", "Đoạn 5", "Tiệm bánh Ngọt hiện hỗ trợ giao bánh trong khu vực nội ô thành phố Cà Mau thông qua các đơn vị vận chuyển thứ ba."),
  "policy.line.5": ("Chính sách", "Đoạn 6", "Phạm vi áp dụng: Nội ô thành phố Cà Mau."),
  "policy.line.6": ("Chính sách", "Đoạn 7", "Khoảng cách hỗ trợ: Tối đa 5 km, tính từ địa chỉ Tiệm bánh Ngọt đến địa chỉ nhận bánh."),
  "policy.line.7": ("Chính sách", "Đoạn 8", "Đối với các địa chỉ ngoài phạm vi trên, khách hàng vui lòng liên hệ Ngọt để được kiểm tra và xác nhận khả năng giao hàng."),
  "policy.line.8": ("Chính sách", "Đoạn 9", "2. Chính sách phí giao hàng"),
  "policy.line.9": ("Chính sách", "Đoạn 10", "Đơn hàng từ 300.000đ"),
  "policy.line.10": ("Chính sách", "Đoạn 11", "0đ – FREESHIP"),
  "policy.line.11": ("Chính sách", "Đoạn 12", "Ngọt hỗ trợ phí giao hàng cho các đơn bánh có giá trị từ 300.000đ trong phạm vi tối đa 5 km tính từ tiệm."),
  "policy.line.12": ("Chính sách", "Đoạn 13", "Đơn hàng dưới 300.000đ"),
  "policy.line.13": ("Chính sách", "Đoạn 14", "Khách thanh toán phí ship"),
  "policy.line.14": ("Chính sách", "Đoạn 15", "Khách hàng hỗ trợ thanh toán toàn bộ phí vận chuyển theo mức giá thực tế của đơn vị giao hàng."),
  "policy.line.15": ("Chính sách", "Đoạn 16", "Lưu ý: Chính sách Freeship áp dụng cho phí giao hàng trong phạm vi quy định. Các khoản phụ phí phát sinh (nếu có) cần được Ngọt thông báo và thống nhất với khách hàng trước khi xác nhận đơn."),
  "policy.line.16": ("Chính sách", "Đoạn 17", "3. Chính sách giao hàng khu vực ngoại ô thành phố Cà Mau"),
  "policy.line.17": ("Chính sách", "Đoạn 18", "Đối với các đơn hàng có địa chỉ nhận bánh thuộc khu vực ngoại ô thành phố Cà Mau, Tiệm bánh Ngọt vẫn hỗ trợ kết nối đơn vị vận chuyển theo nhu cầu của khách hàng."),
  "policy.line.18": ("Chính sách", "Đoạn 19", "Quý khách vui lòng cung cấp địa chỉ giao bánh cụ thể và phương tiện vận chuyển mong muốn (xe máy, ô tô hoặc phương tiện phù hợp khác) cho nhân viên tư vấn của Ngọt."),
  "policy.line.19": ("Chính sách", "Đoạn 20", "Dựa trên địa chỉ nhận hàng, khoảng cách và phương tiện vận chuyển, Ngọt sẽ liên hệ đơn vị vận chuyển để kiểm tra và phản hồi mức phí giao hàng dự kiến."),
  "policy.line.20": ("Chính sách", "Đoạn 21", "Đối với đơn hàng ngoại ô, quý khách vui lòng thanh toán toàn bộ chi phí vận chuyển. Chính sách Freeship từ 300.000đ không áp dụng cho khu vực ngoại ô."),
  "policy.line.21": ("Chính sách", "Đoạn 22", "Ngọt chỉ hỗ trợ liên hệ và đặt đơn vị vận chuyển thay mặt khách hàng; phí vận chuyển được thanh toán theo mức phí thực tế của đơn vị vận chuyển."),
  "policy.line.22": ("Chính sách", "Đoạn 23", "Ngọt sẽ thông báo phí ship và chỉ tiến hành đặt giao hàng sau khi nhận được sự xác nhận đồng ý từ quý khách."),
  "policy.line.23": ("Chính sách", "Đoạn 24", "4. Hình thức vận chuyển và thanh toán phí ship"),
  "policy.line.24": ("Chính sách", "Đoạn 25", "Ngọt sử dụng dịch vụ của các đơn vị vận chuyển thứ ba để giao bánh đến khách hàng."),
  "policy.line.25": ("Chính sách", "Đoạn 26", "Ngọt hỗ trợ khách hàng liên hệ và đặt đơn vị vận chuyển thay mặt khách."),
  "policy.line.26": ("Chính sách", "Đoạn 27", "Phí vận chuyển được tính theo khoảng cách, thời điểm và biểu phí thực tế của đơn vị vận chuyển."),
  "policy.line.27": ("Chính sách", "Đoạn 28", "Ngọt không thu phí ship đối với các đơn hàng khách tự thanh toán phí vận chuyển. Khách hàng thanh toán trực tiếp cho tài xế hoặc theo phương thức thanh toán của đơn vị vận chuyển."),
  "policy.line.28": ("Chính sách", "Đoạn 29", "5. Quy trình giao hàng"),
  "policy.line.29": ("Chính sách", "Đoạn 30", "6. Một số lưu ý khi nhận bánh"),
  "policy.line.30": ("Chính sách", "Đoạn 31", "Khách hàng vui lòng cung cấp chính xác địa chỉ và số điện thoại người nhận."),
  "policy.line.31": ("Chính sách", "Đoạn 32", "Vui lòng đảm bảo có người nhận bánh tại địa chỉ đã hẹn."),
  "policy.line.32": ("Chính sách", "Đoạn 33", "Thời gian giao hàng phụ thuộc vào tình hình giao thông và khả năng tiếp nhận đơn của đơn vị vận chuyển."),
  "policy.line.33": ("Chính sách", "Đoạn 34", "Vì bánh là sản phẩm dễ ảnh hưởng bởi nhiệt độ, va chạm và quá trình di chuyển, khách hàng vui lòng kiểm tra tình trạng bánh ngay khi nhận."),
  "policy.line.34": ("Chính sách", "Đoạn 35", "Khi phát hiện bánh có dấu hiệu hư hỏng hoặc bất thường, khách hàng vui lòng chụp ảnh và liên hệ Ngọt sớm để được hỗ trợ."),
  "policy.line.35": ("Chính sách", "Đoạn 36", "Tiệm bánh Ngọt"),
  "policy.line.36": ("Chính sách", "Đoạn 37", "Cảm ơn bạn đã tin tưởng và lựa chọn Ngọt."),
  "policy.line.37": ("Chính sách", "Đoạn 38", "Chúng tôi luôn cố gắng để mỗi chiếc bánh được trao đến tay bạn một cách chỉn chu và trọn vẹn nhất."),
  "policy.line.38": ("Chính sách", "Đoạn 39", "Ngọt – Gửi trao những điều ngọt ngào."),
  "policy.line.39": ("Chính sách", "Đoạn 40", "Nội dung dự kiến – vui lòng liên hệ Ngọt để xác nhận hướng dẫn và điều kiện áp dụng."),
  "policy.line.40": ("Chính sách", "Đoạn 41", "Tiếp nhận đơn hàng"),
  "policy.line.41": ("Chính sách", "Đoạn 42", "Ngọt xác nhận sản phẩm, giá trị đơn hàng, địa chỉ và thời gian nhận bánh."),
  "policy.line.42": ("Chính sách", "Đoạn 43", "Kiểm tra phí vận chuyển"),
  "policy.line.43": ("Chính sách", "Đoạn 44", "Ngọt liên hệ đơn vị vận chuyển và thông báo mức phí dự kiến cho khách hàng (nếu có)."),
  "policy.line.44": ("Chính sách", "Đoạn 45", "Xác nhận giao hàng"),
  "policy.line.45": ("Chính sách", "Đoạn 46", "Sau khi khách hàng đồng ý với phương án vận chuyển, Ngọt tiến hành đặt ship."),
  "policy.line.46": ("Chính sách", "Đoạn 47", "Bàn giao bánh"),
  "policy.line.47": ("Chính sách", "Đoạn 48", "Bánh được bàn giao cho tài xế để vận chuyển đến địa chỉ nhận hàng."),
  "policy.line.48": ("Chính sách", "Đoạn 49", "Bảo quản lạnh"),
  "policy.line.49": ("Chính sách", "Đoạn 50", "Bảo quản bánh trong ngăn mát theo hướng dẫn của nhân viên."),
  "policy.line.50": ("Chính sách", "Đoạn 51", "Nhiệt độ"),
  "policy.line.51": ("Chính sách", "Đoạn 52", "Tránh ánh nắng trực tiếp và môi trường nóng."),
  "policy.line.52": ("Chính sách", "Đoạn 53", "Vận chuyển"),
  "policy.line.53": ("Chính sách", "Đoạn 54", "Giữ bánh bằng phẳng, hạn chế rung lắc và va chạm."),
  "policy.line.54": ("Chính sách", "Đoạn 55", "Thời hạn sử dụng"),
  "policy.line.55": ("Chính sách", "Đoạn 56", "Thưởng thức theo thời hạn được nhân viên tư vấn."),
  "policy.line.56": ("Chính sách", "Đoạn 57", "01. Tư vấn và báo giá"),
  "policy.line.57": ("Chính sách", "Đoạn 58", "Giá bánh phụ thuộc kích thước, nguyên liệu, hương vị và độ phức tạp thiết kế."),
  "policy.line.58": ("Chính sách", "Đoạn 59", "02. Xác nhận đơn hàng"),
  "policy.line.59": ("Chính sách", "Đoạn 60", "Thống nhất mẫu, nội dung trang trí, số lượng và thời gian nhận."),
  "policy.line.60": ("Chính sách", "Đoạn 61", "03. Đặt cọc và thanh toán"),
  "policy.line.61": ("Chính sách", "Đoạn 62", "Số tiền đặt cọc và phương thức thanh toán được thống nhất khi xác nhận đơn."),
  "policy.line.62": ("Chính sách", "Đoạn 63", "04. Thay đổi hoặc hủy đơn"),
  "policy.line.63": ("Chính sách", "Đoạn 64", "Liên hệ Ngọt sớm để được hỗ trợ theo tình trạng thực tế của đơn."),
  "policy.line.64": ("Chính sách", "Đoạn 65", "05. Chi phí phát sinh"),
  "policy.line.65": ("Chính sách", "Đoạn 66", "Các chi phí bổ sung được trao đổi trước khi thực hiện."),
  "contact.address": ("Liên hệ", "Địa chỉ", "HG2-05 Vincom, phường An Xuyên, Cà Mau"),
  "contact.phone": ("Liên hệ", "Hotline", "0911 398 999 – 0915 160 170"),
  "contact.hours": ("Liên hệ", "Giờ mở cửa", "08:00 – 19:00"),
  "contact.orderhours": ("Liên hệ", "Nhận đặt bánh trong ngày", "08:00 – 17:00"),
  "contact.map": ("Liên hệ", "Vị trí Google Maps", "54RQ+5J8, An Xuyen, Ca Mau, Vietnam"),
  "contact.messenger": ("Liên hệ", "Liên kết Messenger", "https://m.me/101412001332312"),
};
bool ngotVisualField(String key) => ngotCmsFields.containsKey(key) && !key.startsWith('policy.');
bool ngotVisualCanHide(String key)=>ngotVisualField(key)&&!key.endsWith('.cta')&&!key.startsWith('contact.');
Map<String,dynamic> ngotVisualStyle(String? raw) {
  try { final v=jsonDecode(raw??'{}'); if(v is Map<String,dynamic>)return v; } catch (_) {}
  return {};
}
Color? ngotVisualColor(dynamic raw) {
  if(raw is! String || !RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(raw))return null;
  return Color(int.parse('FF${raw.substring(1)}',radix:16));
}
class NgotCms {
  static String get base => ngotApiBase;
  static final changes = ValueNotifier<Map<String,String>>({});
  static Timer? _timer;
  static bool _busy = false;
  static void start() {
    if (_timer != null) return;
    refresh();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => refresh());
  }
  static String value(String key, String fallback) => changes.value[key] ?? fallback;
  static bool validMessenger(String v) { final u=Uri.tryParse(v); return u != null && u.scheme == 'https' && u.host == 'm.me' && u.userInfo.isEmpty && u.path.length > 1; }
  static Future<void> refresh() async {
    if (_busy) return;
    _busy=true;
    try {
      final r=await http.get(Uri.parse(ngotApiUrl('/api/public/content'))).timeout(const Duration(seconds: 5));
      if(r.statusCode!=200)return;
      final raw=jsonDecode(utf8.decode(r.bodyBytes))['content'];
      if(raw is! Map)return;
      final next=<String,String>{};
      for(final e in raw.entries){if(e.key is String && (e.key=='press.articles' || ngotCmsFields.containsKey(e.key) || ((e.key as String).startsWith('style.') && ngotVisualField((e.key as String).substring(6))) || const ['policy.blocks.0','policy.blocks.1','policy.blocks.2','policy.blocks.3','policy.blocks.4','policy.blocks.5','policy.blocks.6','policy.blocks.7','policy.blocks.8'].contains(e.key)) && e.value is String && (e.value as String).trim().isNotEmpty){final k=e.key as String;final v=e.value as String;if(k!='contact.messenger'||validMessenger(v))next[k]=v;}}
      final old=changes.value;
      if(old.length!=next.length||next.entries.any((e)=>old[e.key]!=e.value))changes.value=next;
    } catch (_) { /* Keep last valid data; original text is the initial fallback. */ }
    finally {_busy=false;}
  }
  static String originalKey(String s) {
    for(final e in ngotCmsFields.entries){if((e.key.startsWith('policy.')||e.key.startsWith('contact.'))&&e.value.$3==s)return e.key;}
    return '';
  }
}
class NgotCmsText extends StatelessWidget {
  final String field, fallback;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool isContactLine;
  const NgotCmsText(this.field,this.fallback,{super.key,this.style,this.textAlign,this.maxLines,this.overflow,this.isContactLine=false});
  factory NgotCmsText.original(String s,{TextStyle? style}) => NgotCmsText(NgotCms.originalKey(s),s,style:style,isContactLine:s.startsWith('Hỗ trợ khách hàng'));
  factory NgotCmsText.contactLine(String s,{TextStyle? style}) => NgotCmsText('',s,style:style,isContactLine:true);
  @override Widget build(BuildContext context) => ValueListenableBuilder<Map<String,String>>(valueListenable:NgotCms.changes,builder:(context,values,_) {
    final scope=NgotVisualScope.of(context);
    final data=scope?.content??values;
    String value(String key,String original)=>data[key]??original;
    String result=value(field,fallback);
    if(isContactLine){
      if(fallback.startsWith('Địa chỉ:'))result='Địa chỉ: '+value('contact.address','HG2-05 Vincom, phường An Xuyên, Cà Mau');
      if(fallback.startsWith('Hotline:'))result='Hotline: '+value('contact.phone','0911 398 999 – 0915 160 170');
      if(fallback.startsWith('Giờ mở cửa:'))result='Giờ mở cửa: '+value('contact.hours','08:00 – 19:00')+' (Nhận đặt bánh trong ngày: '+value('contact.orderhours','08:00 – 17:00')+')';
      if(fallback.startsWith('Hỗ trợ khách hàng'))result='Hỗ trợ khách hàng\n'+value('contact.phone','0911 398 999\n0915 160 170');
    }
    final settings=ngotVisualField(field)?ngotVisualStyle(data['style.$field']):<String,dynamic>{};
    final scale=settings['scale'];
    final effective=style??DefaultTextStyle.of(context).style;
    final color=ngotVisualColor(settings['color']);
    final nextStyle=settings.isEmpty?style:effective.copyWith(
      color:color,
      fontSize:scale is num && scale>=0.6 && scale<=1.6 ? (effective.fontSize??DefaultTextStyle.of(context).style.fontSize??14)*scale.toDouble():null,
      fontWeight:settings['bold']==true?FontWeight.bold:settings['bold']==false?FontWeight.normal:null,
      fontStyle:settings['italic']==true?FontStyle.italic:settings['italic']==false?FontStyle.normal:null);
    final align=switch(settings['align']) {'left'=>TextAlign.left,'center'=>TextAlign.center,'right'=>TextAlign.right,_=>textAlign};
    final hidden=ngotVisualCanHide(field)&&settings['hidden']==true;
    if(hidden && scope==null)return const SizedBox.shrink();
    final text=Text(hidden?'[Đang ẩn] $result':result,style:nextStyle,textAlign:align,maxLines:maxLines,overflow:overflow);
    final target=ngotVisualField(field)?field:isContactLine && fallback.startsWith('Hỗ trợ khách hàng')?'contact.phone':'';
    return scope!=null && target.isNotEmpty?scope.target(text,()=>scope.editText(target)):text;
  });
}
