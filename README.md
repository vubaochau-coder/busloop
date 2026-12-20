# Pixel Bus Loop

**Pixel Bus Loop** là game hyper casual phong cách pixel art viết bằng Flutter +
Flame, cùng họ với [Pixel Nonogram](https://github.com/vubaochau-coder/nonogram),
[Pixel Akari](https://github.com/vubaochau-coder/akari) và
[Pixel Tents](https://github.com/vubaochau-coder/tents). Bãi xe kẹt cứng:
chạm xe buýt có đường trống phía trước để xe chạy ra trạm đón ở giữa màn
hình; khách sát lề cùng màu lên xe, xe đầy thì đi. Trạm chỉ có vài chỗ đỗ,
nên phải tính thứ tự gỡ xe để không bị kẹt.

Trạng thái: **đổi lối chơi** (2026-12-20). Lối chơi cũ (xe chạy vòng) đã làm
tới giai đoạn 7 (quảng cáo, IAP, Firebase, App Distribution); engine và màn
chơi bãi xe làm ở giai đoạn 8–10. Lộ trình, luật chơi
và mọi quyết định thiết kế nằm ở [`docs/roadmap.md`](docs/roadmap.md); việc đã
xong / còn lại ở mục [Backlog](docs/roadmap.md#backlog). Quy tắc làm việc trên
repo ở [`CLAUDE.md`](CLAUDE.md).

Package: `com.chauvb.busloop` (Android trước, màn hình dọc).

## Chạy game

Phiên bản Flutter ghim ở `.fvmrc` (3.41.9).

```bash
flutter pub get
flutter run
```

## Kiểm tra

```bash
dart format --output=none --set-exit-if-changed lib test tools
flutter analyze
dart run tools/check_conventions.dart
flutter test
python3 .github/scripts/play_upload.py --check-notes release_notes
```

`tools/check_conventions.dart` kiểm tra các quy ước kiểm được bằng máy: file
UI (`*_screen.dart`, `*_widget.dart`, `widgets/`, `lib/game/`) không quá 300
dòng, mỗi file một class, `lib/engine/` không dùng Flutter / Flame và tất định
(không `dart:math`, `double`, phép chia `/`), `tools/` chỉ dùng `lib/engine/`.
CI chạy các bước trên cho push / pull request vào `main` khi có thay đổi code.

## Sinh lại màn chơi

```bash
dart run tools/build_seeds.dart --count 1000
```

Ghi `assets/levels/seeds.json` (seed đã kiểm của từng màn) và
`test/golden/level_hashes.txt` (mã băm để golden test bắt màn bị đổi). Chạy
khi sửa bộ sinh hoặc luật chơi (trước khi phát hành). Màn đã phát hành thì
không được đổi: xem `docs/roadmap.md` mục 8.5.
