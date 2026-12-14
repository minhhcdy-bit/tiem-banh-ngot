import 'ngot_backup.dart';
import '../services/ngot_press.dart';
import '../services/ngot_cover_frame.dart';
import '../services/ngot_catalog_entry.dart';
import '../services/ngot_categories.dart';
import 'ngot_stage10.dart';
import 'ngot_login.dart';
import 'ngot_report.dart';
import 'ngot_orders.dart';
import 'ngot_visual_editor.dart';
import '../services/ngot_cms.dart';
import 'ngot_policy_editor.dart';
import '../services/ngot_policy_blocks.dart' show policyStorageKey;
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'local_media_picker_stub.dart'
    if (dart.library.html) 'local_media_picker_web.dart';

const brown = Color(0xFF594435);
const gold = Color(0xFF967443);
const pink = Color(0xFFF1DFDF);
const softBg = Color(0xFFFBF7F4);
const cardBorder = Color(0xFFEFE4DD);



const optionGroups = <String, List<String>>{
  'Màu kem': [
    'Trắng kem',
    'Hồng pastel',
    'Xanh pastel',
    'Tím lavender',
    'Vàng kem',
    'Xanh mint',
    'Chocolate',
    'Khác',
  ],
  'Kích thước': ['12 cm', '14 cm', '16 cm', '18 cm', '20 cm', '24 cm', 'Tùy chỉnh', 'Khác'],
  'Cốt bánh': ['Vanilla', 'Chocolate', 'Matcha', 'Red Velvet', 'Khác'],
  'Nhân bánh': ['Dâu tây', 'Việt quất', 'Chocolate', 'Kem sữa', 'Khác'],
  'Trang trí': [
    'Hoa kem',
    'Nơ',
    'Nến',
    'Ngọc trai',
    'Dâu tây',
    'Việt quất',
    'Vàng trang trí',
    'Nhân vật 3D',
    'Khác',
  ],
};

const menu = [
  'Tổng quan',
  'Sản phẩm',
  'Danh mục bánh',
  'Nguyên liệu & tùy chỉnh',
  'Đơn hàng',
  'Yêu cầu thiết kế',
  'Lịch nhận bánh',
  'Khách hàng',
  'Thư viện ảnh & video',
  'Giao diện website',
  'Nội dung website',
  'Báo chí',
  'Chính sách',
  'Thông tin liên hệ',
  'Thống kê & báo cáo',
  'Tài khoản & phân quyền',
  'Lịch sử chỉnh sửa',
  'Sao lưu dữ liệu',
  'Cài đặt',
  'Visual Editor',
];

const menuIcons = [
  Icons.dashboard_outlined,
  Icons.cake_outlined,
  Icons.category_outlined,
  Icons.palette_outlined,
  Icons.shopping_bag_outlined,
  Icons.chat_outlined,
  Icons.calendar_month_outlined,
  Icons.people_outline,
  Icons.photo_library_outlined,
  Icons.web_outlined,
  Icons.edit_outlined,
  Icons.article_outlined,
  Icons.policy_outlined,
  Icons.contact_phone_outlined,
  Icons.bar_chart,
  Icons.admin_panel_settings_outlined,
  Icons.history,
  Icons.backup_outlined,
  Icons.settings_outlined,
  Icons.design_services_outlined,
];

const defaultPolicies = <String, String>{
  'Hướng dẫn bảo quản sản phẩm':
      '• Bảo quản bánh trong ngăn mát tủ lạnh sau khi nhận.\n'
      '• Nên dùng ngon nhất trong ngày, hoặc theo hướng dẫn riêng của từng mẫu bánh.\n'
      '• Tránh đặt bánh nơi có ánh nắng trực tiếp, nhiệt độ cao hoặc môi trường ẩm nóng quá lâu.\n'
      '• Với bánh có trang trí chi tiết, hãy hạn chế di chuyển mạnh để giữ form bánh đẹp nhất.',
  'Chính sách giao hàng':
      '• NGỌT hỗ trợ giao bánh trong khu vực nội ô thành phố Cà Mau.\n'
      '• Phí giao hàng và thời gian giao nhận sẽ được xác nhận khi tư vấn, tùy khu vực và thời điểm.\n'
      '• Với đơn ở xa, NGỌT sẽ hỗ trợ kiểm tra khả năng nhận đơn và báo phí vận chuyển thực tế.\n'
      '• Bánh chỉ được bàn giao khi thông tin người nhận, địa chỉ và thời gian nhận đã được xác nhận rõ ràng.',
  'Chính sách bán hàng / thanh toán':
      '• Sản phẩm của NGỌT là bánh thiết kế theo yêu cầu nên giá sẽ được tư vấn theo mẫu thực tế.\n'
      '• Khách hàng vui lòng chốt thông tin thiết kế, ngày nhận và số lượng trước khi xác nhận đơn.\n'
      '• Đơn hàng có thể cần cọc trước tùy từng mẫu bánh hoặc giá trị đơn hàng.\n'
      '• Sau khi đã xác nhận sản xuất, các thay đổi lớn có thể phát sinh chi phí thêm tùy mức độ chỉnh sửa.',
};

const defaultContact = <String, String>{
  'Tên hiển thị': 'NGỌT CUSTOM CAKE',
  'Địa chỉ': 'HG2-05 Vincom, Phường An Xuyên, Cà Mau',
  'Số điện thoại 1': '0911 398 999',
  'Số điện thoại 2': '0915 160 170',
  'Email': '',
  'Facebook': '',
};

const slotLabels = <String, String>{
  'assets/logo.png': 'Logo chính',
  'assets/collection/hero.webp': 'Banner Bộ sưu tập',
  'assets/images/about_cake_hero.png': 'Câu chuyện NGỌT',
  'assets/images/about_brand.mp4': 'Video thương hiệu',
  'assets/images/about_store.png': 'Ảnh dự phòng thương hiệu',
};

const knownDemoAssets = <String>[
  'assets/logo.png',
  'assets/collection/hero.webp',
  'assets/collection/cake_01.webp',
  'assets/collection/cake_02.webp',
  'assets/collection/cake_03.webp',
  'assets/collection/cake_04.webp',
  'assets/collection/cake_05.webp',
  'assets/collection/cake_06.webp',
  'assets/collection/cake_07.webp',
  'assets/collection/cake_08.webp',
  'assets/collection/cake_09.webp',
  'assets/collection/cake_10.webp',
  'assets/collection/cake_11.webp',
  'assets/collection/cake_12.webp',
  'assets/collection/birthday_berry_1.webp',
  'assets/collection/birthday_berry_2.webp',
  'assets/collection/birthday_berry_3.webp',
  'assets/images/about_cake_hero.png',
  'assets/images/about_store.png',
  'assets/images/about_brand.mp4',
  'assets/images/about_category_01.png',
  'assets/images/about_category_02.png',
  'assets/images/about_category_03.png',
  'assets/images/about_category_04.png',
  'assets/images/about_category_05.png',
  'assets/images/about_category_06.png',
  'assets/images/about_category_07.png',
  'assets/images/about_category_08.png',
  'assets/images/about_category_09.png',
];

class AdminPage extends StatefulWidget {
  final String sessionToken,role,username;
  final List<String> permissions;
  final Future<void> Function() onLogout;
  const AdminPage({super.key,required this.sessionToken,required this.role,required this.username,required this.permissions,required this.onLogout});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  bool has(String p)=>widget.role=='owner'||widget.permissions.contains(p);
  bool get canCms=>has('cms');
  bool allowed(int i){if(i==18)return true;if(i==16)return has('audit');if(i==17)return has('backup');if(i==15)return widget.role=='owner';if(i==0)return canCms||has('reports');if([1,2,3,8,9,10,11,12,13,19].contains(i))return canCms;if([4,5,7].contains(i))return has('orders');if(i==6)return has('calendar');if(i==14)return has('reports');return false;}
  SharedPreferences? prefs;
  final api = TextEditingController(text: 'http://localhost:3000');
  final token = TextEditingController();
  bool syncing = false;
  bool autoSync = false;
  bool pendingSync = false;
  int _revision = 0;
  Timer? _syncTimer;
  Future<void> _localQueue = Future<void>.value();
  String syncMessage = 'Chưa kết nối — nhập token một lần trong Cài đặt.';
  @override void dispose() { _syncTimer?.cancel(); api.dispose(); token.dispose(); super.dispose(); }
  String get base => api.text.trim().replaceAll(RegExp(r'/+$'), '');
  Map<String,dynamic> snapshot() => Map<String,dynamic>.from(jsonDecode(jsonEncode({
    'products':products,'uploads':uploads,'replacements':replacements,
    'policies':policies,'contact':contact,'history':history,'categories':categoryRows,
  })) as Map);
  Future<Map<String,dynamic>> request(String method, String path, [Object? data]) async {
    final uri = Uri.parse('$base$path');
    final headers = {'Authorization':'Bearer ${token.text.trim()}', 'Content-Type':'application/json'};
    final response = await (method == 'GET' ? http.get(uri, headers:headers) : method == 'POST' ? http.post(uri,headers:headers,body:jsonEncode(data)) : http.put(uri,headers:headers,body:jsonEncode(data))).timeout(const Duration(seconds:90));
    if(response.statusCode < 200 || response.statusCode >= 300) throw Exception('API ${response.statusCode}: ${response.body}');
    return Map<String,dynamic>.from(jsonDecode(response.body) as Map);
  }
  void _scheduleSync() {
    _syncTimer?.cancel();
    if (!autoSync || syncing || !pendingSync || !mounted) return;
    _syncTimer=Timer(const Duration(milliseconds:600), () => _push());
  }
  void _disconnect() {
    _syncTimer?.cancel();
    setState(() { autoSync=false; syncMessage='Chưa kết nối — xác thực lại trước khi đồng bộ.'; });
  }
  Future<void> connectAuto() async {
    if(syncing || loading)return;
    if(token.text.trim().isEmpty){setState(()=>syncMessage='Nhập ADMIN_TOKEN trước khi kết nối.');return;}
    setState(() { syncing=true; syncMessage='Đang kiểm tra dữ liệu máy chủ...'; });
    try {
      final r=await request('GET','/api/admin/state');
      final raw=r['state'];
      final local=snapshot()..remove('history');
      final remote=raw is Map ? (Map<String,dynamic>.from(raw)..remove('history')) : null;
      if(remote!=null && remote['products'] is List) {
        final rows=ngotCategoryRows(remote['categories']);
        remote['products']=ngotProductsForRows((remote['products'] as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList(),rows);
        remote['categories']=rows;
      }
      if(!mounted)return;
      if(remote!=null && jsonEncode(remote)==jsonEncode(local)) {
        setState(() { autoSync=true; pendingSync=false; syncMessage='Đã kết nối — tự động xuất bản khi lưu.'; });
      } else {
        setState(() { autoSync=false; pendingSync=true; syncMessage='Dữ liệu khác máy chủ. Sao lưu rồi chọn Tải từ máy chủ hoặc Lưu lên máy chủ một lần.'; });
      }
    } catch(e) { if(mounted)setState(()=>syncMessage='Lỗi kết nối: $e'); }
    finally { if(mounted)setState(()=>syncing=false); }
  }
  Future<void> _push() async {
    if(syncing || !mounted || !autoSync || !pendingSync)return;
    _syncTimer?.cancel();
    final revision=_revision;
    final state=snapshot();
    final sentUploads=(state['uploads'] as List).map((e)=>Map<String,String>.from(e as Map)).toList();
    final converted=<String,Map<String,String>>{};
    bool success=false;
    setState(() { syncing=true; syncMessage='Đang đồng bộ máy chủ...'; });
    try {
      for(final u in sentUploads) {
        final old=u['data'];
        if(old?.startsWith('data:')??false) {
          final r=await request('POST','/api/admin/media',{'data':old});
          if(!mounted)return;
          final url='$base${r['path']}';
          converted[u['id']!]={'old':old!,'new':url};
          u['data']=url;
        }
      }
      state['uploads']=sentUploads;
      await request('PUT','/api/admin/state',state);
      if(!mounted)return;
      success=true;
      setState(() {
        for(final u in uploads) {
          final c=converted[u['id']];
          if(c!=null && u['data']==c['old']) u['data']=c['new']!;
        }
        pendingSync=_revision!=revision;
        syncMessage=pendingSync?'Có thay đổi mới — đang chờ đồng bộ.':'Đã đồng bộ với máy chủ.';
      });
      await _persistLocal();
    }catch(e){if(mounted)setState(() { pendingSync=true; if(e.toString().contains('API 401:'))autoSync=false; syncMessage='Chưa đồng bộ: $e. Kiểm tra kết nối rồi thử lại.'; });}
    finally {
      if(mounted){setState(()=>syncing=false);if(success && pendingSync)_scheduleSync();}
    }
  }
  Future<void> syncServer(bool pull) async {
    if(syncing || loading)return;
    if(token.text.trim().isEmpty){setState(()=>syncMessage='Nhập ADMIN_TOKEN trước khi đồng bộ.');return;}
    final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:Text(pull?'Tải dữ liệu máy chủ?':'Lưu dữ liệu lên máy chủ?'),content:Text(pull?'Thay thế bản nháp cục bộ. Hãy sao lưu JSON trước.':'Ghi đè dữ liệu máy chủ bằng bản nháp hiện tại. Hãy sao lưu trước.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Hủy')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Tiếp tục'))]));
    if(yes!=true || !mounted || syncing)return;
    if(!pull){setState(() {autoSync=true;pendingSync=true;});await _push();return;}
    _syncTimer?.cancel();
    final revision=_revision;
    setState(() {syncing=true; autoSync=false; syncMessage='Đang tải dữ liệu...';});
    try {
      final result=await request('GET','/api/admin/state');
      final raw=result['state']; if(raw==null)throw Exception('Máy chủ chưa có dữ liệu.');
      final d=Map<String,dynamic>.from(raw as Map);
      final ps=(d['products'] as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList();
      final us=(d['uploads'] as List).map((e)=>Map<String,String>.from(e as Map)).toList();
      final rs=Map<String,String>.from(d['replacements'] as Map);
      final pol=Map<String,String>.from(d['policies'] as Map);
      final ct=Map<String,String>.from(d['contact'] as Map);
      final hs=List<String>.from(d['history'] as List);
      if(!mounted)return;
      if(_revision!=revision)throw Exception('Có chỉnh sửa mới trong lúc tải. Không ghi đè bản nháp.');
      setState((){categoryRows=ngotCategoryRows(d['categories']);products=ngotProductsForRows(ps,categoryRows);uploads=us;replacements=rs;policies=pol;contact=ct;history=hs;pendingSync=false;autoSync=true;syncMessage='Đã tải dữ liệu — tự động đồng bộ đã bật.';});
      await _persistLocal();
    }catch(e){if(mounted)setState(()=>syncMessage='Lỗi: $e');}finally{if(mounted){setState(()=>syncing=false);_scheduleSync();}}
  }
  Widget syncStatus()=>panel(Row(children:[Icon(syncing?Icons.sync:pendingSync?Icons.cloud_off:autoSync?Icons.cloud_done:Icons.lock_outline,color:gold),const SizedBox(width:10),Expanded(child:Text(syncMessage)),if(!syncing && autoSync && pendingSync)TextButton(onPressed:()=>_push(),child:const Text('Thử lại')),if(!autoSync && !syncing)TextButton(onPressed:()=>setState(()=>page=18),child:const Text('Kết nối'))]));
  Future<void> changePassword() async {
    final old=TextEditingController(), fresh=TextEditingController();
    try {final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Đổi mật khẩu'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:old,obscureText:true,decoration:const InputDecoration(labelText:'Mật khẩu cũ')),TextField(controller:fresh,obscureText:true,decoration:const InputDecoration(labelText:'Mật khẩu mới (10 ký tự trở lên)'))]),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Hủy')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Đổi mật khẩu'))]));if(yes!=true||!mounted)return;await ngotAuthRequest('POST','/api/admin/password',token:token.text,data:{'oldPassword':old.text,'password':fresh.text});await widget.onLogout();}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$e')));}finally{old.dispose();fresh.dispose();}
  }
  Future<void> signOut() async {if(syncing)return;if(pendingSync){final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Có bản nháp chưa đồng bộ'),content:const Text('Đăng xuất sẽ giữ bản nháp cục bộ. Tiếp tục?'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Hủy')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Đăng xuất'))]));if(yes!=true||!mounted)return;}_syncTimer?.cancel();await widget.onLogout();}
  Widget serverPage()=>panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Text('${widget.username} — ${ngotRoles[widget.role]}'),const Text('Phiên đăng nhập được giữ trong bộ nhớ, không lưu mật khẩu hoặc token vào trình duyệt.'),Wrap(spacing:12,children:[OutlinedButton(onPressed:syncing?null:changePassword,child:const Text('Đổi mật khẩu')),OutlinedButton(onPressed:syncing?null:signOut,child:const Text('Đăng xuất'))]),if(canCms)...[SwitchListTile(title:const Text('Tự động lưu và xuất bản'),value:autoSync,onChanged:syncing?null:(v){if(v){connectAuto();}else{_disconnect();}}),Wrap(spacing:12,runSpacing:12,children:[FilledButton(onPressed:syncing?null:connectAuto,child:const Text('Kiểm tra kết nối')),OutlinedButton(onPressed:syncing?null:()=>syncServer(false),child:const Text('Lưu lên máy chủ')),OutlinedButton(onPressed:syncing?null:()=>syncServer(true),child:const Text('Tải từ máy chủ'))]),Text(syncMessage)]]));


  bool loading = true;
  String? error;
  int page = 0;
  String query = '';
  String mediaGroup = 'Tất cả';

  List<String> assetPaths = [];
  List<Map<String, dynamic>> products = [];
  List<Map<String,dynamic>> categoryRows=ngotCategoryRows(null);
  List<String> get categories=>categoryRows.map((r)=>r['name'] as String).toList();
  String categoryQuery='';
  List<Map<String, String>> uploads = [];
  Map<String, String> replacements = {};
  Map<String, String> policies = Map<String, String>.from(defaultPolicies);
  Map<String, String> contact = Map<String, String>.from(defaultContact);
  List<String> history = [];

  @override
  void initState() {
    super.initState();
    token.text=widget.sessionToken;
    if(!canCms){page=has('reports')?0:has('orders')?4:has('calendar')?6:18;loading=false;}else{load();}
  }

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final manifestAssets = await _loadAssetManifestPaths();

      final rawProducts = p.getString('ngot.admin.products.v2') ?? p.getString('ngot.admin.products.v1');
      final rawUploads = p.getString('ngot.admin.uploads.v2');
      final rawSlots = p.getString('ngot.admin.slots.v2') ?? p.getString('ngot.admin.slots.v1');
      final rawPolicies = p.getString('ngot.admin.policies.v2') ?? p.getString('ngot.admin.policies.v1');
      final rawContact = p.getString('ngot.admin.contact.v2') ?? p.getString('ngot.admin.contact.v1');
      final rawHistory = p.getStringList('ngot.admin.history.v2') ?? p.getStringList('ngot.admin.history.v1');

      final loadedProducts = rawProducts == null
          ? seedProducts()
          : (jsonDecode(rawProducts) as List)
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();

      final loadedUploads = rawUploads == null
          ? <Map<String, String>>[]
          : (jsonDecode(rawUploads) as List)
              .map((e) => Map<String, String>.from(e as Map))
              .toList();

      final loadedSlots = rawSlots == null
          ? <String, String>{}
          : Map<String, String>.from(jsonDecode(rawSlots) as Map);

      final mergedAssets = <String>{
        ...manifestAssets,
        ...knownDemoAssets,
        ...slotLabels.keys,
        ...loadedSlots.keys,
        ...loadedSlots.values.where((e) => e.startsWith('assets/')),
      };
      for (final pdt in loadedProducts) {
        for (final photo in List<String>.from(pdt['photos'] as List? ?? [])) {
          if (photo.startsWith('assets/')) mergedAssets.add(photo);
        }
      }

      if (!mounted) return;
      setState(() {
        prefs = p;
        assetPaths = mergedAssets.toList()..sort();
        categoryRows=ngotCategoryRows(jsonDecode(p.getString('ngot.admin.categories.v1')??'null'));
        products = ngotProductsForRows(loadedProducts,categoryRows);
        uploads = loadedUploads;
        replacements = loadedSlots;
        policies = rawPolicies == null
            ? Map<String, String>.from(defaultPolicies)
            : Map<String, String>.from(jsonDecode(rawPolicies) as Map);
        contact = rawContact == null
            ? Map<String, String>.from(defaultContact)
            : Map<String, String>.from(jsonDecode(rawContact) as Map);
        history = rawHistory ?? [];
        loading = false;
        error = null;
      });
      await connectAuto();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = '$e';
      });
    }
  }

  Future<List<String>> _loadAssetManifestPaths() async {
    try {
      final content = await rootBundle.loadString('AssetManifest.json');
      final decoded = jsonDecode(content);
      if (decoded is Map<String, dynamic>) {
        return decoded.keys
            .where(
              (s) => s.startsWith('assets/') &&
                  RegExp(r'\.(png|jpe?g|webp|gif|svg|mp4|webm|avif)$', caseSensitive: false)
                      .hasMatch(s),
            )
            .toList();
      }
    } catch (_) {}

    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      return manifest
          .listAssets()
          .where(
            (s) => s.startsWith('assets/') &&
                RegExp(r'\.(png|jpe?g|webp|gif|svg|mp4|webm|avif)$', caseSensitive: false)
                    .hasMatch(s),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  List<Map<String, dynamic>> seedProducts() {
    const names = [
      'Bánh sinh nhật dâu tây',
      'Bánh thôi nôi Gấu con',
      'Bánh cưới Classic',
      'Bánh Bento Love',
      'Bánh tạo hình 3D Thỏ hồng',
      'Bánh kỷ niệm Ribbon',
      'Bánh kem khai trương',
      'Cupcake hoa kem',
      'Bánh thiết kế riêng',
      'Mâm cúng đầy tháng – thôi nôi',
      'Tiệc bánh ngọt',
      'Bánh sự kiện doanh nghiệp',
    ];
    return [
      for (int i = 0; i < names.length; i++)
        {
          'id': 'cake_${i + 1}',
          'name': names[i],
          'category': ngotCategory(ngotLegacyCategories[i]),
          'description': '',
          'status': 'Hiển thị (bản nháp)',
          'photos': ['assets/collection/cake_${(i + 1).toString().padLeft(2, '0')}.webp'],
          'options': <String, List<String>>{},
        },
      {
        'id': 'SN-002',
        'name': 'Bánh sinh nhật dâu tây & việt quất',
        'category': ngotCategory(ngotLegacyCategories[0]),
        'description': 'Bánh kem trang trí dâu tây, việt quất, lá xanh và chi tiết vàng.',
        'status': 'Hiển thị (bản nháp)',
        'photos': [
          'assets/collection/birthday_berry_2.webp',
          'assets/collection/birthday_berry_1.webp',
          'assets/collection/birthday_berry_3.webp',
        ],
        'options': <String, List<String>>{},
      },
    ];
  }

  Future<void> _persistLocal() {
    final p=prefs;
    if(p==null)return Future<void>.value();
    final state=snapshot();
    _localQueue=_localQueue.then((_) async {
      try {
        final results=await Future.wait<bool>([
          p.setString('ngot.admin.products.v2',jsonEncode(state['products'])),
          p.setString('ngot.admin.categories.v1',jsonEncode(state['categories'])),
          p.setString('ngot.admin.uploads.v2',jsonEncode(state['uploads'])),
          p.setString('ngot.admin.slots.v2',jsonEncode(state['replacements'])),
          p.setString('ngot.admin.policies.v2',jsonEncode(state['policies'])),
          p.setString('ngot.admin.contact.v2',jsonEncode(state['contact'])),
          p.setStringList('ngot.admin.history.v2',List<String>.from(state['history'] as List)),
        ]);
        if(results.contains(false))throw Exception('Bộ nhớ trình duyệt không lưu đủ dữ liệu.');
      } catch(e) { if(mounted)toast('Cảnh báo lưu cục bộ: $e. Giữ trang mở và kiểm tra đồng bộ.'); }
    });
    return _localQueue;
  }
  Future<void> saveAll(String event) async {
    if(prefs==null || !mounted)return;
    setState(() {
      _revision++;
      pendingSync=true;
      history=['${DateTime.now().toLocal().toString().split('.').first} — $event', ...history];
      syncMessage=autoSync?'Có thay đổi mới — chờ đồng bộ.':'Có bản nháp chưa đồng bộ — cần kết nối.';
    });
    _scheduleSync();
    await _persistLocal();
  }

  void toast(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  bool isRaster(String path) {
    if (path.startsWith('data:image/')) return true;
    return RegExp(r'\.(png|jpe?g|webp|gif|avif)$', caseSensitive: false).hasMatch(path);
  }

  bool isVideo(String path) {
    if (path.startsWith('data:video/')) return true;
    return RegExp(r'\.(mp4|webm)$', caseSensitive: false).hasMatch(path);
  }

  bool isUploadRef(String path) => path.startsWith('upload::');
  bool isRemoteUrl(String path) => path.startsWith('http://') || path.startsWith('https://');
  bool isInlineData(String path) => path.startsWith('data:');

  Map<String, String>? uploadById(String id) {
    try {
      return uploads.firstWhere((e) => e['id'] == id);
    } catch (_) {
      return null;
    }
  }

  String resolvePath(String ref) {
    if (isUploadRef(ref)) {
      final id = ref.substring('upload::'.length);
      return uploadById(id)?['data'] ?? '';
    }
    return ref;
  }

  String assetName(String path) {
    if (isUploadRef(path)) {
      final id = path.substring('upload::'.length);
      return uploadById(id)?['name'] ?? 'Ảnh tải lên';
    }
    if (slotLabels.containsKey(path)) return slotLabels[path]!;
    final match = RegExp(r'about_category_0([1-9])\.png$').firstMatch(path);
    if (match != null) {
      return [
        ngotLegacyCategories[0],
        ngotLegacyCategories[1],
        ngotLegacyCategories[2],
        ngotLegacyCategories[3],
        ngotLegacyCategories[5],
        ngotLegacyCategories[6],
        ngotLegacyCategories[7],
        ngotLegacyCategories[10],
        ngotLegacyCategories[11],
      ][int.parse(match.group(1)!) - 1];
    }
    final name = path.split('/').last;
    return name.isEmpty ? 'Tài nguyên' : name;
  }

  String groupOf(String path) {
    if (isUploadRef(path)) return 'Tải lên';
    if (path.contains('/frames/')) return 'Trang chủ';
    if (path.contains('/collection/')) return 'Bộ sưu tập';
    if (path.contains('/images/')) return 'Về NGỌT';
    return 'Toàn hệ thống';
  }

  List<String> get mediaItems => [
        ...assetPaths,
        ...uploads.map((e) => 'upload::${e['id']}'),
      ];

  Widget thumb(String ref, {BoxFit fit = BoxFit.cover, Alignment alignment = Alignment.center}) {
    final path = resolvePath(ref);
    if (path.isEmpty) {
      return const ColoredBox(
        color: Color(0xFFF7EDE8),
        child: Center(child: Icon(Icons.broken_image_outlined, color: gold)),
      );
    }

    if (isInlineData(path)) {
      if (path.startsWith('data:image/')) {
        try {
          final comma = path.indexOf(',');
          final bytes = base64Decode(path.substring(comma + 1));
          return ColoredBox(
            color: const Color(0xFFF7EDE8),
            child: Image.memory(
              bytes,
              fit: fit, alignment: alignment,
              errorBuilder: (_, __, ___) => const Center(
                child: Icon(Icons.broken_image_outlined, color: gold),
              ),
            ),
          );
        } catch (_) {}
      }
      return ColoredBox(
        color: const Color(0xFFF7EDE8),
        child: Center(
          child: Icon(
            path.startsWith('data:video/') ? Icons.video_library_outlined : Icons.insert_drive_file_outlined,
            color: gold,
            size: 40,
          ),
        ),
      );
    }

    if (isRemoteUrl(path)) {
      return ColoredBox(
        color: const Color(0xFFF7EDE8),
        child: Image.network(
          path,
          fit: fit, alignment: alignment,
          errorBuilder: (_, __, ___) => const Center(
            child: Icon(Icons.broken_image_outlined, color: gold),
          ),
        ),
      );
    }

    if (isRaster(path)) {
      return ColoredBox(
        color: const Color(0xFFF7EDE8),
        child: Image.asset(
          path,
          fit: fit, alignment: alignment,
          errorBuilder: (_, __, ___) => const Center(
            child: Icon(Icons.broken_image_outlined, color: gold),
          ),
        ),
      );
    }

    return ColoredBox(
      color: const Color(0xFFF7EDE8),
      child: Center(
        child: Icon(isVideo(path) ? Icons.video_library_outlined : Icons.insert_drive_file_outlined, color: gold, size: 40),
      ),
    );
  }

  Widget panel(Widget child, {EdgeInsets padding = const EdgeInsets.all(18)}) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: cardBorder),
      ),
      child: Padding(padding: padding, child: child),
    );
  }

  Widget pageTitle(String text) => Text(
        text,
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: brown),
      );

  Widget searchBox(String hint) => TextField(
        key: ValueKey('$page-$mediaGroup'),
        onChanged: (v) => setState(() => query = v),
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      );

  Widget nav() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        SizedBox(
          height: 88,
          child: Image.asset(
            'assets/logo.png',
            errorBuilder: (_, __, ___) => const Center(
              child: Text('NGỌT', style: TextStyle(color: brown, fontSize: 26)),
            ),
          ),
        ),
        const SizedBox(height: 10),
        for (int i = 0; i < menu.length; i++)
          if(allowed(i)) ListTile(
            dense: true,
            selected: page == i,
            selectedTileColor: pink,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            leading: Icon(menuIcons[i], color: gold),
            title: Text(menu[i], style: const TextStyle(color: brown)),
            onTap: () {
              setState(() {
                page = i;
                query = '';
                mediaGroup = 'Tất cả';
              });
              if (MediaQuery.sizeOf(context).width < 800) Navigator.of(context).pop();
            },
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 800;

    return Scaffold(
      backgroundColor: softBg,
      appBar: mobile
          ? AppBar(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.white,
              elevation: 0,
              iconTheme: const IconThemeData(color: brown),
            )
          : null,
      drawer: mobile ? Drawer(child: nav()) : null,
      body: Row(
        children: [
          if (!mobile) SizedBox(width: 260, child: Material(color: Colors.white, child: nav())),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Không thể tải dữ liệu: $error'),
                            const SizedBox(height: 8),
                            FilledButton(onPressed: load, child: const Text('Thử lại')),
                          ],
                        ),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if(has('orders')) NgotNotifications(base:api.text,token:token.text,openOrders:()=>setState(()=>page=5)),
                            pageTitle(menu[page]),
                            const SizedBox(height: 8),
                            const Text(
                              'Quản trị nội dung website, sản phẩm, hình ảnh và thông tin hiển thị.',
                              style: TextStyle(color: gold),
                            ),
                            const SizedBox(height: 20),
                            if(canCms) syncStatus(),
                            const SizedBox(height: 12),
                            _body(),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  // NGOT_REQUESTS_INSTALL_V1
  Widget _body() {
    if(!allowed(page))return const Text("Không có quyền truy cập.");
    switch (page) {
      case 0:
        return has('reports')?NgotReport(base:api.text,token:token.text,canExport:has('excel')):dashboard();
      case 1:
        return productsPage();
      case 2:
        return categoriesPage();
      case 3:
        return optionsPage();
      case 4:
      case 5:
      case 6:
      case 7:
        return NgotOrders(key:ValueKey(page),base:api.text,token:token.text,mode:page,readOnly:!has('orders'),canEdit:has('order_edit'),canHistory:has('payment_history'),canRecord:has('payment_record'));
      case 8:
        return mediaLibraryPage();
      case 9:
        return mediaLibraryPage(slotMode: true);
      case 10:
        return cmsPage();
      case 11:
        return pressPage();
      case 12:
        return cmsPage(onlyGroup: 'Chính sách');
      case 13:
        return cmsPage(onlyGroup: 'Liên hệ');
      case 14:
        return NgotReport(base:api.text,token:token.text,canExport:has('excel'));
      case 15:
        return NgotAccounts(key:const ValueKey("users"),token:token.text);
      case 16:
        return NgotAccounts(key:const ValueKey("audit"),token:token.text,audit:true);
      case 17:
        return NgotBackup(token:token.text,readOnly:widget.role!='owner');
      case 18:
        return serverPage();
      case 19:
        return NgotVisualEditor(
          content:{for(final e in contact.entries)if(e.key.startsWith('cms.'))e.key.substring(4):e.value},
          media:{for(final e in replacements.entries)e.key:resolvePath(e.value)},
          slots:assetPaths.where((s)=>isRaster(s)||isVideo(s)).toList(),
          saveText:(field,value,style) async {if(!mounted)return;setState((){final k='cms.$field';final sk='cms.style.$field';if(value==null){contact.remove(k);}else{contact[k]=value;}if(style==null){contact.remove(sk);}else{contact[sk]=style;}});await saveAll('Visual Editor: $field');},
          editMedia:replaceSlot,
          resetMedia:(slot) async {if(!mounted)return;setState(()=>replacements.remove(slot));await saveAll('Khôi phục ảnh $slot');},
          openPolicies:()=>setState(()=>page=12),
        );
      default:
        return panel(
          const Text(
            'Mục này sẽ được triển khai tiếp khi kết nối backend/API, đăng nhập thật, đơn hàng và phân quyền chi tiết.',
          ),
        );
    }
  }

  Widget dashboard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            metric('Sản phẩm', products.length),
            metric('Ảnh / video', mediaItems.length),
            metric('Ảnh tải lên', uploads.length),
            metric('Chính sách', policies.length),
          ],
        ),
        const SizedBox(height: 16),
        panel(
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                onPressed: () => editProduct(),
                icon: const Icon(Icons.add),
                label: const Text('Tạo sản phẩm'),
              ),
              OutlinedButton.icon(
                onPressed: () => setState(() => page = 8),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Thư viện ảnh'),
              ),
              OutlinedButton.icon(
                onPressed: uploadNewMedia,
                icon: const Icon(Icons.upload_file_outlined),
                label: const Text('Tải ảnh từ máy'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('Đã khắc phục', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: brown)),
              SizedBox(height: 8),
              _Bullet('Đọc AssetManifest ổn định hơn để không bị 0 tài nguyên.'),
              _Bullet('Cho phép tải ảnh/video thật từ máy tính vào Admin (lưu cục bộ trình duyệt).'),
              _Bullet('Cho phép dùng URL ảnh nếu cần thêm sản phẩm nhanh.'),
              _Bullet('Khi tạo sản phẩm có thể gắn ảnh thật đã tải lên, không chỉ ảnh demo.'),
            ],
          ),
        ),
      ],
    );
  }

  Widget metric(String title, int value) => SizedBox(
        width: 180,
        child: panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: gold)),
              Text('$value', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: brown)),
            ],
          ),
        ),
      );

  IconData categoryIcon(String key) => switch(key) {'heart'=>Icons.favorite_border,'gift'=>Icons.card_giftcard,'flower'=>Icons.local_florist_outlined,'star'=>Icons.star_border,'celebration'=>Icons.celebration_outlined,_=>Icons.cake_outlined};
  Future<void> editCategory([Map<String,dynamic>? row]) async {
    final old=row?['name'] as String?;
    final controller=TextEditingController(text:old??'');
    var icon=row?['icon']?.toString()??'cake'; String? problem;
    final result=await showDialog<Map<String,dynamic>>(context:context,builder:(c)=>StatefulBuilder(builder:(c,change)=>AlertDialog(
      title:Text(old==null?'Thêm danh mục':'Sửa danh mục'),
      content:SizedBox(width:400,child:Column(mainAxisSize:MainAxisSize.min,children:[
        TextField(controller:controller,maxLength:120,decoration:InputDecoration(labelText:'Tên danh mục',errorText:problem)),
        DropdownButtonFormField<String>(value:icon,isExpanded:true,decoration:const InputDecoration(labelText:'Biểu tượng'),items:ngotCategoryIcons.map((k)=>DropdownMenuItem(value:k,child:Row(children:[Icon(categoryIcon(k)),const SizedBox(width:8),Text(k)]))).toList(),onChanged:(v)=>change(()=>icon=v!)),
      ])),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Hủy')),FilledButton(onPressed:(){
        final n=controller.text.trim();
        if(n.isEmpty||n.toLowerCase()=='tất cả'||categories.any((v)=>v!=old&&v.toLowerCase()==n.toLowerCase())){change(()=>problem='Tên trống, trùng hoặc dành riêng');return;}
        Navigator.pop(c,{'name':n,'icon':icon,'visible':row?['visible']??true});
      },child:const Text('Lưu'))])));
    controller.dispose();
    if(result==null||!mounted)return;
    setState((){if(row==null){categoryRows.add(result);}else{final i=categoryRows.indexOf(row);if(i>=0){categoryRows[i]=result;for(final p in products){if(p['category']==old)p['category']=result['name'];}}}});
    await saveAll('Danh mục: ${result['name']}');
  }
  Future<void> deleteCategory(Map<String,dynamic> row) async {
    if(categoryRows.length<=1){toast('Phải giữ ít nhất một danh mục.');return;}
    final name=row['name']; final count=products.where((p)=>p['category']==name).length;
    final choices=categories.where((n)=>n!=name).toList(); var destination=choices.first;
    final yes=await showDialog<bool>(context:context,builder:(c)=>StatefulBuilder(builder:(c,change)=>AlertDialog(title:Text('Xóa $name?'),content:Column(mainAxisSize:MainAxisSize.min,children:[
      Text(count==0?'Danh mục trống.':'Chuyển $count sản phẩm/album trước khi xóa.'),
      if(count>0)DropdownButtonFormField<String>(value:destination,isExpanded:true,items:choices.map((n)=>DropdownMenuItem(value:n,child:Text(n,overflow:TextOverflow.ellipsis))).toList(),onChanged:(v)=>change(()=>destination=v!)),
    ]),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Hủy')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Xóa danh mục'))])));
    if(yes!=true||!mounted)return;
    setState((){for(final p in products){if(p['category']==name)p['category']=destination;}categoryRows.remove(row);});
    await saveAll('Xóa danh mục $name');
  }
  Widget categoriesPage() {
    final filtered=categoryRows.where((r)=>r['name'].toString().toLowerCase().contains(categoryQuery.toLowerCase())).toList();
    Widget tile(Map<String,dynamic> r,int i)=>ListTile(key:ValueKey(r['name']),leading:Icon(categoryIcon(r['icon'].toString()),color:gold),title:Text(r['name'].toString()),subtitle:Text('${products.where((p)=>p['category']==r['name']).length} mẫu · ${r['visible']==true?'Đang hiện':'Đang ẩn'}'),trailing:Row(mainAxisSize:MainAxisSize.min,children:[
      IconButton(tooltip:'Ẩn/hiện',icon:Icon(r['visible']==true?Icons.visibility:Icons.visibility_off),onPressed:(){setState(()=>r['visible']=r['visible']!=true);saveAll('Ẩn/hiện danh mục ${r['name']}');}),
      IconButton(tooltip:'Sửa',icon:const Icon(Icons.edit_outlined),onPressed:()=>editCategory(r)),
      IconButton(tooltip:'Xóa',icon:const Icon(Icons.delete_outline),onPressed:()=>deleteCategory(r)),
      if(categoryQuery.isEmpty)ReorderableDragStartListener(index:i,child:const Padding(padding:EdgeInsets.all(8),child:Icon(Icons.drag_handle))),
    ]));
    return panel(Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Wrap(spacing:12,runSpacing:8,crossAxisAlignment:WrapCrossAlignment.center,children:[Text('${categoryRows.length} danh mục',style:const TextStyle(fontWeight:FontWeight.bold)),FilledButton.icon(onPressed:()=>editCategory(),icon:const Icon(Icons.add),label:const Text('Thêm danh mục'))]),
      const SizedBox(height:12),TextField(decoration:const InputDecoration(labelText:'Tìm danh mục',prefixIcon:Icon(Icons.search)),onChanged:(v)=>setState(()=>categoryQuery=v)),
      const SizedBox(height:8),const Text('Kéo tay nắm để đổi thứ tự. Xóa danh mục không xóa sản phẩm.'),
      if(categoryQuery.isEmpty)ReorderableListView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),buildDefaultDragHandles:false,itemCount:categoryRows.length,itemBuilder:(c,i)=>tile(categoryRows[i],i),onReorder:(a,b){setState((){if(b>a)b--;categoryRows.insert(b,categoryRows.removeAt(a));});saveAll('Sắp xếp danh mục');})
      else for(var i=0;i<filtered.length;i++)tile(filtered[i],i),
    ]));
  }

  Widget optionsPage() {
    return panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final entry in optionGroups.entries) ...[
            Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w700, color: brown)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: entry.value.map((v) => Chip(label: Text(v))).toList(),
            ),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }

  final Set<String> selectedCatalogIds = <String>{};

  Future<void> bulkCatalogEdit() async {
    final ids=selectedCatalogIds.intersection(products.map((p)=>p['id'].toString()).toSet());
    if(ids.isEmpty)return;
    String? category, status;
    final ok=await showDialog<bool>(context:context,builder:(c)=>StatefulBuilder(builder:(c,update)=>AlertDialog(
      title:Text('Chỉnh sửa ${ids.length} nội dung'),
      content:SizedBox(width:420,child:Column(mainAxisSize:MainAxisSize.min,children:[
        DropdownButtonFormField<String>(isExpanded:true,value:category,decoration:const InputDecoration(labelText:'Chuyển danh mục (tùy chọn)'),items:categories.map((v)=>DropdownMenuItem(value:v,child:Text(v,overflow:TextOverflow.ellipsis))).toList(),onChanged:(v)=>update(()=>category=v)),
        DropdownButtonFormField<String>(value:status,decoration:const InputDecoration(labelText:'Trạng thái (tùy chọn)'),items:const [DropdownMenuItem(value:'Dự kiến hiển thị',child:Text('Hiển thị')),DropdownMenuItem(value:'Tạm ẩn',child:Text('Tạm ẩn')),DropdownMenuItem(value:'Bản nháp',child:Text('Bản nháp'))],onChanged:(v)=>update(()=>status=v)),
        const SizedBox(height:12),const Text('Chỉ thay đổi trường đã chọn. Không xóa ảnh, giá hoặc liên kết.'),
      ])),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Hủy')),FilledButton(onPressed:category==null&&status==null?null:()=>Navigator.pop(c,true),child:const Text('Áp dụng'))],
    )));
    if(ok!=true||!mounted)return;
    if(category!=null&&!categories.contains(category)){toast('Danh mục đã thay đổi. Vui lòng thử lại.');return;}
    setState((){for(final p in products){if(ids.contains(p['id'])){if(category!=null)p['category']=category;if(status!=null)p['status']=status;}}selectedCatalogIds.clear();});
    await saveAll('Chỉnh sửa hàng loạt ${ids.length} nội dung');
  }

  // NGOT_PIN_PRIORITY_V2: keep the manual order intact when pinning.
  Future<void> toggleCatalogPin(String id) async {
    final index=products.indexWhere((p)=>p['id']==id);
    if(index<0)return;
    final item=products[index];
    final wasPinned=item['pinned']==true;
    setState((){
      if(wasPinned){item['pinned']=false;item.remove('pinRank');}
      else {
        // Re-rank existing pins in their effective order; avoids unbounded counters.
        final indexed=products.asMap().entries.where((e)=>e.value['pinned']==true).toList();
        int rank(Map<String,dynamic> p){final v=p['pinRank'];return v is int&&v>0?v:0;}
        indexed.sort((a,b){final c=rank(b.value).compareTo(rank(a.value));return c!=0?c:a.key.compareTo(b.key);});
        for(var i=0;i<indexed.length;i++){indexed[i].value['pinRank']=indexed.length-i;}
        item['pinned']=true;item['pinRank']=indexed.length+1;
      }
    });
    await saveAll('${wasPinned?'Bỏ ghim':'Ghim lên đầu'} $id');
    if(mounted)toast(wasPinned?'Đã bỏ ghim — trở về thứ tự kéo thả.':'Đã ghim — ưu tiên đầu Bộ sưu tập.');
  }

  Widget productsPage() {
    final list = products
        .where((p) => ('${p['name']} ${p['id']}').toLowerCase().contains(query.toLowerCase()))
        .toList();

    final visibleIds=list.map((p)=>p['id'].toString()).toSet();
    final selectedCount=selectedCatalogIds.intersection(visibleIds).length;
    Widget tile(Map<String,dynamic> item,int index)=>Card(
      key:ValueKey(item['id']), margin:const EdgeInsets.only(bottom:12),elevation:0,color:Colors.white,
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16),side:const BorderSide(color:cardBorder)),
      child:ListTile(
        leading:Row(mainAxisSize:MainAxisSize.min,children:[
          Checkbox(value:selectedCatalogIds.contains(item['id']),onChanged:(v)=>setState((){if(v==true){selectedCatalogIds.add(item['id'].toString());}else{selectedCatalogIds.remove(item['id']);}})),
          ClipRRect(borderRadius:BorderRadius.circular(10),child:SizedBox(width:56,height:56,child:NgotCoverFrame(x:ngotCoverPosition(item['coverX']),y:ngotCoverPosition(item['coverY']),zoom:ngotCoverZoom(item['coverZoom']),image:(alignment)=>thumb(((item['photos'] as List?)?.isNotEmpty??false)?(item['photos'] as List).first as String:'',alignment:alignment)))),
        ]),title:Text(item['name'] as String),
        subtitle:Text('${item['id']} • ${item['category']} • ${item['status']} • ${item['kind']=='album'?'Album Facebook':ngotPriceLabel(item['priceMode']?.toString()??'consult',item['price'] is int?item['price'] as int:null)}'),
        trailing:Row(mainAxisSize:MainAxisSize.min,children:[
          IconButton(tooltip:item['pinned']==true?'Bỏ ghim':'Ghim lên đầu',onPressed:()=>toggleCatalogPin(item['id'].toString()),icon:Icon(item['pinned']==true?Icons.push_pin:Icons.push_pin_outlined,color:item['pinned']==true?gold:null)),
          IconButton(tooltip:'Sửa',onPressed:()=>editProduct(item),icon:const Icon(Icons.edit_outlined)),
          IconButton(tooltip:'Xóa',onPressed:()=>deleteProduct(item),icon:const Icon(Icons.delete_outline)),
          if(query.isEmpty)ReorderableDragStartListener(index:index,child:const Padding(padding:EdgeInsets.all(8),child:Icon(Icons.drag_handle))),
        ]),
      ));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: () => editProduct(),
              icon: const Icon(Icons.add),
              label: const Text('Thêm sản phẩm / album'),
            ),
            OutlinedButton.icon(
              onPressed: uploadNewMedia,
              icon: const Icon(Icons.upload_file_outlined),
              label: const Text('Tải ảnh thật'),
            ),
            OutlinedButton.icon(
              onPressed: () => setState(() => page = 8),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Thư viện ảnh'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        searchBox('Tìm tên hoặc mã bánh'),
        const SizedBox(height: 12),
        Wrap(spacing:12,runSpacing:8,crossAxisAlignment:WrapCrossAlignment.center,children:[
          OutlinedButton(onPressed:list.isEmpty?null:()=>setState((){if(selectedCount==visibleIds.length){selectedCatalogIds.removeAll(visibleIds);}else{selectedCatalogIds.addAll(visibleIds);}}),child:Text(selectedCount==visibleIds.length&&list.isNotEmpty?'Bỏ chọn kết quả':'Chọn tất cả kết quả')),
          Text('Đã chọn ${selectedCatalogIds.intersection(products.map((p)=>p['id'].toString()).toSet()).length}'),
          FilledButton.icon(onPressed:selectedCatalogIds.isEmpty?null:bulkCatalogEdit,icon:const Icon(Icons.edit_note),label:const Text('Chỉnh sửa hàng loạt')),
          TextButton(onPressed:()=>setState(()=>selectedCatalogIds.clear()),child:const Text('Bỏ chọn')),
        ]),
        const Text('Kéo tay nắm để sắp xếp. Mục ghim gần nhất đứng đầu website ở chế độ Mặc định. Bỏ ghim sẽ trở về thứ tự kéo thả.'),
        const SizedBox(height:8),
        if(list.isEmpty)panel(const Text('Chưa có sản phẩm nào phù hợp.'))
        else if(query.isEmpty)ReorderableListView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),buildDefaultDragHandles:false,itemCount:products.length,itemBuilder:(c,i)=>tile(products[i],i),onReorder:(a,b){setState((){if(b>a)b--;products.insert(b,products.removeAt(a));});saveAll('Sắp xếp bộ sưu tập');})
        else for(var i=0;i<list.length;i++)tile(list[i],i),
      ],
    );
  }

  Future<void> deleteProduct(Map<String, dynamic> product) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Xóa sản phẩm?'),
        content: Text('Xóa "${product['name']}" khỏi danh sách quản trị cục bộ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Hủy')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Xóa')),
        ],
      ),
    );
    if (ok == true) {
      setState(() {products.remove(product);selectedCatalogIds.remove(product['id']);});
      await saveAll('Xóa sản phẩm ${product['id']}');
    }
  }

  Future<void> uploadNewMedia() async {
    final picked = await pickMediaFromDevice();
    if (picked == null) {
      toast('Chưa chọn tệp nào hoặc nền tảng này chưa hỗ trợ tải trực tiếp.');
      return;
    }
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    setState(() {
      uploads.insert(0, {
        'id': id,
        'name': picked.name,
        'data': picked.dataUrl,
        'type': picked.isVideo ? 'video' : 'image',
      });
    });
    await saveAll('Tải lên ${picked.name}');
  }

  Future<String?> promptUrl() async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Nhập URL ảnh / video'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'https://... hoặc đường dẫn CDN',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Hủy')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Dùng URL')),
        ],
      ),
    );
    if (ok == true && controller.text.trim().isNotEmpty) {
      return controller.text.trim();
    }
    return null;
  }

  Future<String?> chooseMedia({bool video = false}) async {
    return showDialog<String>(
      context: context,
      builder: (c) {
        String localQuery = '';
        return StatefulBuilder(
          builder: (context, setInner) {
            final items = mediaItems.where((ref) {
              final resolved = resolvePath(ref);
              final okType = video ? isVideo(resolved) : isRaster(resolved) || isRemoteUrl(resolved);
              return okType && ('$ref ${assetName(ref)}').toLowerCase().contains(localQuery.toLowerCase());
            }).toList();

            return AlertDialog(
              title: const Text('Chọn hình ảnh / video'),
              content: SizedBox(
                width: 760,
                height: 520,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            onChanged: (v) => setInner(() => localQuery = v),
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.search),
                              hintText: 'Tìm theo tên tài nguyên',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.icon(
                          onPressed: () async {
                            final picked = await pickMediaFromDevice(video: video);
                            if (picked != null && mounted) {
                              final id = DateTime.now().microsecondsSinceEpoch.toString();
                              setState(() {
                                uploads.insert(0, {
                                  'id': id,
                                  'name': picked.name,
                                  'data': picked.dataUrl,
                                  'type': picked.isVideo ? 'video' : 'image',
                                });
                              });
                              await saveAll('Tải lên ${picked.name}');
                              if (context.mounted) Navigator.pop(context, 'upload::$id');
                            }
                          },
                          icon: const Icon(Icons.upload_file),
                          label: const Text('Tải từ máy'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () async {
                          final url = await promptUrl();
                          if (url != null && context.mounted) Navigator.pop(context, url);
                        },
                        icon: const Icon(Icons.link),
                        label: const Text('Dùng URL ảnh / video'),
                      ),
                    ),
                    const Divider(),
                    Expanded(
                      child: items.isEmpty
                          ? const Center(
                              child: Text('Chưa có tài nguyên nào. Hãy tải ảnh từ máy hoặc dùng URL.'),
                            )
                          : GridView.extent(
                              maxCrossAxisExtent: 180,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                              childAspectRatio: .82,
                              children: [
                                for (final ref in items)
                                  InkWell(
                                    onTap: () => Navigator.pop(context, ref),
                                    child: Card(
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        side: const BorderSide(color: cardBorder),
                                      ),
                                      child: Column(
                                        children: [
                                          Expanded(
                                            child: ClipRRect(
                                              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                                              child: SizedBox(width: double.infinity, child: thumb(ref)),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(8),
                                            child: Text(
                                              assetName(ref),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
              actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Đóng'))],
            );
          },
        );
      },
    );
  }

  Future<void> editProduct([Map<String, dynamic>? source]) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => ProductEditor(
          initial: source,
          categories: categories,
          ids: products.where((e) => e != source).map((e) => e['id'] as String).toSet(),
          thumb: thumb,
          pickMedia: chooseMedia,
        ),
      ),
    );
    if (result == null || !mounted) return;

    setState(() {
      if (source == null) {
        products.insert(0, result);
      } else {
        final index = products.indexOf(source);
        if (index >= 0) {products[index] = {...source,...result};selectedCatalogIds.remove(source['id']);}
      }
    });
    await saveAll('${source == null ? 'Tạo' : 'Sửa'} sản phẩm ${result['id']}');
  }

  Widget mediaLibraryPage({bool slotMode = false}) {
    final list = mediaItems.where((ref) {
      final searchable = '$ref ${assetName(ref)}';
      final group = groupOf(ref);
      return (mediaGroup == 'Tất cả' || group == mediaGroup) &&
          searchable.toLowerCase().contains(query.toLowerCase());
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(slotMode
            ? 'Chọn vị trí ảnh để lưu bản nháp thay thế giao diện web.'
            : 'Ảnh thật lấy từ AssetManifest + ảnh/video tải lên cục bộ trong trình duyệt.'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: uploadNewMedia,
              icon: const Icon(Icons.upload_file_outlined),
              label: const Text('Tải ảnh / video từ máy'),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                final url = await promptUrl();
                if (url != null) {
                  final id = DateTime.now().microsecondsSinceEpoch.toString();
                  setState(() {
                    uploads.insert(0, {
                      'id': id,
                      'name': url.split('/').last,
                      'data': url,
                      'type': isVideo(url) ? 'video' : 'image',
                    });
                  });
                  await saveAll('Thêm URL media');
                }
              },
              icon: const Icon(Icons.link),
              label: const Text('Thêm URL'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        searchBox('Tìm tài nguyên'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final g in ['Tất cả', 'Tải lên', 'Trang chủ', 'Về NGỌT', 'Bộ sưu tập', 'Toàn hệ thống'])
              ChoiceChip(
                label: Text(g),
                selected: mediaGroup == g,
                onSelected: (_) => setState(() => mediaGroup = g),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text('${list.length} tài nguyên'),
        const SizedBox(height: 12),
        if (list.isEmpty)
          panel(
            const Text('Chưa có ảnh nào hiển thị. Hãy tải ảnh từ máy hoặc kiểm tra lại thư mục assets của dự án.'),
          )
        else
          GridView.extent(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            maxCrossAxisExtent: 240,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: .84,
            children: [
              for (final ref in list)
                Card(
                  elevation: 0,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: thumb(replacements[ref] ?? ref)),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(assetName(ref), maxLines: 2, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 4),
                            Text(groupOf(ref), style: const TextStyle(fontSize: 11, color: gold)),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: TextButton(
                                    onPressed: () => showDialog<void>(
                                      context: context,
                                      builder: (c) => AlertDialog(
                                        title: Text(assetName(ref)),
                                        content: SizedBox(width: 650, height: 420, child: thumb(replacements[ref] ?? ref, fit: BoxFit.contain)),
                                        actions: [
                                          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Đóng')),
                                        ],
                                      ),
                                    ),
                                    child: const Text('Xem'),
                                  ),
                                ),
                                if (slotMode)
                                  Expanded(
                                    child: TextButton(
                                      onPressed: () => replaceSlot(ref),
                                      child: const Text('Thay'),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Future<void> replaceSlot(String slot) async {
    final selected = await chooseMedia(video: isVideo(resolvePath(slot)));
    if (selected == null) return;
    setState(() => replacements[slot] = selected);
    await saveAll('Thay ảnh vị trí ${assetName(slot)}');
  }

  List<Map<String,dynamic>> get pressRows=>ngotPressRows(contact['cms.$ngotPressKey']);
  Future<void> savePress(List<Map<String,dynamic>> rows,String event) async {
    if(!mounted)return;
    setState(()=>contact['cms.$ngotPressKey']=jsonEncode(rows));
    await saveAll(event);
  }
  Widget pressPage(){
    final rows=pressRows;
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      panel(Wrap(spacing:12,runSpacing:8,crossAxisAlignment:WrapCrossAlignment.center,children:[Text('${rows.length} bài báo'),FilledButton.icon(onPressed:rows.length>=100?null:()=>editPress(),icon:const Icon(Icons.add),label:const Text('Thêm bài báo')),const Text('Kéo thả để đổi thứ tự gốc; bài ghim mới nhất ưu tiên trên web.')])),
      if(rows.isEmpty)const Text('Chưa có bài báo.'),
      ReorderableListView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),buildDefaultDragHandles:false,itemCount:rows.length,onReorder:(a,b){if(b>a)b--;rows.insert(b,rows.removeAt(a));savePress(rows,'Sắp xếp báo chí');},itemBuilder:(c,i){final r=rows[i];return Card(key:ValueKey(r['id']),child:Padding(padding:const EdgeInsets.all(8),child:Row(children:[
        ReorderableDragStartListener(index:i,child:const Icon(Icons.drag_indicator)),const SizedBox(width:8),SizedBox(width:92,height:69,child:pressFrame(r)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(r['source'].toString(),style:const TextStyle(fontWeight:FontWeight.bold)),Text(r['title'].toString()),Text(r['visible']==true?'Đang hiện':'Đang ẩn')])),
        Wrap(children:[IconButton(tooltip:'Ghim / bỏ ghim',icon:Icon((r['pin'] as num? ?? 0)>0?Icons.push_pin:Icons.push_pin_outlined),onPressed:(){r['pin']=(r['pin'] as num? ?? 0)>0?0:DateTime.now().microsecondsSinceEpoch;savePress(rows,'Ghim báo chí');}),IconButton(tooltip:'Ẩn / hiện',icon:Icon(r['visible']==true?Icons.visibility:Icons.visibility_off),onPressed:(){r['visible']=r['visible']!=true;savePress(rows,'Ẩn/hiện báo chí');}),IconButton(tooltip:'Sửa',icon:const Icon(Icons.edit_outlined),onPressed:()=>editPress(r)),IconButton(tooltip:'Xóa',icon:const Icon(Icons.delete_outline),onPressed:()async{final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Xóa bài báo?'),content:Text(r['title'].toString()),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Hủy')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Xóa'))]));if(ok==true&&mounted){final latest=pressRows..removeWhere((e)=>e['id']==r['id']);await savePress(latest,'Xóa bài báo');}})])
      ])));}),cmsPage(onlyGroup:'Báo chí'),
    ]);
  }
  Widget pressFrame(Map<String,dynamic> r)=>NgotCoverFrame(x:ngotCoverPosition(r['x']),y:ngotCoverPosition(r['y']),zoom:ngotCoverZoom(r['zoom']),image:(a)=>thumb(r['image']?.toString()??'',alignment:a));
  Future<void> editPress([Map<String,dynamic>? original]) async {
    final r=Map<String,dynamic>.from(original??{'id':'press-${DateTime.now().microsecondsSinceEpoch}','image':'','fallback':'','logo':'','visible':true,'pin':0,'x':0.0,'y':0.0,'zoom':1.0});
    final source=TextEditingController(text:r['source']?.toString()??'');final title=TextEditingController(text:r['title']?.toString()??'');final url=TextEditingController(text:r['url']?.toString()??'');
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,update)=>AlertDialog(title:Text(original==null?'Thêm bài báo':'Sửa bài báo'),content:SizedBox(width:480,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      TextField(controller:source,maxLength:150,decoration:const InputDecoration(labelText:'Tên đơn vị báo chí')),TextField(controller:title,maxLength:500,decoration:const InputDecoration(labelText:'Tiêu đề bài báo')),TextField(controller:url,decoration:const InputDecoration(labelText:'Đường dẫn HTTPS bài báo')),
      const SizedBox(height:12),AspectRatio(aspectRatio:4/3,child:GestureDetector(onPanUpdate:(d)=>update((){r['x']=ngotCoverPosition(ngotCoverPosition(r['x'])-d.delta.dx/100);r['y']=ngotCoverPosition(ngotCoverPosition(r['y'])-d.delta.dy/100);}),child:pressFrame(r))),
      OutlinedButton.icon(onPressed:()async{final v=await chooseMedia();if(v!=null&&ctx.mounted)update((){r['image']=v;r['fallback']='';r['x']=0.0;r['y']=0.0;r['zoom']=1.0;});},icon:const Icon(Icons.image),label:const Text('Chọn / tải ảnh đại diện')),
      const Text('Zoom ảnh'),Slider(min:1,max:3,value:ngotCoverZoom(r['zoom']),onChanged:(v)=>update(()=>r['zoom']=v)),const Text('Vị trí ngang'),Slider(min:-1,max:1,value:ngotCoverPosition(r['x']),onChanged:(v)=>update(()=>r['x']=v)),const Text('Vị trí dọc'),Slider(min:-1,max:1,value:ngotCoverPosition(r['y']),onChanged:(v)=>update(()=>r['y']=v)),TextButton(onPressed:()=>update((){r['x']=0.0;r['y']=0.0;r['zoom']=1.0;}),child:const Text('Đặt lại khung ảnh')),
      if((r['logo']?.toString()??'').isNotEmpty)SizedBox(height:56,child:thumb(r['logo'].toString(),fit:BoxFit.contain)),Wrap(children:[OutlinedButton.icon(onPressed:()async{final v=await chooseMedia();if(v!=null&&ctx.mounted)update(()=>r['logo']=v);},icon:const Icon(Icons.upload_file),label:const Text('Chọn / tải logo báo chí')),TextButton(onPressed:()=>update(()=>r['logo']=''),child:const Text('Bỏ logo'))]),SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Hiển thị trên web'),value:r['visible']==true,onChanged:(v)=>update(()=>r['visible']=v)),
    ]))),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Hủy')),FilledButton(onPressed:(){if(source.text.trim().isEmpty||title.text.trim().isEmpty||!ngotPressUrl(url.text.trim())||(r['image']?.toString()??'').isEmpty){toast('Nhập tên báo, tiêu đề, URL HTTPS và chọn ảnh.');return;}r['source']=source.text.trim();r['title']=title.text.trim();r['url']=url.text.trim();Navigator.pop(ctx,true);},child:const Text('Lưu'))])));
    source.dispose();title.dispose();url.dispose();if(ok!=true||!mounted)return;final rows=pressRows;final i=rows.indexWhere((e)=>e['id']==r['id']);if(i<0){rows.add(r);}else{rows[i]=r;}await savePress(rows,'Lưu bài báo');
  }

  Widget cmsPage({String? onlyGroup}) {
    if (onlyGroup == 'Chính sách') return NgotPolicyEditor(values: {for(final e in contact.entries) if(e.key.startsWith('cms.')) e.key.substring(4):e.value}, onSave: (i, value) async {setState(() {final k='cms.${policyStorageKey(i)}';if(value==null){contact.remove(k);}else{contact[k]=value;}});await saveAll('Cập nhật khối chính sách $i');});
    final entries = ngotCmsFields.entries.where((e) => e.value.$1 != 'Chính sách' && (onlyGroup == null || e.value.$1 == onlyGroup)).toList();
    final groups = entries.map((e) => e.value.$1).toSet();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      panel(const Text('Chỉnh sửa nội dung đang hiển thị. Bấm Lưu để AutoSync xuất bản. Khôi phục sẽ dùng nội dung gốc.')),
      if(onlyGroup==null) ExpansionTile(title:const Text('Chính sách khách hàng — 6 trình chỉnh sửa'),children:[cmsPage(onlyGroup:'Chính sách')]),
      for (final group in groups) ...[
        const SizedBox(height: 16), Text(group, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: brown)),
        for (final e in entries.where((e) => e.value.$1 == group)) ...[
          const SizedBox(height: 8), panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Expanded(child: Text(e.value.$2, style: const TextStyle(fontWeight: FontWeight.bold))),
              TextButton(onPressed: () => editLongText(e.value.$2, contact['cms.'+e.key] ?? e.value.$3, (v) async {
                if (v.isEmpty) { toast('Nội dung không được để trống.'); return; }
                if (v.length > 12000) { toast('Nội dung quá dài.'); return; }
                if (e.key == 'contact.messenger' && !NgotCms.validMessenger(v)) { toast('Chỉ dùng liên kết HTTPS m.me.'); return; }
                setState(() => contact['cms.'+e.key] = v);
                await saveAll('Cập nhật nội dung '+e.key);
              }), child: const Text('Sửa')),
              if (contact.containsKey('cms.'+e.key)) TextButton(onPressed: () async {
                setState(() => contact.remove('cms.'+e.key));
                await saveAll('Khôi phục nội dung '+e.key);
              }, child: const Text('Khôi phục')),
            ]), Text(contact['cms.'+e.key] ?? e.value.$3),
          ])),
        ],
      ],
    ]);
  }

  Widget policyPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final e in policies.entries) ...[
          panel(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        e.key,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: brown),
                      ),
                    ),
                    IconButton(
                      onPressed: () => editLongText(e.key, e.value, (v) async {
                        setState(() => policies[e.key] = v);
                        await saveAll('Cập nhật ${e.key}');
                      }),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(e.value),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget contactPage() {
    return panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final e in contact.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 170,
                    child: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w700, color: brown)),
                  ),
                  Expanded(child: Text(e.value.isEmpty ? 'Chưa cập nhật' : e.value)),
                  TextButton(
                    onPressed: () => editShortText(e.key, e.value, (v) async {
                      setState(() => contact[e.key] = v);
                      await saveAll('Cập nhật ${e.key}');
                    }),
                    child: const Text('Sửa'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> editShortText(String title, String initial, Future<void> Function(String) onSave) async {
    final controller = TextEditingController(text: initial);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: TextField(controller: controller, decoration: const InputDecoration(border: OutlineInputBorder())),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Hủy')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Lưu')),
        ],
      ),
    );
    if (ok == true) await onSave(controller.text.trim());
  }

  Future<void> editLongText(String title, String initial, Future<void> Function(String) onSave) async {
    final controller = TextEditingController(text: initial);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 680,
          child: TextField(
            controller: controller,
            maxLines: 16,
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Hủy')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Lưu')),
        ],
      ),
    );
    if (ok == true) await onSave(controller.text.trim());
  }

  Widget historyPage() {
    return panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (history.isEmpty) const Text('Chưa có thay đổi nào.'),
          for (final item in history)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Text(item),
            ),
        ],
      ),
    );
  }


}

class ProductEditor extends StatefulWidget {
  final Map<String, dynamic>? initial;
  final Set<String> ids;
  final List<String> categories;
  final Widget Function(String, {BoxFit fit, Alignment alignment}) thumb;
  final Future<String?> Function({bool video}) pickMedia;

  const ProductEditor({
    super.key,
    required this.initial,
    required this.ids,
    required this.categories,
    required this.thumb,
    required this.pickMedia,
  });

  @override
  State<ProductEditor> createState() => _ProductEditorState();
}

class _ProductEditorState extends State<ProductEditor> {
  final form = GlobalKey<FormState>();

  late TextEditingController name;
  late TextEditingController id;
  late TextEditingController description;
  late TextEditingController albumUrl, price;
  double coverX=0, coverY=0, coverZoom=1;
  double coverValue(dynamic v) => v is num && v.isFinite ? v.toDouble().clamp(-1.0,1.0).toDouble() : 0.0;
  late String kind, priceMode;
  late String category;
  late String status;
  late List<String> photos;
  late Map<String, List<String>> options;

  @override
  void initState() {
    super.initState();
    final data = widget.initial ?? {};
    name = TextEditingController(text: data['name'] as String? ?? '');
    id = TextEditingController(text: data['id'] as String? ?? '');
    description = TextEditingController(text: data['description'] as String? ?? '');
    kind=data['kind']=='album'?'album':'product';
    coverX=coverValue(data['coverX']); coverY=coverValue(data['coverY']); coverZoom=ngotCoverZoom(data['coverZoom']);
    priceMode=['fixed','from'].contains(data['priceMode'])?data['priceMode'] as String:'consult';
    albumUrl=TextEditingController(text:data['albumUrl']?.toString()??'');
    price=TextEditingController(text:data['price']?.toString()??'');
    category = widget.categories.contains(data['category'])?data['category'] as String:widget.categories.first;
    status = data['status'] as String? ?? 'Bản nháp';
    if(status=='Hiển thị (bản nhập)') status='Hiển thị (bản nháp)';
    photos = List<String>.from(data['photos'] as List? ?? []);
    options = {
      for (final e in (data['options'] as Map? ?? {}).entries)
        e.key as String: List<String>.from(e.value as List),
    };
  }

  @override
  void dispose() {
    name.dispose();
    id.dispose();
    description.dispose();
    albumUrl.dispose();price.dispose();
    super.dispose();
  }

  InputDecoration deco(String label) => InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      );

  Future<void> editCover() async {
    double x=coverX,y=coverY,z=coverZoom;
    final result=await showDialog<List<double>>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,update)=>AlertDialog(
      title:const Text('Chỉnh khung ảnh bìa'),
      content:SizedBox(width:480,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
        const Text('Kéo ảnh để chọn phần muốn hiển thị. Ảnh gốc được giữ nguyên.'),
        const SizedBox(height:12),
        LayoutBuilder(builder:(context,c)=>GestureDetector(
          onPanUpdate:(d)=>update((){x=(x-d.delta.dx/c.maxWidth*4).clamp(-1.0,1.0).toDouble();y=(y-d.delta.dy/(c.maxWidth/1.62)*4).clamp(-1.0,1.0).toDouble();}),
          child:ClipRRect(borderRadius:BorderRadius.circular(12),child:AspectRatio(aspectRatio:1.62,child:NgotCoverFrame(x:x,y:y,zoom:z,image:(alignment)=>widget.thumb(photos.first,fit:BoxFit.cover,alignment:alignment)))),
        )),
        const SizedBox(height:10),
        Text('Phóng to / thu nhỏ: ${z.toStringAsFixed(2)}x'), Slider(min:1,max:3,divisions:80,value:z,onChanged:(v)=>update(()=>z=v)),
        const Text('Vị trí ngang'), Slider(min:-1,max:1,value:x,onChanged:(v)=>update(()=>x=v)),
        const Text('Vị trí dọc'), Slider(min:-1,max:1,value:y,onChanged:(v)=>update(()=>y=v)),
        TextButton(onPressed:()=>update((){x=0;y=0;z=1;}),child:const Text('Đặt lại khung ảnh')),
        const Text('Khung xem trước gần đúng trên máy tính; điện thoại có tỷ lệ khác.',style:TextStyle(fontSize:12)),
      ]))),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Hủy')),FilledButton(onPressed:()=>Navigator.pop(ctx,<double>[x,y,z]),child:const Text('Áp dụng'))],
    )));
    if(result!=null&&mounted)setState((){coverX=result[0];coverY=result[1];coverZoom=result[2];});
  }

  void submit() {
    if (!form.currentState!.validate()) return;
    if(photos.isEmpty && kind=='album'){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Chọn ảnh bìa album trước khi lưu')));return;}
    Navigator.pop(context, <String, dynamic>{
      'name': name.text.trim(),
      'id': id.text.trim(),
      'description': description.text.trim(),
      'category': category,
      'status': status,
      'photos': photos,
      'options': options,
      'kind':kind,
      'coverX':coverX,
      'coverY':coverY,
      'coverZoom':coverZoom,
      'albumUrl':kind=='album'?ngotFacebookAlbum(albumUrl.text)?.toString():null,
      'priceMode':kind=='product'?priceMode:'consult',
      'price':kind=='product'&&priceMode!='consult'?int.tryParse(price.text.trim().replaceAll(RegExp(r'[. ,]'),'')):null,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: Text(widget.initial == null ? 'Thêm vào bộ sưu tập' : 'Chỉnh sửa nội dung'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Form(
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(value:kind,decoration:deco('Loại nội dung'),items:const [DropdownMenuItem(value:'product',child:Text('Sản phẩm trên website')),DropdownMenuItem(value:'album',child:Text('Album Facebook'))],onChanged:widget.initial==null?(v)=>setState(()=>kind=v!):null),
                  const SizedBox(height:12),
                  if(kind=='album') TextFormField(controller:albumUrl,decoration:deco('Đường dẫn album Facebook (HTTPS)'),validator:(v)=>ngotFacebookAlbum(v??'')==null?'Nhập link Facebook hợp lệ':null) else ...[
                    DropdownButtonFormField<String>(value:priceMode,decoration:deco('Hiển thị giá'),items:const [DropdownMenuItem(value:'consult',child:Text('Liên hệ tư vấn')),DropdownMenuItem(value:'fixed',child:Text('Giá cố định')),DropdownMenuItem(value:'from',child:Text('Giá tham khảo (Từ...)'))],onChanged:(v)=>setState(()=>priceMode=v!)),
                    if(priceMode!='consult')...[
                      const SizedBox(height:12),
                      TextFormField(controller:price,keyboardType:TextInputType.number,decoration:deco('Giá (VNĐ)'),validator:(v){final n=int.tryParse((v??'').trim().replaceAll(RegExp(r'[. ,]'),''));return n==null||n<=0||n>1000000000?'Nhập giá từ 1 đến 1.000.000.000 đ':null;}),
                    ],
                  ],
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: name,
                    decoration: deco(kind=='album'?'Tên album *':'Tên sản phẩm *'),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Nhập tên sản phẩm' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: id,
                    decoration: deco('Mã sản phẩm *'),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Nhập mã sản phẩm';
                      if (widget.ids.contains(v.trim())) return 'Mã sản phẩm đã tồn tại';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: category,
                    isExpanded: true,
                    decoration: deco('Danh mục'),
                    items: widget.categories.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (v) => setState(() => category = v!),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: description,
                    maxLines: 4,
                    decoration: deco('Mô tả'),
                  ),
                  const SizedBox(height: 16),
                  Text(kind=='album'?'Ảnh bìa album':'Ảnh sản phẩm', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: brown)),
                  if(photos.isNotEmpty) ...[
                    const SizedBox(height:8),
                    Align(alignment:Alignment.centerLeft,child:OutlinedButton.icon(onPressed:editCover,icon:const Icon(Icons.crop),label:const Text('Chỉnh khung ảnh bìa'))),
                    const SizedBox(height:8),
                    Align(alignment:Alignment.centerLeft,child:SizedBox(width:320,child:ClipRRect(borderRadius:BorderRadius.circular(12),child:AspectRatio(aspectRatio:1.62,child:NgotCoverFrame(x:coverX,y:coverY,zoom:coverZoom,image:(alignment)=>widget.thumb(photos.first,fit:BoxFit.cover,alignment:alignment)))))),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (int i = 0; i < photos.length; i++)
                        SizedBox(
                          width: 160,
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: SizedBox(width: 160, height: kind=='album'&&i==0?160/1.62:125, child: i==0?NgotCoverFrame(x:coverX,y:coverY,zoom:coverZoom,image:(alignment)=>widget.thumb(photos[i],fit:BoxFit.cover,alignment:alignment)):widget.thumb(photos[i],fit:BoxFit.cover)),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                i == 0 ? 'Ảnh đại diện' : 'Ảnh ${i + 1}',
                                style: const TextStyle(fontSize: 12, color: gold),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    tooltip: 'Đặt làm ảnh đại diện',
                                    onPressed: i == 0
                                        ? null
                                        : () => setState(() {
                                              photos.insert(0, photos.removeAt(i));
                                              coverX=0;coverY=0;coverZoom=1;
                                            }),
                                    icon: const Icon(Icons.star_outline),
                                  ),
                                  IconButton(
                                    tooltip: 'Xóa ảnh',
                                    onPressed: () => setState(() {photos.removeAt(i);if(i==0){coverX=0;coverY=0;coverZoom=1;}}),
                                    icon: const Icon(Icons.delete_outline),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      SizedBox(
                        width: 210,
                        child: Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: const BorderSide(color: cardBorder),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text('Thêm ảnh thật', style: TextStyle(fontWeight: FontWeight.w700)),
                                const SizedBox(height: 10),
                                FilledButton.icon(
                                  onPressed: () async {
                                    final value = await widget.pickMedia(video: false);
                                    if (value != null && mounted) {
                                      setState(() => photos.add(value));
                                    }
                                  },
                                  icon: const Icon(Icons.add_photo_alternate_outlined),
                                  label: const Text('Chọn / tải ảnh'),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Bạn có thể dùng ảnh có sẵn, tải từ máy hoặc dán URL.',
                                  style: TextStyle(fontSize: 12, color: gold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if(kind=='product') const Text('Tùy chọn cho sản phẩm', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: brown)),
                  const SizedBox(height: 8),
                  if(kind=='product') for (final entry in optionGroups.entries) ...[
                    Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final value in entry.value)
                          FilterChip(
                            label: Text(value),
                            selected: options[entry.key]?.contains(value) ?? false,
                            onSelected: (selected) {
                              setState(() {
                                final list = options.putIfAbsent(entry.key, () => []);
                                if (selected) {
                                  if (!list.contains(value)) list.add(value);
                                } else {
                                  list.remove(value);
                                }
                              });
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  DropdownButtonFormField<String>(
                    value: status,
                    decoration: deco('Trạng thái'),
                    items: const [
                      'Bản nháp',
                      'Hiển thị (bản nháp)',
                      'Dự kiến hiển thị',
                      'Tạm ẩn',
                    ].map((e) => DropdownMenuItem(value: e, child: Text(e=='Hiển thị (bản nháp)'?'Hiển thị (trạng thái cũ)':e=='Dự kiến hiển thị'?'Hiển thị trên website':e))).toList(),
                    onChanged: (v) => setState(() => status = v!),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(onPressed: submit, child: Text(kind=='album'?'Lưu album':'Lưu sản phẩm')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  final String text;
  const _Bullet(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 3),
            child: Icon(Icons.check_circle_outline, size: 18, color: gold),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
