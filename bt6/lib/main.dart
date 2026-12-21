import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    // Bỏ qua nếu Firebase đã được khởi tạo sẵn trên Android
  }
  runApp(const App());
}

final auth = FirebaseAuth.instance;
final db = FirebaseDatabase.instance.ref();

class UserModel {
  final String id, fullName, email, phone, role, status, createdAt;
  const UserModel(this.id, this.fullName, this.email, this.phone, this.role, this.status, this.createdAt);
  factory UserModel.fromSnapshot(DataSnapshot s) {
    final m = Map<String, dynamic>.from(s.value as Map);
    return UserModel(s.key ?? '', '${m['fullName'] ?? ''}', '${m['email'] ?? ''}',
      '${m['phone'] ?? ''}', '${m['role'] ?? 'User'}', '${m['status'] ?? 'Active'}', '${m['createdAt'] ?? ''}');
  }
  Map<String, dynamic> toMap() => {'fullName':fullName,'email':email,'phone':phone,
    'role':role,'status':status,'createdAt':createdAt};
}

class UserService {
  Future<void> register(String name, String email, String password, String phone) async {
    final c = await auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
    final u = c.user!;
    await u.updateDisplayName(name.trim());
    final model = UserModel(u.uid, name.trim(), email.trim(), phone.trim(), 'User', 'Active', DateTime.now().toIso8601String());
    await db.child('users/${u.uid}').set(model.toMap());
  }
  Future<void> login(String email, String password) => auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  Future<void> logout() => auth.signOut();
  Future<void> reset(String email) => auth.sendPasswordResetEmail(email: email.trim());
  Future<void> editProfile(String uid, String name, String phone) async {
    await db.child('users/$uid').update({'fullName':name.trim(),'phone':phone.trim()});
    await auth.currentUser?.updateDisplayName(name.trim());
  }
  Future<void> changePassword(String p) => auth.currentUser!.updatePassword(p);
  Stream<UserModel?> profile(String uid) => db.child('users/$uid').onValue.map((e) =>
    e.snapshot.value == null ? null : UserModel.fromSnapshot(e.snapshot));
  Stream<List<UserModel>> users() => db.child('users').onValue.map((e) {
    if (e.snapshot.value == null) return <UserModel>[];
    final map = Map<dynamic,dynamic>.from(e.snapshot.value as Map);
    return map.keys.map((k) => UserModel.fromSnapshot(e.snapshot.child('$k'))).toList();
  });
  Future<void> role(String uid, String v) => db.child('users/$uid').update({'role':v});
  Future<void> status(String uid, String v) => db.child('users/$uid').update({'status':v});
  Future<void> delete(String uid) => db.child('users/$uid').remove();
}
final service = UserService();

void snack(BuildContext c, String s) => ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(s)));
String err(Object e) {
  final s=e.toString();
  if(s.contains('email-already-in-use')) return 'Email đã được đăng ký.';
  if(s.contains('weak-password')) return 'Mật khẩu tối thiểu 6 ký tự.';
  if(s.contains('user-not-found') || s.contains('invalid-credential') || s.contains('wrong-password')) return 'Email hoặc mật khẩu không đúng.';
  return 'Có lỗi: $s';
}

class App extends StatelessWidget {
  const App({super.key});
  @override Widget build(BuildContext c) => MaterialApp(debugShowCheckedModeBanner:false,
    title:'Quản lý người dùng', theme:ThemeData(colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xff087e8b)),useMaterial3:true),
    home:StreamBuilder<User?>(stream:auth.authStateChanges(),builder:(c,s){
      if(s.connectionState==ConnectionState.waiting) return const Scaffold(body:Center(child:CircularProgressIndicator()));
      return s.data==null ? const LoginPage() : const HomePage();
    }));
}

class LoginPage extends StatefulWidget { const LoginPage({super.key}); @override State<LoginPage> createState()=>_LoginPageState(); }
class _LoginPageState extends State<LoginPage>{
 final email=TextEditingController(), pass=TextEditingController(); bool busy=false, hide=true;
 @override void dispose(){email.dispose();pass.dispose();super.dispose();}
 Future<void> login() async {setState(()=>busy=true);try{await service.login(email.text,pass.text);}catch(e){if(mounted)snack(context,err(e));}finally{if(mounted)setState(()=>busy=false);}}
 @override Widget build(BuildContext c)=>Scaffold(body:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:440),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
 const Icon(Icons.manage_accounts,size:76,color:Color(0xff087e8b)),const SizedBox(height:12),Text('ĐĂNG NHẬP',style:Theme.of(c).textTheme.headlineMedium),
 const SizedBox(height:24),TextField(controller:email,decoration:const InputDecoration(labelText:'Email',prefixIcon:Icon(Icons.email))),
 const SizedBox(height:12),TextField(controller:pass,obscureText:hide,decoration:InputDecoration(labelText:'Mật khẩu',prefixIcon:const Icon(Icons.lock),suffixIcon:IconButton(icon:Icon(hide?Icons.visibility:Icons.visibility_off),onPressed:()=>setState(()=>hide=!hide)))),
 Align(alignment:Alignment.centerRight,child:TextButton(onPressed:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const ForgotPage())),child:const Text('Quên mật khẩu?'))),
 SizedBox(width:double.infinity,child:FilledButton(onPressed:busy?null:login,child:busy?const CircularProgressIndicator():const Text('Đăng nhập'))),
 TextButton(onPressed:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const RegisterPage())),child:const Text('Chưa có tài khoản? Đăng ký'))
 ])))));
}

class RegisterPage extends StatefulWidget{const RegisterPage({super.key});@override State<RegisterPage> createState()=>_RegisterPageState();}
class _RegisterPageState extends State<RegisterPage>{
 final form=GlobalKey<FormState>();final name=TextEditingController(),email=TextEditingController(),phone=TextEditingController(),pass=TextEditingController();bool busy=false;
 @override void dispose(){name.dispose();email.dispose();phone.dispose();pass.dispose();super.dispose();}
 Widget input(TextEditingController x,String label,{bool secret=false,String? Function(String?)? check})=>TextFormField(controller:x,obscureText:secret,validator:check??(v)=>v==null||v.trim().isEmpty?'Không được để trống':null,decoration:InputDecoration(labelText:label));
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('Đăng ký')),body:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(22),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:460),child:Form(key:form,child:Column(children:[
 input(name,'Họ và tên'),const SizedBox(height:12),input(email,'Email',check:(v)=>v==null||!v.contains('@')?'Email không hợp lệ':null),const SizedBox(height:12),
 input(phone,'Số điện thoại'),const SizedBox(height:12),input(pass,'Mật khẩu',secret:true,check:(v)=>v==null||v.length<6?'Mật khẩu tối thiểu 6 ký tự':null),const SizedBox(height:20),
 SizedBox(width:double.infinity,child:FilledButton(onPressed:busy?null:()async{if(!form.currentState!.validate())return;setState(()=>busy=true);try{await service.register(name.text,email.text,pass.text,phone.text);}catch(e){if(mounted)snack(c,err(e));}finally{if(mounted)setState(()=>busy=false);}},child:busy?const CircularProgressIndicator():const Text('Tạo tài khoản')))
 ]))))));
}

class ForgotPage extends StatefulWidget{const ForgotPage({super.key});@override State<ForgotPage> createState()=>_ForgotPageState();}
class _ForgotPageState extends State<ForgotPage>{final email=TextEditingController();@override void dispose(){email.dispose();super.dispose();}
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('Quên mật khẩu')),body:Padding(padding:const EdgeInsets.all(22),child:Column(children:[
 TextField(controller:email,decoration:const InputDecoration(labelText:'Email')),const SizedBox(height:16),
 FilledButton(onPressed:()async{try{await service.reset(email.text);if(c.mounted)snack(c,'Đã gửi email đặt lại mật khẩu.');}catch(e){if(c.mounted)snack(c,err(e));}},child:const Text('Gửi liên kết'))
 ])));
}

class HomePage extends StatelessWidget{const HomePage({super.key});
 @override Widget build(BuildContext c){final uid=auth.currentUser!.uid;return StreamBuilder<UserModel?>(stream:service.profile(uid),builder:(c,s){
 if(!s.hasData)return const Scaffold(body:Center(child:CircularProgressIndicator()));final u=s.data!;
 if(u.status=='Blocked')return Scaffold(body:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[const Text('Tài khoản đã bị khóa'),FilledButton(onPressed:service.logout,child:const Text('Đăng xuất'))])));
 return Scaffold(appBar:AppBar(title:const Text('Quản lý người dùng'),actions:[IconButton(onPressed:service.logout,icon:const Icon(Icons.logout))]),
 body:ListView(padding:const EdgeInsets.all(16),children:[
 Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(children:[
 const CircleAvatar(radius:30,child:Icon(Icons.person,size:34)),const SizedBox(height:8),Text(u.fullName,style:Theme.of(c).textTheme.titleLarge),Text(u.email),Text('Vai trò: ${u.role} | ${u.status}'),
 FilledButton.tonal(onPressed:()=>showDialog(context:c,builder:(_)=>ProfileDialog(user:u)),child:const Text('Sửa hồ sơ')),
 OutlinedButton(onPressed:()=>showDialog(context:c,builder:(_)=>const PasswordDialog()),child:const Text('Đổi mật khẩu'))
 ]))),
 if(u.role=='Admin') const AdminPanel()
 ]) );});}
}

class ProfileDialog extends StatefulWidget{final UserModel user;const ProfileDialog({super.key,required this.user});@override State<ProfileDialog> createState()=>_ProfileDialogState();}
class _ProfileDialogState extends State<ProfileDialog>{late final n=TextEditingController(text:widget.user.fullName);late final p=TextEditingController(text:widget.user.phone);
 @override void dispose(){n.dispose();p.dispose();super.dispose();}
 @override Widget build(BuildContext c)=>AlertDialog(title:const Text('Cập nhật hồ sơ'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:n,decoration:const InputDecoration(labelText:'Họ tên')),TextField(controller:p,decoration:const InputDecoration(labelText:'Điện thoại'))]),actions:[
 TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Hủy')),FilledButton(onPressed:()async{try{await service.editProfile(widget.user.id,n.text,p.text);if(c.mounted)Navigator.pop(c);}catch(e){if(c.mounted)snack(c,err(e));}},child:const Text('Lưu'))]);}
class PasswordDialog extends StatefulWidget{const PasswordDialog({super.key});@override State<PasswordDialog> createState()=>_PasswordDialogState();}
class _PasswordDialogState extends State<PasswordDialog>{final p=TextEditingController();@override void dispose(){p.dispose();super.dispose();}
 @override Widget build(BuildContext c)=>AlertDialog(title:const Text('Đổi mật khẩu'),content:TextField(controller:p,obscureText:true,decoration:const InputDecoration(labelText:'Mật khẩu mới')),actions:[
 TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Hủy')),FilledButton(onPressed:()async{if(p.text.length<6){snack(c,'Mật khẩu tối thiểu 6 ký tự');return;}try{await service.changePassword(p.text);if(c.mounted){Navigator.pop(c);snack(c,'Đổi mật khẩu thành công');}}catch(e){if(c.mounted)snack(c,'Vui lòng đăng nhập lại rồi thử đổi mật khẩu.');}},child:const Text('Lưu'))]);}

class AdminPanel extends StatelessWidget{const AdminPanel({super.key});
 @override Widget build(BuildContext c)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 const Padding(padding:EdgeInsets.all(8),child:Text('QUẢN LÝ TÀI KHOẢN',style:TextStyle(fontWeight:FontWeight.bold,fontSize:18))),
 StreamBuilder<List<UserModel>>(stream:service.users(),builder:(c,s){if(!s.hasData)return const Center(child:CircularProgressIndicator());if(s.data!.isEmpty)return const Text('Chưa có người dùng.');
 return Column(children:s.data!.map((u)=>Card(child:ListTile(leading:const CircleAvatar(child:Icon(Icons.person)),title:Text(u.fullName),subtitle:Text('${u.email}\\n${u.role} • ${u.status}'),isThreeLine:true,
 trailing:PopupMenuButton<String>(onSelected:(v)async{try{if(v=='admin'||v=='user')await service.role(u.id,v=='admin'?'Admin':'User');if(v=='block'||v=='active')await service.status(u.id,v=='block'?'Blocked':'Active');if(v=='delete')await service.delete(u.id);}catch(e){if(c.mounted)snack(c,err(e));}},itemBuilder:(_)=>[
 PopupMenuItem(value:u.role=='Admin'?'user':'admin',child:Text(u.role=='Admin'?'Đặt quyền User':'Đặt quyền Admin')),
 PopupMenuItem(value:u.status=='Blocked'?'active':'block',child:Text(u.status=='Blocked'?'Mở khóa':'Khóa tài khoản')),
 const PopupMenuItem(value:'delete',child:Text('Xóa hồ sơ'))
 ])))).toList());})
 ]);}
