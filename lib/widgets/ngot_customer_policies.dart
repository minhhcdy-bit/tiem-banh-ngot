import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/ngot_cms.dart';
import '../services/ngot_visual_scope.dart';
import '../services/ngot_policy_blocks.dart';
import '../services/contact_service.dart';
import 'ngot_burgundy.dart';

class NgotCustomerPolicies extends StatefulWidget {
 const NgotCustomerPolicies({super.key});
 @override State<NgotCustomerPolicies> createState()=>_NgotCustomerPoliciesState();
}
class _NgotCustomerPoliciesState extends State<NgotCustomerPolicies>{
 int selected=0;
 static const brown=Color(0xFF3A2620), gold=Color(0xFFA8834F);
 @override Widget build(BuildContext context)=>Container(width:double.infinity,color:const Color(0xFFF4E8E2),padding:const EdgeInsets.symmetric(horizontal:20,vertical:44),child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:1000),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 // NGOT_POLISH_V1 — tiêu đề theo bộ Burgundy.
 Text('CHÍNH SÁCH KHÁCH HÀNG',textAlign:TextAlign.center,style:NB.mono(12,NB.berry)),const SizedBox(height:14),
 Text('Trân trọng từng chiếc bánh,',textAlign:TextAlign.center,style:NB.display(36,height:1.15)),
 Center(child:NbGradientText('gửi trọn niềm tin',style:NB.display(36,style:FontStyle.italic,height:1.2))),const SizedBox(height:28),
 Wrap(alignment:WrapAlignment.center,spacing:8,runSpacing:8,children:[for(int i=0;i<policyNames.length;i++)ChoiceChip(label:Text(policyTabs[i]),selected:selected==i,showCheckmark:false,backgroundColor:Colors.white,selectedColor:NB.wine,labelStyle:NB.sans(13.5,color:selected==i?NB.cream:NB.ink,height:1.3),onSelected:(_)=>setState(()=>selected=i))]),const SizedBox(height:24),
 Text(policyNames[selected],textAlign:TextAlign.center,style:NB.display(28,color:NB.wine,weight:FontWeight.w600,height:1.2)),const SizedBox(height:20),
 ValueListenableBuilder<Map<String,String>>(valueListenable:NgotCms.changes,builder:(context,values,_)=>policyBody(policyBlocks(selected,NgotVisualScope.of(context)?.content??values))),
 const Divider(color:Color(0xFFE7D8CC)),Wrap(alignment:WrapAlignment.spaceBetween,children:[TextButton(onPressed:selected==0?null:()=>setState(()=>selected--),child:const Text('‹ Trước')),TextButton(onPressed:selected==policyNames.length-1?null:()=>setState(()=>selected++),child:const Text('Tiếp theo ›'))]),const SizedBox(height:20),
 Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(gradient:NB.heroGradient,borderRadius:BorderRadius.circular(18)),child:Column(children:[const Icon(Icons.favorite_border,color:gold,size:30),const SizedBox(height:10),Text('Ngọt luôn đồng hành cùng bạn',textAlign:TextAlign.center,style:GoogleFonts.playfairDisplay(color:brown,fontSize:24)),const SizedBox(height:12),FilledButton.icon(style:FilledButton.styleFrom(backgroundColor:NB.berry,foregroundColor:NB.cream),onPressed:()=>ContactService.openMessenger(context),icon:const Icon(Icons.chat_bubble_outline),label:const Text('Liên hệ tư vấn ngay')),const SizedBox(height:8),const NgotCmsText('contact.phone','0911 398 999 – 0915 160 170',style:TextStyle(color:brown))]))
 ]))));
}
