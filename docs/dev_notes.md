# Ghi chú làm việc (cho người / agent mới)

Bổ sung cho [`roadmap.md`](roadmap.md) (nguồn sự thật) và
[`../CLAUDE.md`](../CLAUDE.md): các mẹo thực hành để bắt tay vào làm ngay. Gặp
chỗ nào mâu thuẫn thì `roadmap.md` thắng.

## 1. Môi trường

- Flutter 3.41.9 (`.fvmrc`). Trong máy cloud: `export PATH=/opt/flutter/bin:$PATH`.
- Kiểm tra trước khi push (xem `CLAUDE.md`): format, `flutter analyze`
  (bật thêm `unawaited_futures`), `dart run tools/check_conventions.dart`,
  `flutter test`, kiểm tra ghi chú phát hành.
- `flutter test` cả repo mất khoảng 25 giây.

## 2. Nhánh, commit, PR

- Tên nhánh theo nội dung (`feat/...`, `fix/...`, `docs/...`), **không chứa
  tên AI**: workflow `Branch name` chặn PR. Nếu công cụ tự đặt nhánh có tên
  AI thì tự tạo nhánh mới đúng luật và push lên đó.
- Commit message theo Conventional Commits, tiếng Anh. Tác giả commit lấy
  theo commit gần nhất của repo (`git log -1 --format='%an <%ae>'`).
- Mỗi việc một PR nhỏ vào `main`. Chủ dự án duyệt rồi mới merge; nhánh tự
  xoá sau khi merge. Merge vào `main` thì CI chỉ chạy lại khi `main` khác bản PR đã kiểm; muốn gửi bản thử qua
  Firebase App Distribution thì chạy tay `Distribute` (tab Actions). Số build xem trong log
  (`build-number=`).
- PR có thay đổi người chơi thấy được: cập nhật **15 file**
  `release_notes/` (≤ 500 ký tự, mỗi ý một dòng `• `). Tag store mới
  nhất là `v0.3.0+6`; bản sửa lỗi nâng lên `0.3.1` (đã nâng thì PR sau
  không nâng nữa).
- Mỗi PR cập nhật Backlog (mục 11) và, nếu đổi quyết định, thêm một dòng
  "Nhật ký quyết định" (mục 12) trong `roadmap.md`.
- **Bảo mật**: không bao giờ dán `firebase-sa.json`, file `.jks`, mật khẩu
  keystore vào chat hay vào `--body`. Secret nhập ở prompt của `gh`.

## 3. Xem giao diện không cần điện thoại (bản web)

Repo không commit thư mục `web/`. Dựng một bản sao để chụp ảnh:

```bash
W=/tmp/busloop-web
rm -rf $W && mkdir -p $W && cp -r lib assets pubspec.yaml l10n.yaml analysis_options.yaml $W/
cd $W && flutter create --platforms=web --project-name busloop . >/dev/null
flutter pub get && flutter build web --release --no-web-resources-cdn
cd build/web && python3 -m http.server 8765
```

Để mở thẳng một màn hay một bảng, sửa `lib/main.dart` **trong bản sao**
(không commit): thay `HiveGameStore.open()` bằng `MemoryGameStore` đọc tham
số URL, ví dụ `?level=25&lang=vi`:

```dart
final q = Uri.base.queryParameters;
final store = MemoryGameStore(
  savedProgress: Progress(levelNumber: int.parse(q['level'] ?? '1')),
  savedSettings: Settings(language: q['lang']),
  savedInventory: Inventory(
    coins: 1000,
    boosters: {for (final k in BoosterKind.values) k: 3},
    gifted: BoosterKind.values.toSet(),
  ),
);
```

Muốn xem riêng một bảng (`?card=win`), gọi `runApp` với một `MaterialApp`
có `localizationsDelegates` của app và `home` là `WinWidget(...)` /
`JamWidget(...)` với callback rỗng, rồi `return` trước phần còn lại.

Chụp ảnh bằng Playwright (đã cài sẵn trong máy cloud), khung 390 × 844,
`deviceScaleFactor: 2`, chờ khoảng 5 giây cho Flutter vẽ xong. Chromium cần
`--use-gl=swiftshader --enable-unsafe-swiftshader`. Trên màn hình chính,
nút Chơi nằm quanh toạ độ (195, 736).

## 4. Dò lỗi chuyển động xe

Cảnh xe (`lib/game/scene/`) chạy được trong test, không cần vẽ:
`LotScene(board:, planner: RoutePlanner(SceneLayout.fit(...)))`, rồi gọi
`scene.update(1 / 60)` trong vòng lặp. Cách đã dùng để tìm xe đè nhau / kẹt
(11d-5):

- Sinh màn `LevelGenerator().generate(n, seed)` (thử seed tiếp nếu trả
  `null`), chạm ngẫu nhiên `board.lot.freeBuses` mỗi khi `!board.station.isFull && scene.hasRoom` (xem `_canSend` trong `lot_scene_test.dart`).
- Mỗi khung hình, kiểm tra hộp `BusBox` (thu nhỏ 1 px) của mọi xe đang chạy.
  Nếu 20 giây không có khung trống thì coi là kẹt; khi đó in `phase`,
  `travelled`, `poseOf`, `full`, `pendingHops` của từng xe.
- Chạy cả hai cỡ 390 × 700 và 360 × 560, nhiều màn (ví dụ mỗi 4 màn từ 1 tới
  600). Viết thành test tạm, **xoá trước khi commit**. Test chính thức đã có
  trong `test/game/scene/lot_scene_test.dart`.

## 5. Lỗi đã biết, chưa sửa

- Xe rẽ từ bãi ra đường vòng thì đuôi xe quét qua ô bên cạnh trong bãi
  khoảng 1–3 khung hình (≤ 50 ms, sâu tối đa ~0,3 tile). Vòng quanh bãi chỉ
  rộng 1,2 tile nên xe 2–3 tile không rẽ gọn được. Đã thử cho đuôi bám
  đường: quét vào bãi còn nhiều hơn. Muốn hết hẳn phải đổi hình dạng vòng
  (rộng hơn, hoặc vào cua ngoài bãi).
  Từ khi đi đường ngắn nhất (2026-12-22), xe hướng lên rẽ trái sang T cũng
  quét đuôi qua xe ở hàng trên cùng bên phải nó (thấy ở màn 37 khi chạy thử
  ngẫu nhiên). T đã nới lên 1,5 tile; muốn hết hẳn cần khoảng 1,85 tile.

## 6. Giao diện: cái gì đã theo kiểu pixel

- Đã có bộ dùng chung trong `lib/widgets/`: `PixelPalette`,
  `PixelButtonWidget` (`primary`, `secondary`, `neutral`, `link`),
  `PixelSheetWidget` (bảng trượt từ đáy), `PixelFramePainter`. Font tiêu đề
  pixel (`TitleFont`: Pixel Bus Sans, Fusion Pixel cho Nhật / Hàn / Trung),
  chữ thường Nunito. Thêm chuỗi tiếng Nhật, Hàn, Trung thì chạy lại
  `python3 assets/fonts/source/build_title_fonts.py` (cần `pip install
  fonttools brotli`) để font giữ chữ mới.
- Đã dùng: màn hình chính, bảng thắng / kẹt / mở khoá, Cửa hàng, chọn ngôn
  ngữ, Cài đặt.
- Biểu tượng: `PixelIconWidget(PixelIcon.x)` (bản đồ 16 × 16 trong
  `pixel_icon_pixels.dart`), thay `Icon` được vì lấy cỡ từ `IconTheme`.
  Cần biểu tượng mới thì vẽ thêm vào đó, đừng dùng `Icons.*`.
- **Còn widget Material mặc định**: thanh trượt và công tắc trong
  `settings_sheet_widget.dart`, `hud_widget.dart`, `booster_bar_widget.dart`,
  `pick_banner_widget.dart` (`IconButton` / nút Material). Đây là chỗ bắt
  đầu hợp lý cho việc nâng cấp giao diện.
- Ảnh chụp store (11e) cần giao diện cuối, nên làm giao diện trước 11e.

## 7. Thử thông báo cập nhật của Google Play

Play chỉ trả lời cho app **cài từ Play**: bản debug, bản cài bằng APK hay
bản Firebase App Distribution luôn coi như không có bản mới (không lỗi,
không hiện gì). Mã ở `lib/update/`, luật ở roadmap mục 10.

Cách thử khi app đã có trên Play Console (cần ít nhất một bản đã tải lên):

1. Bật **Chia sẻ ứng dụng nội bộ** (Internal app sharing) trong Play
   Console, thêm tài khoản Google của máy thử. Trên máy thử mở Play Store →
   Cài đặt → Giới thiệu, chạm 7 lần vào "Phiên bản Play Store" để bật
   "Chia sẻ ứng dụng nội bộ".
2. Tải lên bản A (ví dụ build 10), mở link chia sẻ trên máy thử và cài.
3. Tải lên bản B có số build lớn hơn (11), mở link của B nhưng **đừng bấm
   cập nhật** trong Play Store. Mở game (bản A): hộp thoại của Play hiện ra.
4. Đồng ý → chơi tiếp, tải xong thì về màn hình chính sẽ thấy "Có bản mới!"
   → "Khởi động lại" mở bản B.
5. Từ chối → mở lại game không hỏi nữa (3 ngày). Muốn thử lại ngay thì xoá
   dữ liệu app.

Độ ưu tiên (cập nhật bắt buộc) không thử được qua chia sẻ nội bộ; tin vào
test `test/update/` và thử khi phát hành thật bằng
`IN_APP_UPDATE_PRIORITY=4`.
