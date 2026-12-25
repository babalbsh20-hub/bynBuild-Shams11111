import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'config.dart';

const purple = Color(0xFF19072F);
const purple2 = Color(0xFF321064);
const violet = Color(0xFF7419D8);
const gold = Color(0xFFFFC83D);
const pale = Color(0xFFF3E9FF);
const green = Color(0xFF16C85A);

Future<void> openLink(String value) async {
  final uri = Uri.parse(value);
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

void main() => runApp(const BabaFactoryApp());

class BabaFactoryApp extends StatelessWidget {
  const BabaFactoryApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: appTitle,
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: purple,
      colorScheme: ColorScheme.fromSeed(seedColor: gold, brightness: Brightness.dark),
      fontFamily: 'Roboto',
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: const Color(0xFFF4EDFF),
        labelStyle: const TextStyle(color: purple2),
        hintStyle: const TextStyle(color: Colors.black45),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
    ),
    home: const LockScreen(),
  );
}

class Api {
  static Uri url(String path) => Uri.parse('$apiBaseUrl$path');
  static Future<Map<String,dynamic>> post(String path, Map<String,dynamic> data, {String? token}) async {
    final r = await http.post(url(path), headers: {'Content-Type':'application/json', if(token!=null) 'Authorization':'Bearer $token'}, body: jsonEncode(data));
    final body = jsonDecode(r.body) as Map<String,dynamic>;
    if (r.statusCode >= 400) throw Exception(body['error'] ?? 'حدث خطأ في الاتصال');
    return body;
  }
}

class Crown extends StatelessWidget {
  final double size;
  const Crown({super.key,this.size=54});
  @override Widget build(BuildContext context)=>Icon(Icons.workspace_premium_rounded,size:size,color:gold);
}

class GoldButton extends StatelessWidget {
  final String text; final VoidCallback? onTap; final IconData? icon;
  const GoldButton(this.text,{super.key,this.onTap,this.icon});
  @override Widget build(BuildContext context)=>SizedBox(width:double.infinity,height:54,child:ElevatedButton.icon(
    onPressed:onTap, icon:Icon(icon??Icons.arrow_forward_rounded,color:purple),
    label:Text(text,style:const TextStyle(color:purple,fontWeight:FontWeight.w900,fontSize:17)),
    style:ElevatedButton.styleFrom(backgroundColor:gold,foregroundColor:purple,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(17)),elevation:5),
  ));
}

class PurpleButton extends StatelessWidget {
  final String text; final VoidCallback? onTap; final IconData? icon;
  const PurpleButton(this.text,{super.key,this.onTap,this.icon});
  @override Widget build(BuildContext context)=>SizedBox(width:double.infinity,height:52,child:OutlinedButton.icon(
    onPressed:onTap, icon:Icon(icon??Icons.arrow_forward,color:gold),
    label:Text(text,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),
    style:OutlinedButton.styleFrom(backgroundColor:purple2,side:const BorderSide(color:violet,width:1.4),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16))),
  ));
}

class Brand extends StatelessWidget {
  const Brand({super.key});
  @override Widget build(BuildContext context)=>Column(children:[
    const Crown(size:70),
    const SizedBox(height:4),
    const Text('صانع تطبيقات',style:TextStyle(color:gold,fontSize:25,fontWeight:FontWeight.w900)),
    const Text('『بابا لبش』',style:TextStyle(color:gold,fontSize:27,fontWeight:FontWeight.w900)),
    Container(width:150,height:2,margin:const EdgeInsets.only(top:12),decoration:const BoxDecoration(gradient:LinearGradient(colors:[Colors.transparent,gold,Colors.transparent]))),
  ]);
}

class LockScreen extends StatefulWidget { const LockScreen({super.key}); @override State<LockScreen> createState()=>_LockScreenState(); }
class _LockScreenState extends State<LockScreen> {
  final code=TextEditingController(); String error='';
  @override Widget build(BuildContext context)=>Scaffold(body:DecoratedBox(
    decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFF35105F),purple,Color(0xFF10031F)])),
    child:SafeArea(child:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(25),child:Column(mainAxisSize:MainAxisSize.min,children:[
      const Brand(), const SizedBox(height:28),
      const Icon(Icons.lock_rounded,color:gold,size:62),
      const SizedBox(height:12),
      const Text('أدخل كلمة المرور للدخول',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
      const SizedBox(height:18),
      TextField(controller:code,obscureText:true,keyboardType:TextInputType.number,textAlign:TextAlign.center,style:const TextStyle(color:purple,fontSize:22,letterSpacing:8),decoration:const InputDecoration(hintText:'••••',labelText:'كلمة المرور')),
      if(error.isNotEmpty) Padding(padding:const EdgeInsets.all(8),child:Text(error,style:const TextStyle(color:Colors.redAccent))),
      const SizedBox(height:16),
      GoldButton('دخول',icon:Icons.key,onTap:(){if(code.text==localLockCode){Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const AuthScreen()));}else{setState(()=>error='كلمة المرور غير صحيحة');}}),
      const SizedBox(height:12),
      TextButton.icon(onPressed:()=>openLink(whatsappRequestUrl),icon:const Icon(Icons.chat,color:green),label:const Text('طلب كلمة المرور',style:TextStyle(color:Colors.white))),
    ])))),
  ));
}

class AuthScreen extends StatefulWidget { const AuthScreen({super.key}); @override State<AuthScreen> createState()=>_AuthScreenState(); }
class _AuthScreenState extends State<AuthScreen> {
  final email=TextEditingController(),pass=TextEditingController();
  bool register=false,busy=false; String message='';
  Future<void> submit() async {
    setState(()=>busy=true); 
    try {
      final result=await Api.post(register?'/auth/register':'/auth/login',{'email':email.text.trim(),'password':pass.text});
      final prefs=await SharedPreferences.getInstance(); await prefs.setString('token',result['token']);
      if(!mounted)return; Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const SubscribeScreen()));
    } catch(e){setState(()=>message=e.toString());} finally{if(mounted)setState(()=>busy=false);}
  }
  Widget field(TextEditingController c,String label,IconData icon,{bool secret=false})=>Padding(padding:const EdgeInsets.only(bottom:12),child:TextField(controller:c,obscureText:secret,keyboardType:secret?TextInputType.visiblePassword:TextInputType.emailAddress,style:const TextStyle(color:purple),decoration:InputDecoration(prefixIcon:Icon(icon,color:purple2),labelText:label)));
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(backgroundColor:purple,title:Text(register?'إنشاء حساب جديد':'تسجيل الدخول')),body:SafeArea(child:SingleChildScrollView(padding:const EdgeInsets.all(22),child:Column(children:[
    const Brand(),const SizedBox(height:24),
    Text(register?'أنشئ حسابك وابدأ':'مرحباً بعودتك',style:const TextStyle(color:gold,fontSize:21,fontWeight:FontWeight.bold)),
    const SizedBox(height:20),field(email,'البريد الإلكتروني',Icons.person),field(pass,'كلمة المرور',Icons.lock,secret:true),
    if(message.isNotEmpty)Text(message,style:const TextStyle(color:Colors.redAccent)),
    const SizedBox(height:10),GoldButton(busy?'جارٍ التنفيذ...':register?'تسجيل حساب':'تسجيل الدخول',icon:register?Icons.person_add:Icons.login,onTap:busy?null:submit),
    TextButton(onPressed:()=>setState(()=>register=!register),child:Text(register?'لديك حساب بالفعل؟ تسجيل الدخول':'ليس لديك حساب؟ إنشاء حساب',style:const TextStyle(color:gold))),
  ]))));
}

class SubscribeScreen extends StatefulWidget { const SubscribeScreen({super.key}); @override State<SubscribeScreen> createState()=>_SubscribeScreenState(); }
class _SubscribeScreenState extends State<SubscribeScreen> {
  bool busy=false; String message='';
  Future<void> verify() async {
    setState(()=>busy=true);
    try {final p=await SharedPreferences.getInstance();await Api.post('/telegram/check',{},token:p.getString('token'));if(!mounted)return;Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const HomeScreen()));}
    catch(e){setState(()=>message=e.toString());}finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(body:SafeArea(child:Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
    const Brand(),const SizedBox(height:25),const Icon(Icons.campaign_rounded,color:gold,size:60),
    const Text('الاشتراك في قناتنا إلزامي',style:TextStyle(color:gold,fontSize:21,fontWeight:FontWeight.bold)),
    const SizedBox(height:10),const Text('اشترك في القناة ثم اضغط تحقق من الاشتراك',textAlign:TextAlign.center),
    const SizedBox(height:20),GoldButton('فتح قناة تيليجرام',icon:Icons.send,onTap:()=>openLink(telegramChannel)),
    const SizedBox(height:12),PurpleButton(busy?'جارٍ التحقق...':'تحقق من الاشتراك',icon:Icons.verified_user,onTap:busy?null:verify),
    if(message.isNotEmpty)Padding(padding:const EdgeInsets.only(top:12),child:Text(message,style:const TextStyle(color:Colors.orangeAccent),textAlign:TextAlign.center)),
  ])))));
}

class HomeScreen extends StatelessWidget { const HomeScreen({super.key});
  Widget tile(BuildContext context,String title,String subtitle,IconData icon,Color color,Widget page)=>InkWell(
    borderRadius:BorderRadius.circular(22),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>page)),
    child:Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:color,borderRadius:BorderRadius.circular(22),border:Border.all(color:gold,width:1.2),boxShadow:[BoxShadow(color:Colors.black.withOpacity(.22),blurRadius:9,offset:const Offset(0,4))]),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
      Icon(icon,size:42,color:Colors.white),const SizedBox(height:10),Text(title,textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.w900)),if(subtitle.isNotEmpty)Text(subtitle,textAlign:TextAlign.center,style:const TextStyle(color:Colors.white70,fontSize:12)),
    ])));
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('الرئيسية'),actions:[IconButton(onPressed:()=>openLink(telegramChannel),icon:const Icon(Icons.notifications_active))]),body:SafeArea(child:SingleChildScrollView(padding:const EdgeInsets.all(18),child:Column(children:[
    const Brand(),const SizedBox(height:18),
    Container(width:double.infinity,padding:const EdgeInsets.all(18),decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),gradient:const LinearGradient(colors:[Color(0xFF5B1BA1),Color(0xFF2C0B54)]),border:Border.all(color:gold)),child:const Row(children:[Icon(Icons.android,color:Colors.lightGreenAccent,size:54),SizedBox(width:14),Expanded(child:Text('اصنع تطبيقك بسهولة واحترافية',style:TextStyle(color:gold,fontSize:19,fontWeight:FontWeight.bold)))])),
    const SizedBox(height:18),
    GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,crossAxisSpacing:12,mainAxisSpacing:12,childAspectRatio:1.05,children:[
      tile(context,'رفع ملف ZIP','وبناء APK',Icons.layers,Colors.blue.shade700,const UploadScreen()),
      tile(context,'متابعة البناء','ومعرفة الحالة',Icons.rocket_launch,Colors.green.shade700,const ProgressScreen()),
      tile(context,'حساب المستخدم','',Icons.groups,Colors.deepOrange.shade700,const AuthScreen()),
      tile(context,'الاشتراك في قناتنا','',Icons.smart_display,Colors.pink.shade700,const SubscribeScreen()),
    ]),
    const SizedBox(height:14),const Text('أهلاً بك في صانع تطبيقات بابا لبش',style:TextStyle(color:gold,fontWeight:FontWeight.bold)),
  ]))));
}

class UploadScreen extends StatefulWidget { const UploadScreen({super.key}); @override State<UploadScreen> createState()=>_UploadScreenState(); }
class _UploadScreenState extends State<UploadScreen> {
  PlatformFile? selected; bool busy=false; String message='';
  Future<void> choose() async {final result=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['zip'],withData:true);if(result!=null)setState(()=>selected=result.files.single);}
  Future<void> startBuild() async {
    if(selected==null)return;setState(()=>busy=true);
    try {
      final prefs=await SharedPreferences.getInstance();final token=prefs.getString('token');
      final req=http.MultipartRequest('POST',Api.url('/builds'));req.headers['Authorization']='Bearer $token';
      final bytes=selected!.bytes??await File(selected!.path!).readAsBytes();
      req.files.add(http.MultipartFile.fromBytes('project',bytes,filename:selected!.name));
      final response=await req.send();final data=jsonDecode(await response.stream.bytesToString());
      if(response.statusCode>=400)throw Exception(data['error']??'فشل رفع الملف');
      if(!mounted)return;Navigator.push(context,MaterialPageRoute(builder:(_)=>ProgressScreen(jobId:data['id'])));
    }catch(e){setState(()=>message=e.toString());}finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('رفع ملف ZIP')),body:Padding(padding:const EdgeInsets.all(20),child:Column(children:[
    const SizedBox(height:18),Container(width:double.infinity,padding:const EdgeInsets.all(26),decoration:BoxDecoration(color:pale,borderRadius:BorderRadius.circular(22),border:Border.all(color:violet,width:2)),child:const Column(children:[
      Icon(Icons.cloud_upload_rounded,color:violet,size:68),SizedBox(height:12),
      Text('اختر ملف ZIP من جهازك',style:TextStyle(color:purple,fontSize:19,fontWeight:FontWeight.bold)),
      Text('يجب أن يحتوي الملف على مشروع Flutter',style:TextStyle(color:purple2)),
    ])),
    const SizedBox(height:16),PurpleButton('اختيار الملف',icon:Icons.folder_open,onTap:choose),
    if(selected!=null)Padding(padding:const EdgeInsets.all(12),child:Text('الملف: ${selected!.name}',style:const TextStyle(color:gold))),
    if(message.isNotEmpty)Text(message,style:const TextStyle(color:Colors.redAccent)),
    const Spacer(),GoldButton(busy?'جارٍ الرفع...':'بدء البناء',icon:Icons.settings,onTap:busy||selected==null?null:startBuild),
  ])));
}

class ProgressScreen extends StatefulWidget {
  final String? jobId; const ProgressScreen({super.key,this.jobId});
  @override State<ProgressScreen> createState()=>_ProgressScreenState();
}
class _ProgressScreenState extends State<ProgressScreen> {
  String status='في انتظار بدء البناء';String? apkUrl;bool busy=false;
  Future<void> refresh() async {
    if(widget.jobId==null){setState(()=>status='لا توجد مهمة بناء محددة بعد');return;}
    setState(()=>busy=true);
    try{final p=await SharedPreferences.getInstance();final r=await http.get(Api.url('/builds/${widget.jobId}'),headers:{'Authorization':'Bearer ${p.getString('token')}'});final d=jsonDecode(r.body);if(r.statusCode>=400)throw Exception(d['error']??'تعذر جلب الحالة');setState(() { status=d['status']??'غير معروف'; apkUrl=d['apkUrl']; });}
    catch(e){setState(()=>status=e.toString());}finally{if(mounted)setState(()=>busy=false);}
  }
  @override void initState(){super.initState();if(widget.jobId!=null)refresh();}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('متابعة البناء')),body:Padding(padding:const EdgeInsets.all(22),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
    const Icon(Icons.settings_suggest_rounded,color:Color(0xFF53C7FF),size:105),
    const SizedBox(height:16),const Text('جاري متابعة بناء التطبيق',style:TextStyle(color:gold,fontSize:21,fontWeight:FontWeight.bold)),
    const SizedBox(height:12),Text(status,textAlign:TextAlign.center,style:const TextStyle(fontSize:17)),
    const SizedBox(height:24),LinearProgressIndicator(value:status=='completed'?1:null,color:gold,backgroundColor:purple2,minHeight:9,borderRadius:BorderRadius.circular(10)),
    const SizedBox(height:22),PurpleButton(busy?'جارٍ التحديث...':'تحديث حالة البناء',icon:Icons.refresh,onTap:busy?null:refresh),
    if(apkUrl!=null)Padding(padding:const EdgeInsets.only(top:14),child:GoldButton('عرض صفحة تنزيل APK',icon:Icons.download,onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>SuccessScreen(url:apkUrl!))))),
  ])));
}

class SuccessScreen extends StatelessWidget {
  final String url;const SuccessScreen({super.key,required this.url});
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('تم البناء بنجاح')),body:Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
    const Icon(Icons.check_circle_rounded,color:green,size:110),
    const SizedBox(height:18),const Text('اكتمل بناء التطبيق',style:TextStyle(color:green,fontSize:24,fontWeight:FontWeight.w900)),
    const SizedBox(height:10),const Text('رابط ملف APK جاهز للفتح',textAlign:TextAlign.center),
    const SizedBox(height:22),GoldButton('تنزيل ملف APK',icon:Icons.download,onTap:()=>openLink(url)),
    const SizedBox(height:12),PurpleButton('العودة للرئيسية',icon:Icons.home,onTap:()=>Navigator.popUntil(context,(r)=>r.isFirst)),
  ]))));
}
