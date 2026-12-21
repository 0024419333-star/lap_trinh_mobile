# Bài thực hành 4 - REST API

## Chạy dự án
1. Giải nén thư mục.
2. Mở thư mục `bai4_rest_api` bằng VS Code hoặc Android Studio.
3. Chạy:
   ```bash
   flutter pub get
   flutter run
   ```

## Nội dung
- GET `https://catfact.ninja/fact`
- FutureBuilder: loading, error, data và refresh
- POST đăng ký/đăng nhập theo đề cương

## Lưu ý
- Android cần quyền INTERNET (đã khai báo trong AndroidManifest.xml).
- API đăng ký/đăng nhập là dịch vụ bên ngoài; khả năng hoạt động phụ thuộc máy chủ và định dạng phản hồi hiện tại.
- Nếu tạo project Flutter mới từ IDE, có thể chép `lib/main.dart` và phần dependencies trong `pubspec.yaml` sang project mới.
