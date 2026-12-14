// Shared catalogue categories. Legacy categories are mapped without deleting entries.
const ngotCategories = <String>[
  "Bánh kem có sẵn – Bento & Mini",
  "Bánh nữ 2025–2026",
  "Bánh cưới – Wedding Cake",
  "Tháp Donut nhà Ngọt",
  "Baby Cake – Bánh bé 2025–2026",
  "Bánh nam 2025–2026",
  "Bánh bông lan trứng muối",
  "Bánh 20/11",
  "Bánh size mini siêu cưng",
  "Feedback khách hàng",
  "Set quà xinh yêu cho bé",
  "Pinata – Bánh đập",
  "Bánh 20/10",
  "Bánh khai trương – Kỷ niệm doanh nghiệp",
  "Bánh hoa kem",
  "Teabreak – Setup bàn tiệc bánh",
  "Mâm cúng thôi nôi – Đầy tháng",
  "Bánh sinh nhật rau câu",
  "Tiramisu – Mousse – Oreo Mix",
  "Su Sing mix vị",
  "Bánh mừng thọ",
  "Jelly Cake Birthday",
  "Cupcake & Cookie",
  "Bánh 8/3",
  "Bánh Valentine 14/2",
  "About Us – Về tiệm bánh Ngọt",
  "Bánh 30/4",
  "Cookie vẽ",
  "Birthday Cake Size Mini",
  "Baby Cake – Bánh bé 2022–2023",
  "Bánh nữ 2022–2023",
  "Bánh nam 2022–2023",
  "Ngọt Class",
  "Menu bánh – Custom Cake",
  "Bánh bé 2021",
  "Bánh nữ 2021",
  "Bánh nam 2021",
  "Phụ kiện trang trí sinh nhật",
  "Korea Birthday Cake Style",
  "Đẳng cấp quý ông",
  "Album bánh cho bé",
  "Bánh nữ – For Girl",
];
const ngotLegacyCategories = <String>["Bánh sinh nhật","Bánh đầy tháng – thôi nôi","Bánh cưới","Bánh Bento","Bánh tạo hình 3D","Bánh kỷ niệm","Bánh khai trương","Cupcake","Bánh thiết kế riêng","Mâm cúng","Tiệc bánh ngọt","Bánh sự kiện doanh nghiệp"];
const _legacyCategoryMap = <String,String>{
  "Bánh sinh nhật": "Menu bánh – Custom Cake",
  "Bánh đầy tháng – thôi nôi": "Baby Cake – Bánh bé 2025–2026",
  "Bánh cưới": "Bánh cưới – Wedding Cake",
  "Bánh Bento": "Bánh kem có sẵn – Bento & Mini",
  "Bánh tạo hình 3D": "Menu bánh – Custom Cake",
  "Bánh kỷ niệm": "Menu bánh – Custom Cake",
  "Bánh khai trương": "Bánh khai trương – Kỷ niệm doanh nghiệp",
  "Cupcake": "Cupcake & Cookie",
  "Bánh thiết kế riêng": "Menu bánh – Custom Cake",
  "Mâm cúng": "Mâm cúng thôi nôi – Đầy tháng",
  "Tiệc bánh ngọt": "Teabreak – Setup bàn tiệc bánh",
  "Bánh sự kiện doanh nghiệp": "Bánh khai trương – Kỷ niệm doanh nghiệp",
  "Đầy tháng – thôi nôi": "Baby Cake – Bánh bé 2025–2026",
  "Bánh doanh nghiệp": "Bánh khai trương – Kỷ niệm doanh nghiệp",
};
String ngotCategory(Object? value) {
  final name=value?.toString().trim()??'';
  if(ngotCategories.contains(name)) return name;
  return _legacyCategoryMap[name] ?? ngotCategories[33];
}
int ngotCategoryIndex(Object? value)=>ngotCategories.indexOf(ngotCategory(value))+1;
List<Map<String,dynamic>> ngotNormalizeProducts(List<Map<String,dynamic>> items)=>items.map((p)=><String,dynamic>{...p,'category':ngotCategory(p['category'])}).toList();

const ngotCategoryIcons = <String>['cake','heart','gift','flower','star','celebration'];
List<Map<String,dynamic>> ngotCategoryRows(Object? raw) {
  if(raw is List && raw.isNotEmpty) {
    final rows=<Map<String,dynamic>>[]; final seen=<String>{};
    for(final item in raw) {
      if(item is! Map || item['name'] is! String) continue;
      final name=(item['name'] as String).trim();
      if(name.isEmpty || name=='Tất cả' || !seen.add(name.toLowerCase())) continue;
      rows.add({'name':name,'visible':item['visible']!=false,'icon':ngotCategoryIcons.contains(item['icon'])?item['icon']:'cake'});
    }
    if(rows.isNotEmpty)return rows;
  }
  return ngotCategories.map((n)=><String,dynamic>{'name':n,'visible':true,'icon':'cake'}).toList();
}
List<Map<String,dynamic>> ngotProductsForRows(List<Map<String,dynamic>> items,List<Map<String,dynamic>> rows) {
  final names=rows.map((r)=>r['name'] as String).toSet();
  return items.map((p) {
    final old=p['category']?.toString()??'';
    final mapped=names.contains(old)?old:ngotCategory(old);
    return <String,dynamic>{...p,'category':names.contains(mapped)?mapped:rows.first['name']};
  }).toList();
}
