# Tiệm bánh Ngọt – Website bánh kem thiết kế theo yêu cầu tại Cà Mau

Website giới thiệu thương hiệu **Tiệm bánh Ngọt** (Cà Mau, từ 2019), viết bằng **Flutter Web**.

🌐 Xem trực tiếp: **https://tiembanhngot.vn**

## Tính năng

- Trang chủ: câu chuyện thương hiệu, bộ sưu tập bánh, mâm cúng & teabreak, báo chí, thư khách hàng, liên hệ.
- Trang Về Ngọt, Bộ sưu tập, chi tiết từng mẫu bánh, Chính sách giao hàng.
- Giao diện đồng bộ máy tính và điện thoại; tông Burgundy, tiêu đề Playfair Display.
- Màn chờ chỉ hiện lần đầu, nút "Vào trang chủ".
- SEO: thẻ tiệm bánh (JSON-LD), sitemap, robots, ảnh chia sẻ mạng xã hội.
- Trang quản trị (`lib/admin_main.dart`) để sửa nội dung, ảnh, chính sách mà không cần sửa code.
- Backend nhỏ bằng Node.js + SQL Server (`backend/`).

## Chạy thử

```bash
flutter pub get
flutter run -d chrome
```

Bản tĩnh (không cần backend):

```bash
flutter build web --no-web-resources-cdn --dart-define=NGOT_SNAPSHOT=true
```

Backend: chép `backend/.env.example` thành `backend/.env`, điền thông tin, rồi `npm install && node server.js`.

## Cấu trúc

| Thư mục | Nội dung |
|---|---|
| `lib/` | Mã nguồn Flutter (trang, widget, dịch vụ CMS) |
| `lib/admin/` | Trang quản trị |
| `assets/` | Ảnh, video, logo |
| `web/` | index.html, màn chờ, SEO, favicon |
| `backend/` | API Node.js |

---
Ảnh và thương hiệu thuộc về Tiệm bánh Ngọt.
