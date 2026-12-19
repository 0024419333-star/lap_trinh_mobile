# Lab 2 - Form nhập liệu và điều hướng Flutter

## Nội dung theo đề cương
- `Scaffold`, `AppBar`, `Drawer`, `UserAccountsDrawerHeader`, `ListTile`.
- `BottomNavigationBar` gồm Trang chủ, Tìm kiếm, Chụp ảnh.
- `DefaultTabController`, `TabBar`, `TabBarView` gồm Xe hơi, Tàu hỏa, Xe đạp.
- `Form` và `GlobalKey<FormState>`.
- Hai ô nhập Họ và Tên đặt trong `Row` và `Expanded`.
- Chọn giới tính bằng Radio, chọn tuổi bằng Slider từ 0 đến 100.
- Chọn ngày sinh bằng `showDatePicker()`.
- Kiểm tra Họ và Tên phải có nhiều hơn 3 ký tự.
- Khi hợp lệ, hiển thị `AlertDialog`; đóng hộp thoại sẽ xóa dữ liệu form và đặt lại lựa chọn.

## Chạy ứng dụng
Yêu cầu đã cài Flutter SDK và Android Studio/thiết bị Android.

```bash
flutter pub get
flutter run
```

## Cấu trúc
```text
lab2_flutter/
├── lib/
│   └── main.dart
├── pubspec.yaml
├── README.md
└── .gitignore
```

## Đưa lên GitHub
Tạo repository tên `lab2_flutter`, sau đó mở terminal tại thư mục dự án:

```bash
git init
git add .
git commit -m "Hoan thanh Lab 2 Flutter"
git branch -M main
git remote add origin LINK_REPOSITORY_CUA_BAN
git push -u origin main
```
