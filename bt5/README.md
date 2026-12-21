# Bài thực hành 5 - SQLite và GitHub

Ứng dụng Flutter quản lý người dùng bằng SQLite cục bộ.

## Chức năng
- Tạo `users.db`, bảng `Users(id, name, email, age)`.
- CRUD: thêm, xem danh sách, sửa, xóa người dùng.
- Singleton `DatabaseService`, `UserModel`, `ListView.builder`, `FutureBuilder`.
- Form thêm/sửa dùng `showModalBottomSheet`.

## Chạy
```bash
flutter pub get
flutter run
```

## Đưa lên GitHub
Tạo repository trên GitHub rồi chạy:
```bash
git init
git add .
git commit -m "Hoan thanh bai thuc hanh 5 SQLite CRUD"
git branch -M main
git remote add origin LINK_REPOSITORY_CUA_BAN
git push -u origin main
```
Thay LINK_REPOSITORY_CUA_BAN bằng URL repository thật.
