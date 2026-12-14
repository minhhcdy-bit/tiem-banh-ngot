// NGOT collection entry helpers.
Uri? ngotFacebookAlbum(String value) {
  final u=Uri.tryParse(value.trim());
  if(u==null || u.scheme!='https' || u.userInfo.isNotEmpty || u.hasPort && u.port!=443) return null;
  final host=u.host.toLowerCase();
  if(!['facebook.com','www.facebook.com','m.facebook.com','web.facebook.com','fb.com','www.fb.com'].contains(host) || u.path.isEmpty || u.path=='/') return null;
  return u;
}
String ngotPriceLabel(String mode,int? price) {
  if(!['fixed','from'].contains(mode)||price==null||price<=0) return 'Liên hệ báo giá';
  final digits=price.toString(); final out=StringBuffer();
  for(var i=0;i<digits.length;i++){if(i>0&&(digits.length-i)%3==0)out.write('.');out.write(digits[i]);}
  return '${mode=='from'?'Từ ':''}$out đ';
}
