# Quy tắc cho dự án Pixel Bus Loop

Áp dụng cho mọi người và mọi công cụ AI (Claude, Copilot, Cursor...) làm việc
trên repo này.

**Nguồn sự thật là [`docs/roadmap.md`](docs/roadmap.md)**: triết lý thiết kế,
quy trình, kiến trúc, luật chơi, kích thước & pixel art, layout, bộ sinh màn,
độ khó, quy ước code và lộ trình. Đọc file đó trước khi làm. Muốn đổi một quyết
định thì sửa `docs/roadmap.md` trước (kèm một dòng trong "Nhật ký quyết định"),
rồi mới sửa code. `docs/bus_loop_spec.md` là spec gốc, chỉ để tham khảo.
Mẹo thực hành (bản web để chụp giao diện, dò lỗi chuyển động xe, lỗi đã
biết): [`docs/dev_notes.md`](docs/dev_notes.md).

Việc nào đã xong / đang làm / chưa làm xem ở mục **Backlog** (cuối mục 11
của `docs/roadmap.md`). Mỗi PR tự cập nhật trạng thái (✅ / 🟡 / ⬜ / ⛔) của
việc mình làm, trong cùng PR đó.

## Nhánh

- **Tên nhánh không được chứa tên AI**: không dùng `claude`, `anthropic`,
  `copilot`, `chatgpt`, `gpt`, `openai`, `gemini`, `bard`, `cursor`, `codex`,
  `devin`... (không phân biệt hoa thường). Đặt tên theo nội dung thay đổi, ví
  dụ `feat/traffic-min-gap`, `fix/jam-timer`, `chore/project-setup`.
  Workflow `Branch name` chặn pull request từ nhánh vi phạm.
- Chỉ có một nhánh lâu dài là `main` (giống Akari, Tents). Nhánh phụ tạo từ
  `main` và mở pull request vào `main`. Nhánh phụ được xoá sau khi merge.
- Commit message: Conventional Commits, tiếng Anh (`feat`, `fix`, `refactor`,
  `docs`, `chore`, `test`, `ci`, `perf`).

## Quy ước code (tóm tắt, chi tiết ở `docs/roadmap.md` mục 2–3)

- File UI (`*_screen.dart`, `*_widget.dart`, `widgets/`, component Flame trong
  `lib/game/`) ≤ 300 dòng. File logic không giới hạn dòng nhưng tránh god
  class: tách theo trách nhiệm.
- Mỗi file một class (`lib/`, `tools/`): tách class thì tách luôn file. Ngoại
  lệ: `State` private của widget, class con `sealed` để ở file `part`.
- Hàm ≤ 50 dòng, lồng khối ≤ 3 tầng.
- `lib/engine/` là Dart thuần: cấm Flutter, Flame, `dart:ui` và mọi file
  `lib/` ngoài `engine/`. `lib/game/` (Flame) chỉ vẽ và gửi lệnh, không chứa
  luật chơi. `tools/` chỉ dùng `lib/engine/`.
- **Engine tất định, theo lượt**: chỉ số nguyên, bộ sinh số ngẫu nhiên tự
  viết (cấm `dart:math`, `double`, `/`), không có thời gian: mỗi lần chạm
  xử lý xong và trả về sự kiện, hoạt cảnh chỉ phát lại sự kiện. Màn đã phát
  hành không được đổi (golden test).
- Từ vựng cố định: `tile`, `bus`, `capacity`, `length`, `heading`, `lot`,
  `blocker`, `station`, `bay`, `anchorColumn`, `arrival`, `passenger`,
  `color`, `kind`, `column`, `zone`, `curb`, `road`, `solution`, `jam`,
  `booster`, `revive`, `layout`, `level`, `levelNumber`, `difficulty`,
  `seed`. Không dùng từ đồng nghĩa (`car`, `customer`, `parking`, `slot`,
  `stack`, `queue`, `map`, `stage`...). Từ của lối chơi cũ (`loop`, `lane`,
  `depot`...) không dùng trong code mới.
- Màn hình `*_screen.dart`, widget thành phần `*_widget.dart` hoặc trong
  `widgets/`, component Flame `*_component.dart`.
- Code và comment trong code bằng tiếng Anh; tài liệu bằng tiếng Việt.

## Số phiên bản

Mỗi pull request có thay đổi người chơi thấy được tự nâng `x.y.z` trong
`version:` của `pubspec.yaml` (không đụng `+n`: số build do
`Store build` / `Distribute` tự tính): **patch** cho sửa lỗi / chỉnh nhỏ, **minor** cho tính năng
mới, **major** chỉ khi chủ dự án yêu cầu. Tính so với tag store mới nhất
(`v<x.y.z>+<n>`): đã nâng đủ bậc từ tag đó thì không nâng nữa. PR chỉ có
docs / test / ci / refactor thì không nâng. Chi tiết: [`docs/roadmap.md`](docs/roadmap.md) mục 2.

## Ghi chú phát hành

PR có thay đổi người chơi thấy được cũng sửa **cả 15 file** trong
`release_notes/` (mỗi ngôn ngữ của app một file, tên theo mã ngôn ngữ của
Google Play: `en-US`, `vi`, `es-ES`, `pt-BR`, `fr-FR`, `de-DE`, `it-IT`,
`ru-RU`, `tr-TR`, `id`, `th`, `ja-JP`, `ko-KR`, `zh-CN`, `zh-TW`; mỗi file ≤ 500
ký tự, mỗi ý một dòng bắt đầu bằng `• `, viết cho người chơi, dùng đúng thuật
ngữ trong bản dịch giao diện): file chưa đổi kể từ tag store mới nhất thì viết
lại từ đầu, đã đổi thì thêm / gộp ý. CI báo lỗi nếu thiếu file hoặc quá dài.

## Trước khi push

```bash
dart format --output=none --set-exit-if-changed lib test tools
flutter analyze
dart run tools/check_conventions.dart
flutter test
python3 .github/scripts/play_upload.py --check-notes release_notes
```

Tất cả phải sạch / pass (áp dụng từ giai đoạn 1, khi đã có project Flutter).
Mọi luật chơi và từng booster bắt buộc có unit test.
