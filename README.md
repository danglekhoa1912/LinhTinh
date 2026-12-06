# Hành Trình Thử Việc tại Phúc Sinh

Web một trang để trình bày hành trình thử việc với Ban lãnh đạo, phong cách **Bento Pop** (Option B).

- Bản đang chạy: https://claude.ai/artifact/J3EGTzpqBjzMUQrUty7N7B
- Trang chọn mẫu UI (4 option + 6 trang B/D): https://claude.ai/artifact/9Pn4ZWsA9X5eWmyQ7iLyQD — bản local: `ui-options.html`

## Mở xem

Mở `index.html` bằng trình duyệt, hoặc deploy cả thư mục gốc repo lên hosting tĩnh (Vercel, Netlify, GitHub Pages). Ảnh dùng đường dẫn tương đối nên phải giữ nguyên cấu trúc thư mục.

**Trình chiếu:** `←` `→` (hoặc Space / PageUp / PageDown) chuyển phần, `F` toàn màn hình. Mở trang trước vài phút và cuộn qua một lượt để ảnh tải sẵn.

## Cấu trúc

```
index.html        trang chính (HTML + CSS + JS trong một file)
ui-options.html   trang brainstorm 4 hướng UI
food/st-0X.webp   9 sticker món ăn (đã tách nền, viền trắng + đen)
drink/st-0X.webp  9 sticker đồ uống
team/it-0X-s.webp ảnh phòng IT, bản nhỏ cho polaroid
team/it-0X.webp   ảnh phòng IT, bản lớn cho lightbox
book/b-0X-s.webp  ảnh lễ ra mắt sách, bản nhỏ cho dải phim
book/b-0X.webp    ảnh lễ ra mắt sách, bản lớn cho lightbox
book/cover.webp   bìa sách cho cuốn sách 3D
tools/sticker.swift  công cụ tách nền + viền sticker (macOS Vision)
```

## 13 phần của trang

| # | Phần | Trạng thái nội dung |
|---|------|---------------------|
| 01 | Mở đầu (bento, 60 ô ngày, sticker kéo thả) | **Mẫu**: tên, chức danh, ngày, số liệu |
| 02 | Về tôi | **Mẫu** |
| 03 | Phúc Sinh Group (sứ mệnh, số liệu, tầm nhìn, 10 giá trị cốt lõi) | Thật, có nguồn |
| 04 | Hệ sinh thái (công ty mẹ + 8 thành viên, cột mốc, sản phẩm, chứng nhận) | Thật, có nguồn |
| 05–09 | 4 dự án (thẻ lật + 4 trang chi tiết) | **Mẫu** |
| 10 | Con số tổng kết + 3 bài học | **Mẫu** |
| 11 | Kế hoạch 3 tháng tới | **Mẫu** |
| 12 | Trải nghiệm: ảnh phòng IT, biểu đồ cảm xúc, 3 điều thích, điều khó nhất, ăn gì uống gì, bán sách | Thật (trừ biểu đồ cảm xúc: mẫu) |
| 13 | Cảm ơn (confetti) | Thật |

Đầu trang có dải **BẢN NHÁP**: xoá khi đã thay hết dữ liệu mẫu.

## Chỗ sửa nội dung nhanh

Trong `index.html`:

- **4 dự án**: mảng `PROJECTS` ở đầu thẻ `<script>` (tên, thời gian, vai trò, số liệu, vấn đề, giải pháp, công nghệ). Thẻ lật và 4 trang chi tiết tự sinh từ mảng này.
- **Món ăn / đồ uống**: object `SETS` (mục `// Food & drink picker`), mỗi món là `['st-0X.webp', 'Tên món']`.
- **Ảnh phòng IT**: các thẻ `<figure class="polaroid">`, sửa `<figcaption>` để đổi chú thích.
- **Ảnh bán sách**: dải `.film-track`. Có 2 bản sao giống nhau để chạy vòng lặp, sửa cả hai.
- **Tên "Đăng Khoa" / "ĐK"**: đang là tên mẫu, tìm và thay toàn bộ.

## Thêm ảnh sticker mới

```bash
cd tools
swiftc -O sticker.swift -o sticker
# ảnh thường
./sticker anh.jpg ra.png 0.04
# ảnh chụp từ Locket (bỏ caption dưới + icon tim góc phải)
./sticker anh.jpg ra.png 0.04 locket
```

Tham số thứ 3 là ngưỡng diện tích (bỏ vật thể nhỏ hơn X% khung hình). Tăng lên (vd. `0.15`) nếu bị dính đồ vật phụ như bàn phím. Sau đó chuyển sang WebP 440px:

```bash
python3 -c "from PIL import Image; im=Image.open('ra.png'); im.thumbnail((440,440)); im.save('st-10.webp','WEBP',quality=80,method=6)"
```

## Nguồn thông tin Phúc Sinh

- https://phucsinh.com/about-us/ và https://phucsinh.com/overview
- Tầm nhìn, sứ mệnh, giá trị cốt lõi: https://esg.phucsinh.com/vi/tam-nhin/
- Nhà máy, công ty con: https://esg.phucsinh.com/project/facilities/
- The Investor (04/2023): https://theinvestor.vn/pepper-king-phuc-sinh-holds-8-of-world-market-share-d4614.html
- Diễn đàn Doanh nghiệp (02/2021): https://diendandoanhnghiep.vn/phuc-sinh-group-tren-hanh-trinh-mo-loi-tuong-lai-10019719.html
- Cà phê Tinh chất Phúc Sinh (MST 0319435301, thành lập 10/03/2026): https://thuvienphapluat.vn/ma-so-thue/cong-ty-co-phan-ca-phe-tinh-chat-phuc-sinh-mst-0319435301.html
- Sai Gon Love Co., Ltd (Công ty TNHH Tình Yêu Sài Gòn, thành lập 2005): thông tin do người dùng cung cấp

**Lưu ý số liệu:** "150 quốc gia" và "Top 5 cà phê" lấy từ phỏng vấn năm 2021. Năm thành lập Phúc Sinh Consumer (2015/2016/2017) và Phúc Sinh Coffee (2009/2010) khác nhau giữa các nguồn, trang đang dùng 2017 và 2009. Doanh thu không đưa vào vì các nguồn lệch nhau.
