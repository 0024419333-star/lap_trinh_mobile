import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lab 2 - Form người dùng',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    HomePage(),
    SearchPage(),
    CameraPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Lập trình ứng dụng Mobile',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(icon: Icon(Icons.directions_car), text: 'Xe hơi'),
              Tab(icon: Icon(Icons.train), text: 'Tàu hỏa'),
              Tab(icon: Icon(Icons.directions_bike), text: 'Xe đạp'),
            ],
          ),
        ),
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              const UserAccountsDrawerHeader(
                decoration: BoxDecoration(color: Colors.teal),
                accountName: Text('Sinh viên CNTT'),
                accountEmail: Text('Trường Đại học Đồng Tháp'),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 42, color: Colors.teal),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.inbox),
                title: const Text('Hộp thư'),
                onTap: () => _openDrawerItem('Hộp thư'),
              ),
              ListTile(
                leading: const Icon(Icons.home),
                title: const Text('Chính'),
                onTap: () => _openDrawerItem('Chính'),
              ),
              ListTile(
                leading: const Icon(Icons.people),
                title: const Text('Mạng xã hội'),
                onTap: () => _openDrawerItem('Mạng xã hội'),
              ),
              ListTile(
                leading: const Icon(Icons.local_offer),
                title: const Text('Khuyến mãi'),
                onTap: () => _openDrawerItem('Khuyến mãi'),
              ),
            ],
          ),
        ),
        body: _pages[_selectedIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          selectedItemColor: Colors.teal,
          onTap: (index) => setState(() => _selectedIndex = index),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Trang chủ',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search),
              label: 'Tìm kiếm',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.camera_alt),
              label: 'Chụp ảnh',
            ),
          ],
        ),
      ),
    );
  }

  void _openDrawerItem(String title) {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Bạn đã chọn: $title')),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _dateController = TextEditingController();

  String _gender = 'Nam';
  double _age = 18;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 112,
          child: TabBarView(
            children: [
              _transportCard(Icons.directions_car, 'Bạn đã chọn xe hơi'),
              _transportCard(Icons.train, 'Bạn đã chọn tàu hỏa'),
              _transportCard(Icons.directions_bike, 'Bạn đã chọn xe đạp'),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Form thông tin người dùng',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Vui lòng nhập thông tin cá nhân bên dưới.',
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _firstNameController,
                          decoration: const InputDecoration(
                            labelText: 'Họ',
                            prefixIcon: Icon(Icons.person_outline),
                            border: OutlineInputBorder(),
                          ),
                          validator: _validateName,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _lastNameController,
                          decoration: const InputDecoration(
                            labelText: 'Tên',
                            prefixIcon: Icon(Icons.person),
                            border: OutlineInputBorder(),
                          ),
                          validator: _validateName,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Giới tính',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<String>(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Nam'),
                          value: 'Nam',
                          groupValue: _gender,
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _gender = value);
                            }
                          },
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<String>(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Nữ'),
                          value: 'Nữ',
                          groupValue: _gender,
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _gender = value);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Độ tuổi',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${_age.round()} tuổi',
                        style: const TextStyle(
                          color: Colors.teal,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _age,
                    min: 0,
                    max: 100,
                    divisions: 100,
                    label: '${_age.round()}',
                    onChanged: (value) => setState(() => _age = value),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _dateController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Ngày sinh',
                      hintText: 'Chọn ngày sinh',
                      prefixIcon: Icon(Icons.calendar_month),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng chọn ngày sinh';
                      }
                      return null;
                    },
                    onTap: _selectDate,
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _submitForm,
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text(
                        'Gửi thông tin',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _transportCard(IconData icon, String message) {
    return Center(
      child: Card(
        elevation: 0,
        color: Colors.teal.withValues(alpha: 0.08),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 36, color: Colors.teal),
              const SizedBox(width: 12),
              Text(message, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().length <= 3) {
      return 'Phải nhập nhiều hơn 3 ký tự';
    }
    return null;
  }

  Future<void> _selectDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime(2005, 1, 1),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      helpText: 'Chọn ngày sinh',
      cancelText: 'Hủy',
      confirmText: 'Chọn',
    );

    if (selectedDate != null) {
      setState(() {
        _dateController.text =
            '${selectedDate.day.toString().padLeft(2, '0')}/'
            '${selectedDate.month.toString().padLeft(2, '0')}/'
            '${selectedDate.year}';
      });
    }
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;

    final fullName =
        '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}';

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Gửi thông tin thành công'),
        content: Text(
          'Họ tên: $fullName\\n'
          'Giới tính: $_gender\\n'
          'Độ tuổi: ${_age.round()}\\n'
          'Ngày sinh: ${_dateController.text}',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _formKey.currentState!.reset();
              _firstNameController.clear();
              _lastNameController.clear();
              _dateController.clear();
              setState(() {
                _gender = 'Nam';
                _age = 18;
              });
            },
            child: const Text('Đóng và xóa form'),
          ),
        ],
      ),
    );
  }
}

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search, size: 72, color: Colors.teal),
            SizedBox(height: 12),
            Text(
              'Trang tìm kiếm',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text('Khu vực minh họa chức năng tìm kiếm.'),
          ],
        ),
      ),
    );
  }
}

class CameraPage extends StatelessWidget {
  const CameraPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.camera_alt, size: 72, color: Colors.teal),
            SizedBox(height: 12),
            Text(
              'Trang chụp ảnh',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text('Giao diện minh họa mục Chụp ảnh theo đề bài.'),
          ],
        ),
      ),
    );
  }
}
