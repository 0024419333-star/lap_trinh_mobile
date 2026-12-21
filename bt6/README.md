# Bài 6 - Firebase User Management

Project có đăng ký/đăng nhập/đăng xuất, quên mật khẩu, đổi mật khẩu, cập nhật hồ sơ, authStateChanges(), Realtime Database `/users/{uid}`, danh sách realtime StreamBuilder, quyền Admin/User và trạng thái Active/Blocked.

## Cấu hình bắt buộc
1. Tạo project tại https://console.firebase.google.com/
2. Authentication > Sign-in method > bật Email/Password.
3. Realtime Database > Create Database.
4. Mở terminal tại thư mục project và chạy:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Chọn Firebase project và Android app. Lệnh tạo `lib/firebase_options.dart` thật, thay tệp mẫu đang có.
5. Đăng ký Android app trong Firebase Console đúng package name của project; tải `google-services.json` đặt vào `android/app/` nếu CLI chưa tự cấu hình.
6. Chạy `flutter pub get` rồi `flutter run`.

Để thử nhanh trong lớp, có thể dùng rules yêu cầu đăng nhập:
```json
{
  "rules": {
    ".read": "auth != null",
    ".write": "auth != null"
  }
}
```
Chỉ dùng tạm cho bài thực hành; ứng dụng thật phải có rules kiểm tra quyền Admin và quyền sở hữu dữ liệu.

## Cấp Admin lần đầu
Tài khoản mới mặc định là User. Đăng ký một tài khoản, vào Firebase Console > Realtime Database > users > UID tài khoản đó, sửa trường `role` thành `Admin`, sau đó đăng xuất/đăng nhập lại.

## Lưu ý
Nút xóa trong bản thực hành xóa hồ sơ Realtime Database, không xóa tài khoản Firebase Authentication. Trạng thái Blocked chặn giao diện demo sau khi hồ sơ được cập nhật; khóa xác thực thực sự cần backend có quyền quản trị Firebase Auth (Admin SDK/Cloud Functions).
