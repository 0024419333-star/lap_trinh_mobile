import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class UserModel {
  final String id, name, email;
  final int age;
  const UserModel({required this.id, required this.name, required this.email, required this.age});
  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'email': email, 'age': age};
  factory UserModel.fromJson(Map<String, dynamic> m) => UserModel(
    id: m['id'] as String, name: m['name'] as String,
    email: m['email'] as String, age: (m['age'] as num).toInt());
}

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();
  Database? _db;
  final _uuid = const Uuid();

  Future<Database> get database async {
    if (_db != null) return _db!;
    final path = p.join(await getDatabasesPath(), 'users.db');
    _db = await openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE Users(
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          email TEXT NOT NULL,
          age INTEGER NOT NULL
        )
      ''');
    });
    return _db!;
  }

  Future<List<UserModel>> getUsers() async {
    final db = await database;
    final rows = await db.query('Users', orderBy: 'name COLLATE NOCASE');
    return rows.map(UserModel.fromJson).toList();
  }

  Future<void> insertUser(String name, String email, int age) async {
    final db = await database;
    await db.insert('Users', UserModel(
      id: _uuid.v4(), name: name, email: email, age: age).toMap());
  }

  Future<void> editUser(UserModel user) async {
    final db = await database;
    await db.update('Users', user.toMap(), where: 'id = ?', whereArgs: [user.id]);
  }

  Future<void> deleteUser(String id) async {
    final db = await database;
    await db.delete('Users', where: 'id = ?', whereArgs: [id]);
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Bài 5 SQLite',
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal), useMaterial3: true),
    home: const UserListScreen(),
  );
}

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});
  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  late Future<List<UserModel>> _future;
  @override
  void initState() { super.initState(); _reload(); }
  void _reload() { _future = DatabaseService.instance.getUsers(); }

  Future<void> _form({UserModel? user}) async {
    final changed = await showModalBottomSheet<bool>(
      context: context, isScrollControlled: true, useSafeArea: true,
      builder: (_) => UserForm(user: user));
    if (changed == true && mounted) setState(_reload);
  }

  Future<void> _delete(UserModel user) async {
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Xác nhận xóa'),
      content: Text('Bạn muốn xóa ${user.name}?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Xóa')),
      ],
    ));
    if (ok == true) {
      await DatabaseService.instance.deleteUser(user.id);
      if (mounted) setState(_reload);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('QUẢN LÝ NGƯỜI DÙNG'),
      backgroundColor: Colors.teal, foregroundColor: Colors.white,
      actions: [IconButton(onPressed: () => setState(_reload), icon: const Icon(Icons.refresh))],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _form(), icon: const Icon(Icons.person_add),
      label: const Text('Thêm người dùng'),
    ),
    body: FutureBuilder<List<UserModel>>(
      future: _future,
      builder: (context, s) {
        if (s.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (s.hasError) return Center(child: Text('Lỗi: ${s.error}'));
        final users = s.data ?? [];
        if (users.isEmpty) return const Center(child: Text('Chưa có dữ liệu. Nhấn Thêm người dùng.'));
        return ListView.builder(
          padding: const EdgeInsets.all(12), itemCount: users.length,
          itemBuilder: (context, i) {
            final u = users[i];
            return Card(child: ListTile(
              leading: CircleAvatar(child: Text(u.name.isEmpty ? '?' : u.name[0].toUpperCase())),
              title: Text(u.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${u.email}\nTuổi: ${u.age}'), isThreeLine: true,
              trailing: PopupMenuButton<String>(
                onSelected: (v) => v == 'edit' ? _form(user: u) : _delete(u),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Chỉnh sửa')),
                  PopupMenuItem(value: 'delete', child: Text('Xóa')),
                ],
              ),
            ));
          },
        );
      },
    ),
  );
}

class UserForm extends StatefulWidget {
  final UserModel? user;
  const UserForm({super.key, this.user});
  @override
  State<UserForm> createState() => _UserFormState();
}

class _UserFormState extends State<UserForm> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController name, email, age;
  bool saving = false;
  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: widget.user?.name ?? '');
    email = TextEditingController(text: widget.user?.email ?? '');
    age = TextEditingController(text: widget.user?.age.toString() ?? '');
  }
  @override
  void dispose() { name.dispose(); email.dispose(); age.dispose(); super.dispose(); }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    setState(() => saving = true);
    try {
      final n = name.text.trim(), e = email.text.trim(), a = int.parse(age.text.trim());
      if (widget.user == null) {
        await DatabaseService.instance.insertUser(n, e, a);
      } else {
        await DatabaseService.instance.editUser(UserModel(
          id: widget.user!.id, name: n, email: e, age: a));
      }
      if (mounted) Navigator.pop(context, true);
    } catch (err) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi lưu dữ liệu: $err')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
    child: Form(
      key: _key,
      child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(widget.user == null ? 'THÊM NGƯỜI DÙNG' : 'SỬA NGƯỜI DÙNG',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal)),
        const SizedBox(height: 20),
        TextFormField(controller: name, decoration: const InputDecoration(labelText: 'Họ và tên', border: OutlineInputBorder()),
          validator: (v) => v == null || v.trim().isEmpty ? 'Nhập họ tên' : null),
        const SizedBox(height: 12),
        TextFormField(controller: email, keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
          validator: (v) {
            final value = v?.trim() ?? '';
            if (value.isEmpty) return 'Nhập email';
            if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value)) return 'Email chưa đúng';
            return null;
          }),
        const SizedBox(height: 12),
        TextFormField(controller: age, keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Tuổi', border: OutlineInputBorder()),
          validator: (v) {
            final n = int.tryParse(v ?? '');
            return n == null || n < 0 || n > 120 ? 'Tuổi từ 0 đến 120' : null;
          }),
        const SizedBox(height: 18),
        SizedBox(width: double.infinity, child: FilledButton.icon(
          onPressed: saving ? null : _save,
          icon: const Icon(Icons.save), label: Text(saving ? 'Đang lưu...' : 'Lưu thông tin'))),
      ])),
    ),
  );
}
