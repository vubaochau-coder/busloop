# Pixel Bus Loop – Kim chỉ nam phát triển

> Tài liệu gốc của dự án. Mọi quyết định về quy trình, kiến trúc, luật chơi,
> bản đồ, bộ sinh màn chơi, độ khó và lộ trình đều ghi ở đây trước khi code.
> Muốn đổi một quyết định thì sửa file này trước (và ghi vào
> [Nhật ký quyết định](#12-nhật-ký-quyết-định)), rồi mới sửa code.
>
> Áp dụng cho mọi người và mọi công cụ AI làm việc trên repo này.

Trạng thái: **giai đoạn 7 (kiếm tiền & dữ liệu)**, đang làm; giai đoạn 3 còn
chờ chơi thử trên máy thật. Việc nào xong /
còn lại xem ngay ở [Backlog](#backlog) (mục 11), không cần đọc mã nguồn.

Ký hiệu trạng thái dùng trong file: ✅ đã xong và đã merge vào `main` ·
🟡 làm một phần / chưa kiểm trên máy thật · ⬜ chưa làm · ⛔ quyết định không làm.

Nguồn gốc: bản spec "Bus Loop 2D" của chủ dự án ([`bus_loop_spec.md`](bus_loop_spec.md)), cộng các quyết định chốt
khi thảo luận ngày 2026-12-19 (xem [Nhật ký quyết định](#12-nhật-ký-quyết-định)).
Chỗ nào file này khác spec thì **file này đúng**.

---

## 1. Mục tiêu

- Tên app: **Pixel Bus Loop** (cùng họ với Pixel Nonogram, Pixel Akari,
  Pixel Tents). Phụ đề trên store chốt sau (mục 13).
- Package / bundle ID: **`com.chauvb.busloop`**. **Không đổi được** sau khi
  lên store.
- Thể loại: **hyper casual / hybrid casual puzzle**. Đây là game đầu tiên của
  họ Pixel không phải giải đố logic theo lượt: xe chạy thời gian thực.
- Nền tảng: **Android trước**, chỉ màn hình dọc. iOS và web để sau (engine
  Dart thuần không chặn việc này).
- **Chơi được khi không có mạng**: màn chơi dựng lại trên máy từ seed, tiến
  độ lưu trên máy, không cần tài khoản.

### Triết lý thiết kế (kim chỉ nam cho mọi quyết định sau này)

1. **Thư giãn ngắn hạn, ít thao tác.** Một chạm cho nhiều giây thỏa mãn: một
   xe chở 20 khách, cả màn chỉ cần vài chục lần chạm. Ít thao tác là **mục
   tiêu**, không phải nhược điểm cần sửa.
2. **Luật đơn giản, nhìn là hiểu.** Mọi luật phải đúng như vật lý người chơi
   thấy trên màn hình (xe nào chạy qua trước thì đón trước). Không thêm luật
   ngầm cần giải thích (ví dụ "ưu tiên xe vào trước").
3. **Không rề rà.** Màn 1 để làm quen, bấm bừa cũng thắng. Từ màn 2 vào thẳng
   luồng chơi chính, không có chuỗi màn khởi động dài.
4. **Đọc bàn trong 1 giây.** Chỉ hàng đáy (lề đường) đón được khách; cột tự
   tụt xuống theo trọng lực.
5. **Kẹt là một phần của game.** Người chơi có thể kẹt và gỡ bằng booster hoặc
   xem quảng cáo, nhưng **mỗi màn luôn có ít nhất một cách thắng** (mục 8).
6. **Pixel art** đồng bộ họ Pixel (mục 6).

## 2. Quy trình, Git & quy ước code

### Nhánh
- **Tên nhánh không được chứa tên AI**: không dùng `claude`, `anthropic`,
  `copilot`, `chatgpt`, `gpt`, `openai`, `gemini`, `bard`, `cursor`, `codex`,
  `devin`... (không phân biệt hoa thường). Đặt tên theo nội dung thay đổi:
  `feat/...`, `fix/...`, `chore/...`, `ci/...`, `docs/...`, `test/...`.
  Có workflow `Branch name` chặn pull request từ nhánh vi phạm (chép từ
  Akari).
- Chỉ có một nhánh lâu dài là `main`. Nhánh phụ tạo từ `main` và mở pull
  request vào `main`. Merge xong thì workflow Distribute tự đẩy bản thử lên
  Firebase App Distribution; bản store build từ `main` bằng workflow
  `Store build` chạy tay (số build tự tính, ra file `.aab` đã ký, gắn tag
  `v<version>+<build>`).
- Nhánh phụ được xoá sau khi pull request được merge.
- Riêng giai đoạn 0 (file này, `CLAUDE.md`, `README.md`) đẩy thẳng lên `main`
  vì repo còn trống. Từ giai đoạn 1 trở đi luôn qua pull request.
- Nhánh khởi tạo dự án: `chore/project-setup`.

### Commit & tài liệu
- Commit message ngắn gọn theo Conventional Commits, **tiếng Anh**. Loại:
  `feat`, `fix`, `refactor`, `docs`, `chore`, `test`, `ci`, `perf`; có thể
  kèm phạm vi: `feat(engine): …`, `fix(traffic): …`.
- Tài liệu (`README.md`, `docs/`) viết **tiếng Việt**.
- Code, tên biến, comment trong code: tiếng Anh.

### Số phiên bản

Chép nguyên mục "Số phiên bản" của Akari:

- `version: x.y.z+n` trong `pubspec.yaml`. Phần `x.y.z` do **chính pull
  request tự nâng**; phần `+n` để nguyên: số build do `Store build` /
  `Distribute` tự tính (số lớn nhất trong tag store `v…+n` và trên Firebase
  App Distribution, cộng 1).
- Pull request có thay đổi người chơi thấy được thì nâng phiên bản **trong
  cùng PR** đó: **patch** cho sửa lỗi / chỉnh nhỏ, **minor** cho tính năng
  mới hoặc đổi đáng kể cách chơi, **major** chỉ khi chủ dự án yêu cầu (kể cả
  `0.x` lên `1.0.0`).
- **Không nâng** khi PR chỉ có `docs`, `test`, `ci`, `refactor` không đổi
  hành vi, hoặc `chore` cho công cụ / quy trình.
- **So với bản store gần nhất**, không so với `main`: lấy phiên bản trong tag
  `v<x.y.z>+<n>` mới nhất, nâng theo bậc lớn nhất trong các thay đổi từ tag
  đó tới nay (tính cả PR này). `pubspec.yaml` đã bằng hoặc cao hơn kết quả
  thì giữ nguyên.
- Mô tả PR ghi một dòng: phiên bản mới, bậc đã chọn và lý do.

### Ghi chú phát hành
- PR có thay đổi người chơi thấy được sửa cả 15 file
  `release_notes/<mã ngôn ngữ Play>.txt` trong cùng PR (`en-US`, `vi`,
  `es-ES`, `pt-BR`, `fr-FR`, `de-DE`, `it-IT`, `ru-RU`, `tr-TR`, `id`, `th`,
  `ja-JP`, `ko-KR`, `zh-CN`, `zh-TW`); mỗi file ≤ 500 ký tự, mỗi ý một dòng
  bắt đầu bằng `• `, viết cho người chơi, thuật ngữ khớp bản dịch giao diện.
  File chưa đổi kể từ tag store mới nhất thì viết lại từ đầu; đã đổi thì
  thêm / gộp ý. CI dừng nếu thiếu file hoặc quá dài
  (`python3 .github/scripts/play_upload.py --check-notes release_notes`).
- `Store build` tự đẩy bản build cùng ghi chú lên Google Play và gửi duyệt;
  chỉ gửi ghi chú cho ngôn ngữ trang store đã có.

### CI
- Chép từ Akari: chạy cho push / pull request vào `main`, **chỉ khi có thay
  đổi code** (danh sách `paths` trong `ci.yml`).
- Các bước: `flutter pub get --enforce-lockfile` →
  `dart format --output=none --set-exit-if-changed lib test tools` →
  `flutter analyze` → `dart run tools/check_conventions.dart` →
  `flutter test` → kiểm tra ghi chú phát hành.
- Phiên bản Flutter ghim ở `.fvmrc` (**3.41.9**, giống Akari), CI kiểm tra
  khớp với `environment.flutter` trong `pubspec.yaml`.
- Có thêm **golden test bộ sinh màn** (mục 8.5): đổi nhầm màn đã phát hành là
  CI đỏ.

### Quy ước code

**1. Độ dài file & hàm** (giống Akari)
- **File UI tối đa 300 dòng**: `*_screen.dart`, `*_widget.dart`, mọi file
  trong `widgets/`, và **mọi component Flame trong `lib/game/`**.
- **File logic không giới hạn số dòng** nhưng tránh **god class**: tách theo
  trách nhiệm, không tách cơ học theo số dòng.
- **Mỗi file một class** (trong `lib/` và `tools/`); tên file là tên class
  dạng `snake_case`. Ngoại lệ: `State` private của widget, class con của
  `sealed class` ở file `part`, file sinh tự động và file test.
- Mỗi hàm **tối đa 50 dòng** (mục tiêu 40), lồng khối không quá 3 tầng.
- `tools/check_conventions.dart` kiểm tra tự động (chép từ Akari, thêm
  `lib/game/` vào nhóm file UI).

**2. Tách cứng engine (Dart thuần) khỏi hiển thị (Flutter / Flame)**
- Toàn bộ `lib/engine/` (model, mô phỏng, solver, generator) **cấm**
  `import 'package:flutter/...'`, `package:flame/...` và `dart:ui`, và không
  import file nào trong `lib/` nằm ngoài `engine/`.
- `lib/game/` (Flame) **chỉ đọc** trạng thái engine để vẽ và chuyển thao tác
  của người chơi thành lệnh cho engine. Không có luật chơi nào nằm trong
  `lib/game/`.
- `tools/` chỉ import `lib/engine/`, chạy bằng `dart run`. Test engine chạy
  được bằng `dart test test/engine`.

**3. Tất định (determinism)**: bắt buộc, xem mục 3.4.

**4. Đặt tên & từ vựng**
- Chuẩn Dart: file / thư mục `snake_case`, class / enum `PascalCase`, biến /
  hàm `camelCase`.
- Màn hình `*_screen.dart` (class `...Screen`); widget thành phần
  `*_widget.dart` hoặc trong `widgets/`; component Flame `*_component.dart`.
- **Bộ từ vựng cố định**: không dùng từ đồng nghĩa trong ngoặc cho các khái
  niệm này.

| Tiếng Việt | Trong code | Không dùng |
|---|---|---|
| Ô lưới (đơn vị kích thước) | `tile` | `cell`, `square` |
| Xe bus | `bus` | `car`, `vehicle`, `van` |
| Sức chứa xe | `capacity` | `seats`, `size` |
| Khách | `passenger` | `customer`, `rider`, `person`, `people` |
| Màu khách / xe | `color` (enum `BusColor`) | `type`, `kind` (dành cho loại khách) |
| Loại khách (thường, "?", đóng băng…) | `passenger.kind` | `type`, `variant` |
| Cột khách | `column` | `stack`, `queue`, `pile` |
| Vùng khách đứng (nhóm cột) | `zone` | `area`, `plaza`, `square` |
| Ô lề / hàng đáy, nơi khách lên xe | `curb` | `bottom`, `front`, `edge` |
| Đường | `road` | `path`, `track`, `street` |
| Đoạn đường | `segment` | `edge`, `piece` |
| Đoạn đường có đón khách | `pickup segment` (`PickupSegment`) | `stop`, `station` |
| Vòng chạy của xe | `loop` | `ring`, `circuit` |
| Điểm nhập làn | `entry` | `ramp`, `spawn` |
| Lối thoát | `exit` | `out`, `despawn` |
| Bến chờ | `depot` | `garage`, `parking`, `station` |
| Làn chờ trong bến | `lane` | `queue`, `row`, `track` |
| Cụm khách cùng màu | `cluster` | `block`, `group`, `chunk` |
| Kẹt xe (thua) | `jam` | `deadlock`, `stuck`, `lose` |
| Công cụ hỗ trợ | `booster` | `powerup`, `item`, `tool` |
| Hồi sinh sau khi kẹt | `revive` | `continue`, `rescue` |
| Mẫu bản đồ (đường + vùng + bến) | `layout` | `map` (trùng kiểu `Map` của Dart), `template` |
| Màn chơi (dữ liệu đã dựng) | `level` | `stage`, `puzzle` |
| Số thứ tự màn | `levelNumber` | `index`, `stage` |
| Nhịp mô phỏng | `tick` | `frame`, `step` |
| Độ khó | `difficulty` | |
| Seed sinh màn | `seed` | |

**5. Kiểm tra chất lượng bắt buộc (quality gates)**
- Mọi luật chơi (đón khách, trọng lực, giãn cách xe, nhập làn, thoát, kẹt,
  thắng) và **từng booster** bắt buộc có unit test.
- Golden test bộ sinh màn (mục 8.5).
- Trước khi push: `dart format` không đổi gì, `flutter analyze` sạch
  (**0 issue**), `tools/check_conventions.dart` pass, `flutter test` pass,
  kiểm tra ghi chú phát hành pass.

## 3. Kiến trúc & thư viện

### 3.1. Thư viện

Giữ giống Akari / Tents, chỉ thêm thư viện khi giai đoạn dùng tới.

| Việc | Thư viện / cách làm | Trạng thái |
|---|---|---|
| Vòng lặp game, vẽ Arena và bến xe | **`flame`**. Chỉ dùng phần vẽ (component, sprite, camera). **Không dùng** physics của Flame / `forge2d`: mọi chuyển động do engine tự tính | ✅ |
| State app (menu, HUD, tiến độ) | `flutter_bloc`, `equatable` | ✅ |
| Lưu trữ | `hive_flutter`, chia box theo nhóm dữ liệu (mục 3.3), giá trị là chuỗi JSON có `"v"` | ✅ |
| Đa ngôn ngữ | `gen-l10n`, **15 ngôn ngữ như họ Pixel** | ⬜ |
| Giao diện ngoài Arena | HUD, bến xe, thanh booster, menu là widget Flutter; font pixel cho số và tiêu đề | ⬜ |
| Âm thanh, rung | `audioplayers` (chép từ Akari, kênh `USAGE_GAME`), haptic | ✅ |
| Quảng cáo | `google_mobile_ads` (chép `lib/ads/` từ Akari) | ✅ |
| Mua trong app | `in_app_purchase` (chép `lib/premium/` từ Akari) | ✅ |
| Báo cáo sự cố | `firebase_core` + `firebase_crashlytics` | ✅ |
| **Phân tích & cấu hình từ xa** | **`firebase_analytics` + `firebase_remote_config` ngay từ đầu** (mới so với Akari), xem mục 10 | ✅ |
| Lint | `flutter_lints` | ⬜ |

### 3.2. Cấu trúc thư mục (dự kiến)

```
lib/
  main.dart
  core/                 theme, màu, l10n_ext
  audio/                Âm thanh (audioplayers), SoundPlayer (combo), rung
  engine/               ★ Lõi game – Dart thuần, KHÔNG import Flutter / Flame
    math/               Số fixed-point, bộ sinh số ngẫu nhiên tự viết (mục 3.4)
    model/              BusColor, Passenger, Column, Bus, BusState, Depot
    layout/             Layout (vòng, điểm nhập, lối thoát, vị trí ô lề),
                        RectLayoutBuilder; sau này: mạng đường nhiều đoạn, đọc JSON
    level/              LevelSpec: khách từng cột, xe từng làn, kiểm tra luật 8.1
    simulation/         World (trạng thái + chạm làn + step), mỗi hệ một class:
                        Traffic, Gravity, Boarding, Outcome; SimConfig
    commands/           Booster, revive (giai đoạn 5); chạm làn là World.tapLane
    generator/          Rải cụm, chia xe vào làn, dựng Level từ (levelNumber, seed)
    solver/             Tìm một thứ tự chạm thắng bằng chính simulation
    progression/        Bảng tham số độ khó theo số màn, phiên bản bộ sinh
  game/                 Flame: ArenaGame, component vẽ đường, xe, khách, hiệu ứng
    sprites/            Bản đồ pixel (khách, xe, ký hiệu, chữ số) + nướng thành ảnh
    effects/            Khách nhảy, xe nén, khói, badge lắc (chỉ vẽ)
  screens/              home, play (HUD + GameWidget + booster), win, jam, settings
  ads/ premium/ data/ analytics/ remote/ firebase/ l10n/
assets/
  layouts/              Mẫu bản đồ JSON vẽ tay
  levels/               seeds.json (seed đã kiểm của từng màn) + màn vẽ tay
  sprites/ sounds/ fonts/
tools/
  build_seeds.dart      Sinh + kiểm tra màn, ghi assets/levels/seeds.json
  check_conventions.dart
test/
docs/
```

### 3.3. Hive box

Tiền tố `busloop_`, mỗi nhóm dữ liệu một box, hậu tố `_vN` là phiên bản cấu
trúc. Quy tắc như Akari: tên box là hằng số ở một chỗ, **không đổi tên sau khi
phát hành**, đổi cấu trúc thì migrate trong cùng box, mọi giá trị JSON có
trường `"v"`.

| Box | Nội dung (dự kiến) |
|---|---|
| `busloop_settings_v1` | Âm thanh, rung, ngôn ngữ, tốc độ 1x / 2x đã chọn |
| `busloop_progress_v1` | Màn hiện tại, số màn đã thắng, số lần kẹt / hồi sinh tổng |
| `busloop_inventory_v1` | Xu, số lượng từng booster, booster đã nhận quà mở khoá |
| `busloop_premium_v1` | Gói không quảng cáo, số gói booster đã trả tiền mà chưa cộng vào kho |
| `busloop_cosmetics_v1` | Skin xe đã mở và đang dùng (chừa sẵn, làm sau) |

Mỗi box lưu **một** chuỗi JSON dưới khoá `data` (ví dụ `{"v":1,"levelNumber":12,
"levelsWon":11,"jams":3,"revives":1}`). Đọc lỗi thì coi như người chơi mới.
Code đọc / ghi qua một interface `GameStore` (Hive trong app, bộ nhớ trong
test), gọn hơn Akari (mỗi box một store) vì dữ liệu còn ít.

### 3.4. Tất định (bắt buộc)

Cùng một `(levelNumber, phiên bản bộ sinh)` phải ra **đúng một màn giống hệt
nhau trên mọi máy**, và cùng một chuỗi lệnh phải ra cùng một kết quả. Điều
này cần cho phân tích dữ liệu (mọi người chơi cùng một màn N), cho solver
(kiểm tra trên máy dev đúng với game thật) và cho test.

1. **Bộ sinh số ngẫu nhiên tự viết** trong `lib/engine/math/` (SplitMix32
   hoặc PCG32, chỉ phép tính số nguyên 32-bit có mặt nạ, chạy đúng cả trên
   Dart VM lẫn web). **Cấm import `dart:math`** trong toàn bộ `lib/engine/`
   (cả `Random` lẫn `sin`, `sqrt`…); hàm toán cần dùng tự viết bằng số
   nguyên trong `lib/engine/math/`.
2. **Mô phỏng dùng số nguyên (fixed-point)**: vị trí và vận tốc tính bằng
   đơn vị con của tile (1 tile = 4096 đơn vị). **Cấm `double` và phép chia
   `/`** (ra `double`; dùng `~/`) trong toàn bộ `lib/engine/`. Đường cong (góc
   đường, đường Bézier nhập làn) tính bằng thuật toán số nguyên khi dựng
   layout.
3. **Nhịp cố định 60 tick / giây.** Flame gọi engine theo thời gian thật nhưng
   engine chỉ tiến theo từng tick nguyên; **tốc độ 2x = 2 tick mỗi tick thời
   gian thật**, không đổi luật.
4. **Mọi giới hạn tính bằng số tick / số bước, không bằng thời gian** (máy chậm
   và máy nhanh phải ra cùng kết quả).
5. **Duyệt dữ liệu theo thứ tự cố định**: `List`, hoặc `Map` giữ thứ tự chèn;
   không duyệt `Set` / `HashMap` khi kết quả phụ thuộc thứ tự.
6. **Màn đã phát hành thì đóng băng**: xem mục 8.5.

`tools/check_conventions.dart` chặn `dart:math`, `double`, `.toDouble()` và
`/` trong `lib/engine/` (bỏ qua comment và chuỗi). Test trong `test/` không bị
giới hạn.

## 4. Luật chơi

### 4.1. Thành phần

- **Vùng khách (`zone`)**: hình chữ nhật gồm nhiều **cột (`column`)** rộng 1
  tile. Mỗi cột có một **ô lề (`curb`)** nằm sát một **đoạn đường đón khách
  (`pickup segment`)**. Khách trong cột xếp thành hàng dọc, khách sát lề là
  khách duy nhất lên xe được. Trọng lực kéo khách **về phía lề** (layout
  chữ nhật: lề ở dưới, khách tụt xuống).
- **Mạng đường (`road`)**: đồ thị các đoạn đường một chiều, gồm **vòng
  (`loop`)**, **điểm nhập (`entry`)** từ bến và **lối thoát (`exit`)**.
- **Bến (`depot`)**: 2–4 **làn (`lane`)**, mỗi làn là hàng xe nối đuôi. Chỉ xe
  đầu làn chạm được; xe sau tự tiến lên.
- **Xe (`bus`)**: một màu, **sức chứa 20** (`capacity`, mặc định 20).
- **Khách (`passenger`)**: một màu, `kind` mặc định là khách thường.
- **6 màu cố định cho mọi màn** (mục 6.3).

### 4.2. Vòng đời xe

```
WaitingInDepot ──chạm──▶ MovingToEntry ──tới điểm nhập──▶ Merging ──có khe──▶ Looping
Looping ──đầy, hoặc hết khách cùng màu──▶ Leaving ──rẽ vào lối thoát──▶ Exiting ──ra khỏi màn──▶ (xoá)
```

- **Chạm xe đầu làn**: chỉ được khi số xe **đang chiếm vòng** nhỏ hơn
  `maxLoopBuses` (mặc định **5**). Xe chiếm vòng tính **từ lúc được chạm** cho
  tới lúc rẽ vào lối thoát (gồm `MovingToEntry`, `Merging`, `Looping`,
  `Leaving`). Vòng đã đầy thì chạm không có tác dụng, kèm tiếng còi trầm và
  badge `5/5` rung.
- **Tới điểm nhập**: xe chạy theo đường cong tính sẵn từ bến lên điểm nhập.
  Nếu có xe trên vòng nằm trong khoảng `[-minGap, +minGap]` quanh điểm nhập,
  xe mới dừng chờ rồi nhập ngay khi có khe.
- **Rời vòng**: xe chuyển sang `Leaving` khi **đầy** hoặc khi **không còn
  khách nào cùng màu trên bàn** (kể cả khách ở sâu trong cột). Gặp nhánh lối
  thoát đầu tiên thì rẽ ra, **trả lại 1 chỗ trên vòng ngay lúc rẽ**.
  Luật "hết khách cùng màu thì về" giữ cho game không bao giờ bị kẹt vì một xe
  không thể đầy (ví dụ sau booster Hốt Hàng Đáy), và người chơi thấy tự nhiên.
- Xe trong bến có màu **không còn khách nào** thì tự rời bến (có hiệu ứng),
  không bắt người chơi chạm.
- Xe đầy: hiệu ứng "đầy xe", tăng tốc 1,25x.

### 4.3. Giao thông (chống đè xe)

- Mọi xe trên đường có toạ độ `s` dọc theo đoạn đường đang đi.
- **`minGap` = 1,35 × chiều dài xe** (chiều dài xe 3 tile, mục 6.1). Trước mỗi
  tick, nếu khoảng cách tới xe phía trước nhỏ hơn `minGap` thì xe giảm tốc về
  tốc độ xe trước (giữ đúng `minGap`, không bao giờ đè).
- **Không có luật ưu tiên** giữa các xe: xe nào chạy qua cột trước thì đón
  trước.

### 4.4. Đón khách

- Xe ở trạng thái `Looping`, đang ở trên một `pickup segment`, còn chỗ, và
  **thân xe (3 tile) phủ ô lề** của một cột có khách sát lề cùng màu, không
  đang rơi → khách đó lên xe.
- **Nhịp đón**: mỗi xe đón tối đa 1 khách mỗi **5 tick** (≈ 83 ms ở 1x).
  Nhiều cột thoả điều kiện thì chọn cột **gần đầu xe nhất**.
- **Xe không dừng** để đón; chỉ giảm tốc khi bị xe trước chặn.
- Khách lên xe là **của xe đó ngay lập tức** (không có hai xe tranh một khách).
  Trong engine việc lên xe là **tức thì**; cú nhảy từ lề vào xe chỉ là hình
  vẽ, không ảnh hưởng luật.
- Cùng một tick, các xe được xét theo **thứ tự chạm** (xe chạm trước xét
  trước).

### 4.4a. Toạ độ và thứ tự trong một tick

- Vị trí xe là `s` = khoảng cách **đầu xe** dọc theo đường đang đi (đường
  nhập, vòng, đường thoát), tính bằng đơn vị fixed-point. Trên vòng `s` tăng
  theo chiều chạy và quay về 0 ở `perimeter`.
- Layout chữ nhật: `s = 0` là đầu trái cạnh đáy, cũng là **điểm nhập**; lối
  thoát ở đầu phải cạnh đáy. Thân xe phủ `[s − 3 tile, s]`; ô lề nằm dưới thân
  xe thì đón được.
- Thứ tự một tick (`World.step`): **xe chạy** (đường thoát → vòng, giữ
  `minGap` theo vị trí đầu tick → tối đa 1 xe nhập làn → đường nhập, xe sau
  không vượt xe trước) → **trọng lực** → **đón khách** → **kết quả** (xe đầy /
  hết khách cùng màu chuyển sang rời vòng, bến cho xe thừa về, thắng, đếm
  kẹt).

### 4.5. Trọng lực cột

- Khi khách sát lề rời cột, cả cột phía trên rơi 1 bậc về phía lề với gia tốc
  cố định (mục tiêu ≈ 40 tile/s², tinh chỉnh ở prototype) và nảy nhẹ khi chạm.
- Khách đang rơi chưa lên xe được; chạm lề xong thì xe đang phủ ô lề (hoặc xe
  sau) đón được ngay.

### 4.6. Thắng / kẹt

- **Thắng**: không còn khách nào trên bàn (lên xe là tức thì, mục 4.4).
- **Kẹt (`jam`)**, khi đồng thời:
  - số xe chiếm vòng bằng `maxLoopBuses`,
  - không cột nào đang rơi,
  - không xe nào đang chiếm vòng (kể cả xe đang trên đường nhập / chờ nhập)
    cùng màu với bất kỳ khách sát lề nào,
  - không xe nào đang `Leaving` / `Exiting` (sắp trả chỗ),
  - và tình trạng đó kéo dài **90 tick** (1,5 giây ở 1x).
- Kẹt thì hiện bảng: hồi sinh, dùng booster ở thanh dưới, hoặc chơi lại.
- **Hồi sinh = một lần Hốt Hàng Đáy miễn phí** (khách sát lề rời bàn, cột tụt
  xuống, màu mới lộ ra). Có thể kẹt lại; khi đó được hồi sinh tiếp. Lần hồi
  sinh **đầu tiên của mỗi lượt chơi màn là xem quảng cáo**, các lần sau trả
  **150 xu**, không giới hạn. Chơi lại màn thì được lại lượt quảng cáo.
- Booster Hốt Hàng Đáy và +1 Xe Vòng dùng được cả khi đang kẹt và gỡ kẹt
  luôn; Xáo Làn thì không (vòng vẫn đầy).

### 4.7. Booster

Mỗi booster là một **lệnh** (`command`) tác động lên trạng thái engine, tất
định, có unit test. Thêm booster mới = thêm một lệnh.

| Booster | Tác dụng |
|---|---|
| 🚐 **Hốt Hàng Đáy** | Toàn bộ khách sát lề rời bàn (một xe nhỏ đến chở đi), các cột tụt xuống. Các xe cùng màu tự xử lý nhờ luật "hết khách cùng màu thì về" |
| 🛣️ **+1 Xe Vòng** | `maxLoopBuses` + 1 cho tới hết màn (5 → 6: vừa đủ cho 6 màu, nên rất mạnh). **Mỗi màn 1 lần** |
| 🔀 **Xáo Làn** | Xáo các xe trong bến, mỗi làn giữ nguyên số xe. Dùng bộ sinh số của màn với seed `(seed màn, số lần đã xáo)` nên vẫn tất định |

Kinh tế booster và hồi sinh: mục 10.

### 4.8. Tốc độ 1x / 2x

Nút gạt trên HUD, nhớ lựa chọn. 2x = engine chạy 2 tick mỗi tick thời gian
thật: xe, trọng lực, nhịp đón đều nhanh gấp đôi, **luật không đổi**.

### 4.9. Cơ chế mở rộng (sau MVP, mở khóa dần theo màn)

Engine chừa sẵn `passenger.kind` và `bus.capacity` để thêm mà không đổi
kiến trúc:

- **Khách "?"**: chưa thấy màu cho tới khi xuống sát lề.
- **Khách đóng băng**: chặn cột cho tới khi có xe cùng màu chạy qua N lần (chi
  tiết chốt khi làm).
- **Xe sức chứa khác** (10, 20, 40…): luật sinh màn đã viết dạng tổng quát
  (mục 8.1).
- **Layout mới**: vòng số 8, tháp, nhiều vùng khách, nhiều lề đón, nhiều lối
  vào / ra (mục 7).
- Làn bị khoá, xe "?" trong bến…

## 5. Bố cục màn hình (dọc)

| Vùng | Chiều cao | Nội dung |
|---|---|---|
| HUD | ~10% | Số màn, thanh tiến độ `0–100%` kèm `142 / 360`, nút `1x`/`2x`, âm thanh, chơi lại |
| Arena | ~62% (giãn theo máy) | Layout (đường + vùng khách). Vùng khách có **mặt nạ cắt**, chỉ hiện các hàng gần lề, mép xa lề **mờ dần** để biết còn nhiều khách phía sau. Đoạn đường dưới hàng lề sơn **ô đón khách** (khung vàng, hai đầu kẻ sọc, như vịnh đón xe buýt ngoài đường) để thấy rõ chỗ xe đón. Nền vùng khách xám có lưới, đường xám đậm, khách có viền tối cho dễ phân biệt màu |
| Badge vòng | 1 dòng | `3/5 🚌` (đỏ + rung khi đầy) đặt **ngay trên bến**, giữa vòng và làn chờ: chỗ người chơi nhìn trước khi chạm |
| Bến xe | phần còn lại | 2–4 làn, xe chờ xếp dọc kéo dài tới đáy màn hình (phần dưới bị cắt), **không hiện số xe còn lại** |
| Thanh booster | ~8% | 3 booster: số đang có (`x2`), hết thì hiện giá xu, chưa mở thì hiện ổ khoá + `Màn N` |
| Thẻ trên Arena | — | Mở khoá booster (kèm quà), thắng (xu + "Nhân đôi xu" bằng quảng cáo + "Màn tiếp"), kẹt (hồi sinh, gợi ý dùng booster, "Chơi lại"). Thẻ chỉ che Arena, không che thanh booster |

Máy dài hơn 9:16 thì phần thừa nới cho Arena và bến xe, không kéo giãn hình.

## 6. Kích thước & đồ họa pixel

### 6.1. Lưới tile

**Đơn vị là tile, 1 tile = 1 khách = 16 × 16 px trong sprite.**

| Thành phần | Kích thước |
|---|---|
| Cột khách | Rộng 1 tile |
| Đường | Rộng **2 tile**, chỉ chạy theo trục ngang / dọc; góc là cung tròn cố định, bán kính ngoài 2 tile. MVP không có đường chéo |
| Xe bus | **2 × 3 tile** (rộng × dài) |
| Làn trong bến | Rộng 2 tile, tối đa 4 làn |
| **Khung layout tối đa** | **14 × 18 tile** (rộng × cao) |

Ví dụ layout chữ nhật lớn nhất: ngang 2 (đường) + 10 cột khách + 2 (đường),
dọc 2 + 14 hàng nhìn thấy + 2.

### 6.2. Zoom

- **Chỉ phóng to theo bội số nguyên** để pixel luôn sắc nét: hệ số zoom = số
  nguyên lớn nhất mà layout vẫn vừa khung Arena. Phần dư thành lề.
- Ví dụ layout 14 tile: màn 1080 px → ×4, 720 px → ×3, 1440 px → ×6. Layout
  nhỏ ở màn dễ tự zoom lên ×5, ×6.
- HUD, bến xe, thanh booster là widget Flutter, không zoom theo layout.

### 6.3. Màu & hình

- **6 màu khách / xe, cố định, mọi màn đều có đủ 6 màu.** Không thêm màu thứ 7.
  Lý do chọn 6: vòng chứa tối đa 5 xe, nên với 6 màu luôn thiếu một chỗ và
  quyết định "thả xe màu nào vào vòng" mới có ý nghĩa (với ≤ 5 màu người chơi
  giữ mỗi màu một xe là không bao giờ kẹt).
- Mỗi màu có **một ký hiệu riêng** (5 × 5 px, trắng) **trên áo khách và trên
  nóc xe** (gấp đôi, 10 × 10 px) để người mù màu vẫn phân biệt được:

  | Màu | Thân | Phần tối | Ký hiệu |
  |---|---|---|---|
  | Đỏ | `#E33C32` | `#A02822` | ♥ tim |
  | Xanh dương | `#548EE7` | `#2758B0` | ◆ thoi |
  | Vàng | `#F6C531` | `#B88A12` | ★ sao |
  | Xanh lá | `#3BAA50` | `#22702F` | ✚ chữ thập |
  | Tím | `#8630CB` | `#532383` | ☾ trăng |
  | Cam | `#E0760D` | `#984C0C` | ▲ tam giác |

  Màu chung: viền `#1E2128`, da `#F2C9A0`, tóc `#5A3A22`, kính `#CFE8F5`.
  Bảng màu đã kiểm bằng mô phỏng mù màu đỏ, lục, lam (Machado 2009, khoảng
  cách CIELAB): cặp gần nhau nhất từ ΔE 7 (xanh dương / tím, mù màu lục)
  lên ΔE ≥ 17 sau khi chỉnh độ sáng 4 màu; phần còn lại do ký hiệu gánh.
- **Sprite là bản đồ pixel trong code** (`lib/game/sprites/`, mỗi chữ cái một
  màu), nướng thành ảnh một lần khi mở game, vẽ không làm mịn
  (`FilterQuality.none`). Khách 16 × 16 px (1 tile). Xe nhìn từ trên xuống,
  20 × 36 px, đầu xe có kính và đèn, đuôi tối; số ghế trống là chữ số pixel
  3 × 5 (vẽ gấp đôi) trên biển tối ở nửa sau xe, luôn thẳng đứng dù xe quay
  hướng nào.
- **Vị trí vẽ bám lưới pixel ảo**. Squash & stretch, nhún nảy, khách nhảy lên
  xe làm bằng **khung hình sprite**, không co giãn ảnh (co giãn làm vỡ pixel).

## 7. Layout (mẫu bản đồ)

- Layout là **dữ liệu JSON vẽ tay** trong `assets/layouts/`, không viết cứng
  trong code. Gồm:
  - **Mạng đường**: danh sách đoạn (thẳng / góc), nối thành đồ thị; đánh dấu
    vòng, điểm nhập từ bến, các nhánh lối thoát.
  - **Vùng khách**: hình chữ nhật trên lưới tile, hướng trọng lực, đoạn đường
    đón tương ứng.
  - **Bến**: số làn tối đa của layout.
- **Luật bắt buộc cho mọi layout**: nằm trên lưới tile, vừa khung 14 × 18,
  đường rộng 2 tile, mỗi cột có đúng một ô lề sát một đoạn đón, vòng phải đủ
  dài cho `maxLoopBuses + 1` xe với giãn cách `minGap`. Tool kiểm tra các luật
  này khi đọc layout.
- **MVP**: một layout chữ nhật (vòng ngược chiều kim đồng hồ quanh một vùng
  khách, cạnh đáy chạy trái → phải là đoạn đón, điểm nhập góc dưới-trái, lối
  thoát góc dưới-phải), vài biến thể số cột (6, 8, 10).
- **Sau MVP**: vòng số 8, tháp, nhiều vùng khách, nhiều đoạn đón, nhiều lối
  vào / ra.

## 8. Bộ sinh màn chơi

### 8.1. Luật số lượng

- Mọi cụm có kích thước **4, 8, 12 hoặc 16**.
- **Tổng khách mỗi màu = tổng sức chứa các xe màu đó.** Với xe 20 chỗ (MVP),
  khách mỗi màu là **bội của 20**. Số khách mỗi màu không cần bằng nhau
  (ví dụ 240 = 20+40+40+40+40+60).
- Mọi màn có **đủ 6 màu**.

### 8.2. Rải cụm

- Cụm là **khối chữ nhật rộng 2–4 cột**, ưu tiên nằm ngang: 4 = 4×1 hoặc 2×2,
  8 = 4×2, 12 = 4×3, 16 = 4×4. Không có cụm 1 cột (cụm dọc mảnh bị đón rải rác,
  mất cảm giác "hốt một khối").
- Cách xếp (bộ sinh phiên bản 1): bàn chia thành **ô đôi 2 cột**; mỗi cụm đặt
  lên ô đôi thấp nhất, rộng 4 cột nếu ô bên cạnh cao bằng (ưu tiên, 3/4 số
  lần), không thì rộng 2 cột (2×2, 2×4, 2×6, 2×8; khi chỉ còn 2 cột thì ưu
  tiên cụm 4 / 8 để không có cột cao mảnh). Vì vậy hai cột của một ô đôi luôn
  giống nhau lúc bắt đầu. Trong vài cụm kế tiếp, chọn cụm khác màu với chỗ nó
  đặt lên.
- Số khách mỗi màu chia thành cụm ngẫu nhiên, tỉ lệ 4 : 8 : 12 : 16 =
  1 : 3 : 3 : 2.
- Các cụm cùng màu rải ở **nhiều cột và nhiều độ sâu**, xen kẽ màu khác, để xe
  phải chạy nhiều vòng mới đầy, thay vì đầy ngay trong một vòng.
- Khi chơi, các cột bị đón không đều nên khối lệch dần; đó là điều tự nhiên.

### 8.3. Chia xe vào làn

- Số làn và cách xếp xe trong làn là **núm chỉnh độ khó chính**: nhiều làn =
  nhiều lựa chọn = dễ; ít làn = thứ tự bị ép = khó.
- Núm phụ: xe cùng màu nằm liền nhau (dễ) hay xen kẽ, xe cần dùng bị chôn sâu
  (khó).
- Phiên bản 1: mỗi màu ít nhất 1 xe, tối đa 6; xe xáo ngẫu nhiên rồi chia
  lần lượt vào các làn. Chưa dùng núm phụ.

### 8.4. Kiểm tra có ít nhất một cách thắng

- **Solver chính là engine của game**: chạy simulation, thử các thứ tự chạm
  (tìm kiếm có cắt tỉa) cho tới khi thắng. Seed không tìm ra cách thắng thì
  thử seed kế tiếp.
- **Giới hạn bằng số bước**, không bằng thời gian (mục 3.4).
- Booster và hồi sinh **không** tính vào cách thắng: màn phải thắng được khi
  không dùng gì.
- Cách làm (`lib/engine/solver/`): tìm kiếm theo chiều sâu. Mỗi lúc được gửi
  xe, solver chọn **chạm một làn** hoặc **chờ** tới khi vòng trống chỗ / màu
  ở lề đổi (chờ tối đa 2 vòng xe chạy). Thử trước làn có nhiều khách cùng màu
  gần lề (3 hàng đầu, càng gần càng nặng), trừ điểm nếu màu đó đã có xe ngoài
  vòng; chờ được thử trước khi không làn nào có ích. Mỗi seed tối đa **400
  nút** tìm kiếm, mỗi lần chơi tối đa 20 phút trong game; thử seed 0, 1, 2…
  tối đa 60 seed. Màn nào chưa có seed thì tool thử lượt hai: 3000 nút, 200
  seed (ví dụ màn 306). Solver không cần tìm cách chơi hay nhất, chỉ cần chứng minh
  có một cách thắng (chuỗi chạm tìm được chơi lại trong engine đúng là thắng).
- Thực tế (phiên bản 1, `SimConfig` hiện tại): 1000 màn mất khoảng 20 phút
  trên máy 4 nhân; màn càng nhiều xe càng lâu. Màn solver tìm được dễ hơn màn
  ngẫu nhiên trung bình một chút; số liệu chơi thật sẽ cho biết có cần thêm
  núm độ khó không.

### 8.5. Seed, đóng băng màn và phiên bản bộ sinh

- **Màn N dựng lại từ `(N, phiên bản bộ sinh, seed)`.** Tool
  `tools/build_seeds.dart` chạy trên máy dev: sinh, kiểm tra (8.4), chấm độ
  khó, rồi lưu **seed đã đạt** của từng màn vào `assets/levels/seeds.json`
  (mỗi màn một con số). Trong app, dựng màn từ seed **không cần chạy solver**:
  không phải chờ, chắc chắn có cách thắng.
- Màn vượt quá danh sách seed: sinh trên máy, có solver giới hạn số bước, chuẩn
  bị sẵn trong isolate khi người chơi đang chơi màn trước. Vì mô phỏng tất định
  nên mọi máy vẫn ra cùng màn.
- **Màn đã phát hành thì đóng băng.** Bộ sinh có số phiên bản; muốn cải tiến
  thì phiên bản mới chỉ áp dụng từ màn K trở đi, code phiên bản cũ giữ nguyên.
  **Bảng tham số độ khó đóng gói trong app, không đặt qua Remote Config.**
- **Golden test**: CI so mã băm của màn 1–1000 với file đã lưu; đổi nhầm màn
  là CI đỏ.
- Màn vẽ tay (màn 1, màn giới thiệu layout / cơ chế mới) là JSON trong
  `assets/levels/`, **ghi đè** màn sinh tự động ở đúng số màn đó.
- Mọi sự kiện phân tích gửi kèm `levelNumber` và phiên bản bộ sinh.
- Định dạng: `seeds.json` = `{"generatorVersion": 1, "seeds": [null, 0, 3,
  …]}` (phần tử N−1 là seed của màn N, `null` là màn vẽ tay). Màn vẽ tay
  `level_<N>.json`: cột và làn là chuỗi chữ cái theo màu `r b y g p o`, cột
  tính từ lề ra, làn tính từ đầu bến. Mã băm: FNV-1a 32 bit trên toàn bộ nội
  dung màn, lưu ở `test/golden/level_hashes.txt` (màn 1–1000).
- **Trước khi phát hành lần đầu** được sửa bộ sinh và chạy lại
  `tools/build_seeds.dart` thoải mái (chưa ai chơi). Mã băm chỉ phủ nội dung
  màn, không phủ việc thắng được: **đổi `SimConfig` (tốc độ, nhịp đón…) thì
  phải chạy lại tool** để kiểm lại mọi seed.

## 9. Độ khó & tiến trình

- Không có lựa chọn mức độ khó: **một chuỗi màn duy nhất**, độ khó tăng dần
  đơn giản theo bảng tham số, không làm đường cong răng cưa phức tạp.
- **Màn 1 vẽ tay, bấm bừa cũng thắng**: 6 màu × 20 = 120 khách, 6 xe, 10 cột ×
  12 hàng, **thấy toàn bộ bàn**. Vì chỉ có 6 xe, tool thử **mọi thứ tự chạm**
  và xác nhận thứ tự nào cũng thắng. Không cần luật riêng cho màn 1.
- **Từ màn 2 vào thẳng luồng chơi.**

Bảng tham số ban đầu (6 màu, xe 20 chỗ, 5 chỗ trên vòng; tinh chỉnh bằng
prototype và số liệu phân tích):

| Màn | Cột | Tổng khách | Xe | Làn | Độ sâu (hàng) |
|---|:-:|:-:|:-:|:-:|:-:|
| 1 | 10 | 120 | 6 | 3 | 12, thấy hết |
| 2–10 | 10 | 180–240 | 9–12 | 4 | 18–24 |
| 11–30 | 10 | 240–360 | 12–18 | 4 (tới màn 20) → 3 | 24–36 |
| 31+ | 10 | 360–480 | 18–24 (+1 xe mỗi 12 màn) | 3 | 36–48 |

- Mỗi lúc hiện 10–14 hàng gần lề.
- Từ khoảng màn 20, cứ vài màn đổi layout hoặc mở một cơ chế mới để người chơi
  không chán.
- Có thể có màn Boss (lớn hơn, nhiều xe hơn) định kỳ; chốt sau.

## 10. Kiếm tiền & dữ liệu

- **Quảng cáo có thưởng**: hồi sinh lần đầu mỗi màn, nhân đôi xu khi thắng.
- **Kinh tế (giai đoạn 5, mặc định trong `EconomyConfig`, Remote Config ghi
  đè được ở giai đoạn 7)**: thắng màn **+10 xu** (xem quảng cáo nhân đôi);
  mỗi booster **100 xu** khi hết; hồi sinh sau lần đầu **150 xu**. Booster
  **mở dần**: Hốt Hàng Đáy từ màn 3, +1 Xe Vòng từ màn 5, Xáo Làn từ màn 7;
  mở ra **tặng 2** cái (người chơi vượt qua mốc mà chưa nhận thì nhận bù).
- Bản không có quảng cáo (web, iOS chưa làm) cho thưởng ngay. Quảng cáo
  có thưởng chưa tải xong thì báo "Quảng cáo chưa sẵn sàng", không cho
  thưởng.
- **Quảng cáo xen kẽ** khi bấm "Màn tiếp" ở thẻ thắng: **không hiện sau màn
  1–3**, từ màn 4 thì **cứ 2 màn thắng một lần**, cách nhau **ít nhất 60
  giây** (tính từ lúc mở app với lần đầu). Quảng cáo có thưởng không tính.
  Cả ba con số đặt qua Remote Config. Gói không quảng cáo tắt quảng cáo xen
  kẽ, giữ quảng cáo có thưởng (người chơi tự chọn xem).
- **IAP** (Google Play, mở từ nút xu trên HUD): `remove_ads` (một lần, bỏ
  quảng cáo xen kẽ; khôi phục khi cài lại, thu hồi khi hoàn tiền) và
  `booster_pack` (mua nhiều lần: 3 mỗi loại booster + 300 xu). Gói booster đã
  trả tiền được ghi vào `busloop_premium_v1` trước, rồi mới cộng vào kho, để
  không mất khi app tắt giữa chừng. Skin xe pixel là hướng mở rộng (chừa sẵn
  box `busloop_cosmetics_v1`).
- **Firebase Analytics ngay từ đầu**: `level_start`, `level_win`, `jam`,
  `revive` (`paid_with` ad / coins), `booster_use`, `ad_shown` (theo vị trí),
  `ad_impression` (doanh thu từng lượt hiển thị); sự kiện màn kèm
  `level_number`, `generator_version`, `seconds` (thời gian trong engine) và
  `taps`.
- **Remote Config chỉ cho quảng cáo, giá và kinh tế**, không cho bảng độ khó
  (mục 8.5) và không cho màn mở booster. Khoá: `win_coins`,
  `win_ad_multiplier`, `booster_price`, `revive_price`, `unlock_gift`,
  `pack_boosters`, `pack_coins`, `interstitial_first_level`,
  `interstitial_every_wins`, `interstitial_min_seconds`; mặc định đóng gói
  trong app lấy từ `EconomyConfig` / `InterstitialPolicyConfig`. Giá trị tải
  về áp dụng từ lần mở app sau (giá không đổi giữa chừng).
- **Project Firebase riêng** cho Pixel Bus Loop (không dùng chung
  `chess-app-chauvb` với ba game trước): Analytics và Remote Config gắn với
  cả project, dùng chung sẽ lẫn số liệu và tham số, và không chuyển app sang
  project khác được. Chưa có `android/app/google-services.json` thì app vẫn
  chạy, chỉ không có Firebase.

## 11. Lộ trình

Mỗi giai đoạn là một hoặc vài pull request vào `main`. Chỉ sang giai đoạn sau
khi giai đoạn trước đã merge và test pass.

| # | Giai đoạn | Nội dung | Xong khi |
|---|---|---|---|
| 0 | ✅ **Chốt quy tắc** | File này, `CLAUDE.md`, `README.md` | Chủ dự án duyệt, mục 13 có quyết định cho những gì giai đoạn 1–3 cần |
| 1 | ✅ Khởi tạo dự án | `flutter create` (`com.chauvb.busloop`, Android, dọc), `.fvmrc`, `pubspec`, lint, CI, workflow `Branch name`, `check_conventions` (thêm luật tất định), `release_notes/`, script Play chép từ Akari | CI xanh trên project rỗng |
| 2 | ✅ Lõi engine | Fixed-point, RNG, model, layout chữ nhật, simulation: xe chạy, giãn cách, nhập làn, đón khách, trọng lực, thoát, kẹt, thắng; lệnh chạm xe | Test luật chơi pass; một màn chạy trọn bằng test |
| 3 | 🟡 Prototype Flame | Vẽ hình khối tạm, chạm xe, HUD tối thiểu, 1x / 2x | Chơi được trên máy thật, **tinh chỉnh tốc độ, nhịp đón, trọng lực** |
| 4 | ✅ Bộ sinh + solver | Rải cụm, chia làn, solver bằng simulation, bảng tham số, `tools/build_seeds.dart`, `seeds.json`, golden test, màn 1 vẽ tay | Sinh ổn định theo seed, golden test xanh |
| 5 | ✅ Gameplay đầy đủ | Booster, bảng kẹt / hồi sinh, màn thắng, lưu tiến độ, kho booster | Chơi liên tục nhiều màn |
| 6 | ✅ Pixel art & âm thanh | Sprite 6 màu, hiệu ứng (khung hình), âm thanh, rung | Đủ "juice" như mục 5 của [spec gốc](bus_loop_spec.md) |
| 7 | 🟡 Kiếm tiền & dữ liệu | Quảng cáo, IAP, Analytics, Remote Config, Crashlytics, Firebase App Distribution | Bản thử nội bộ có quảng cáo test |
| 8 | ⬜ Hoàn thiện | 15 ngôn ngữ, cài đặt, icon, splash, trang store | Sẵn sàng close testing |
| 9 | ⬜ Phát hành | Kiểm tra nhãn hiệu tên, `Store build` | Bản store |
| 10+ | ⬜ Mở rộng | Layout mới, khách "?", đóng băng, skin xe… | Theo số liệu phân tích |

### Backlog

Danh sách việc theo PR, để người / agent khác biết ngay cái gì đã có. Xong
việc nào thì đánh dấu ✅ kèm số PR trong cùng PR đó.

**Đã xong (✅, đã merge vào `main`)**

- ✅ Giai đoạn 0: chốt quy tắc (file này, `CLAUDE.md`, `README.md`, spec gốc
  `docs/bus_loop_spec.md`), đẩy thẳng lên `main`.
- ✅ Giai đoạn 1 (busloop#1, `chore/project-setup`): `flutter create` (Android,
  `com.chauvb.busloop`, tên "Pixel Bus Loop", khoá màn hình dọc), `.fvmrc`
  3.41.9, `pubspec` tối thiểu (`0.1.0`), lint, CI và workflow `Branch name`
  chép từ Akari, `tools/check_conventions.dart` (thêm `lib/game/` vào nhóm
  file UI, cấm Flame trong engine, luật tất định: cấm `dart:math`, `double`,
  `/` trong `lib/engine/`), `release_notes/` 15 ngôn ngữ, script Play
  (`play_upload.py`, `google_token.py` + test). Chưa có: workflow Distribute /
  Store build / Crashlytics (giai đoạn 7), icon (giai đoạn 8). Chưa build thử
  APK (máy CI không cần Android SDK cho các bước kiểm tra).

- ✅ Giai đoạn 2 (busloop#2, `feat/engine-core`): `lib/engine/math` (fixed-point,
  `Rng` SplitMix32 có giá trị chuẩn), `model` (màu, khách, cột có trọng lực,
  xe, bến), `layout` (layout chữ nhật), `level` (`LevelSpec` + kiểm tra luật
  8.1), `simulation` (`World`, `Traffic`, `Gravity`, `Boarding`, `Outcome`,
  `SimConfig`, chạm làn). Test: từng luật ở mục 4, giãn cách không bao giờ
  dưới `minGap`, một màn chạy tới thắng, kẹt đúng 90 tick, tất định (cùng
  chuỗi chạm → cùng kết quả từng tick). Chưa có: booster (giai đoạn 5), layout
  JSON và hình học để vẽ (giai đoạn 3).


- ✅ Giai đoạn 3, phần code (busloop#3 `feat/flame-prototype`, busloop#4
  `feat/prototype-ui-feedback`): thêm `flame`; `lib/game/`
  (`ArenaGame` chạy engine 60 tick / giây, 2x = 2 tick; zoom theo bội số
  nguyên 16 px; `ArenaComponent` vẽ và nhận chạm làn; `RectRoadGeometry`
  đổi `s` sang toạ độ tile; painter cho đường, vùng khách (mờ dần hàng trên),
  xe (số chỗ trống, viền trắng khi rời vòng), bến); màn chơi tạm
  `PlayScreen` (HUD: tiến độ, badge `x/5` đỏ khi đầy, 1x / 2x, chơi lại, bảng
  chỉnh tốc độ xe / trọng lực / nhịp đón; thẻ thắng / kẹt; chọn cỡ màn 120 /
  240 / 360 khách và màn ngẫu nhiên mới); `PrototypeLevels` (màn ngẫu nhiên
  tạm, cụm 2×2, **chưa kiểm có cách thắng**, giai đoạn 4 thay); font Nunito
  đóng gói trong app. Sửa theo góp ý giao diện lần 1
  (`feat/prototype-ui-feedback`): xe vẽ nhỏ hơn (2,3 × 1,1 tile) và đặt
  giữa thân trên đường nên không tràn ở khúc cua; ô đón khách trên đường;
  đường đậm, nền vùng khách xám có lưới, khách có viền; vạch giữa cho đường
  nhập / lối ra, lấp góc chỗ đường nhập nối vòng; bến kéo tới đáy màn hình,
  bỏ `+N`. Lần 2: badge `x/5` vẽ trong Arena ngay trên bến; đường nhập
  ngắn lại 4 tile (đủ một xe chờ nhập + khúc cua); ô đón khách mờ hơn; bỏ
  mọi điều khiển của bản thử khỏi màn hình (màn cố định 240 khách / 4 làn,
  "chơi lại" và "màn mới" trên thẻ kết quả; bảng chỉnh thông số mở bằng
  nhấn giữ thanh tiến độ). Bản web để chủ dự án chơi thử dựng riêng ngoài repo
  (không commit thư mục `web/`). `PrototypeLevels` đã bị giai đoạn 4 thay.

- ✅ Giai đoạn 4 (busloop#5, `feat/level-generator`): `lib/engine/generator/`
  (`DifficultyTable`, `ClusterSplitter`, `ClusterPacker`, `LevelGenerator`
  phiên bản 1, `SeedFinder`), `lib/engine/solver/` (`Solver` tìm kiếm có
  giới hạn số nút, `SolverMoves`, `EveryOrderCheck` cho màn 1, `TapMove`),
  `lib/engine/level/` (`LevelSpecCodec`, `LevelHash`, `SeedList`,
  `LevelSource`), `World.copy()`. `tools/build_seeds.dart` (chạy song song
  nhiều isolate) sinh `assets/levels/seeds.json` và
  `test/golden/level_hashes.txt` cho màn 1–1000; màn 1 vẽ tay
  `assets/levels/level_1.json` (thắng ở cả 90 thứ tự chạm). Golden test trong
  CI. App chơi lần lượt màn 1, 2, 3… (chưa lưu tiến độ), HUD hiện "Màn N",
  thắng thì "Màn tiếp", kẹt thì "Chơi lại". Màn quá danh sách seed: sinh +
  solver trong isolate (`compute`). Đường nhập 4 tile làm xe lên vòng nhanh
  hơn: seed đã kiểm với `SimConfig` hiện tại.

- ✅ Giai đoạn 5 (busloop#6, `feat/gameplay-loop`): `lib/engine/commands/` (Hốt Hàng
  Đáy, +1 Xe Vòng, Xáo Làn, hồi sinh, `BoosterCommands`; `World` thêm
  `seed`, `shuffleCount`, `extraLoopPlaces`; `LevelSpec.seed`), lưu trữ Hive
  (`GameStore`, 3 box), `EconomyConfig`, `RewardedAds` + `NoRewardedAds`
  (thưởng ngay tới giai đoạn 7), `PlayCubit` (thắng, kẹt, hồi sinh, trả
  booster, mở khoá + quà, tốc độ), màn chơi: HUD có xu, thanh booster, thẻ mở
  khoá / thắng / kẹt; tiếp tục đúng màn khi mở lại app. Test: từng booster và
  hồi sinh, cubit, Hive.

- ✅ Giai đoạn 6 (busloop#7, `feat/pixel-art`): sprite pixel (`lib/game/sprites/`:
  khách, xe, khung xe bị nén, chữ số; bảng màu và ký hiệu mục 6.3), hiệu ứng
  (`lib/game/effects/`: khách nhảy lên xe, xe nén khi đón, khách sát lề nhún
  1 px, khói khi xe rời đi, badge `x/5` lắc khi chạm bị từ chối; engine ghi
  `BoardingEvent` khi bật `World.recordBoardings`), âm thanh tổng hợp bằng
  `tools/generate_sounds.py` (`assets/sounds/`: chạm, bị từ chối, đón khách 8
  cao độ theo combo, xe đầy, kẹt, thắng, booster, xu), `lib/audio/`
  (`AudioPlayersSoundEngine` chép từ Akari, `SoundPlayer`, `AppHaptics`),
  `Settings` (tốc độ, âm thanh, rung) trong `busloop_settings_v1`, nút âm
  thanh trên HUD. Test: bản đồ pixel, sự kiện đón khách, combo âm thanh,
  `Settings`.

**Đang làm (🟡)**

- 🟡 Giai đoạn 7 (busloop#8, `feat/monetization-data`): `lib/ads/` chép từ
  Akari (`AdManager`, AdMob, UMP consent; vị trí `revive`, `double_coins`,
  `level_complete`; `InterstitialPolicy` theo số màn thắng + thời gian),
  `lib/premium/` (`PlayBillingGateway` thêm mua nhiều lần, `ShopCubit`:
  `remove_ads`, `booster_pack`), thẻ cửa hàng (chạm nút xu), `lib/firebase/`
  (khởi động + Crashlytics, không lỗi khi thiếu `google-services.json`),
  `lib/analytics/` (sự kiện mục 10, `ad_impression`), `lib/remote/` (Remote
  Config ghi đè kinh tế và tần suất quảng cáo), `AppServices`. Android: ký
  bằng upload key, R8, plugin Firebase chỉ bật khi có `google-services.json`,
  App ID AdMob mẫu. Workflow `Distribute` (App Distribution, bỏ qua khi chưa
  đặt biến `FIREBASE_APP_ID`). Test: tần suất quảng cáo, cổng quảng cáo có
  thưởng, cửa hàng, Remote Config, Analytics, gói booster.

**Chưa làm (⬜)**

- ⬜ **Chơi thử trên máy thật, chốt `SimConfig`** (còn lại của giai đoạn 3,
  chủ dự án hoãn): tốc độ xe, nhịp đón, trọng lực. Cách chơi thử: mở link
  artifact bản web trên điện thoại, `flutter run --release` qua cáp USB, hoặc
  thêm workflow build APK ký debug để tải từ GitHub Actions. Đổi `SimConfig`
  xong thì chạy lại `tools/build_seeds.dart` (mục 8.5).
- ⬜ Nút bật / tắt rung (đã lưu trong `Settings`, bật sẵn): đưa vào màn cài
  đặt ở giai đoạn 8, cùng font pixel cho HUD và các thẻ.
- ⬜ **Việc của chủ dự án để bản thử chạy thật** (giai đoạn 7):
  1. 🟡 Project Firebase `pixel-bus-loop` đã tạo, app Android
     `com.chauvb.busloop` (App ID `1:218520639666:android:5733cbace0abf4e8c8d1ab`),
     `android/app/google-services.json` đã commit. Còn bật Crashlytics,
     Remote Config, App Distribution (nhóm tester). Hướng dẫn từng bước:
     [`setup_firebase.md`](setup_firebase.md).
  2. Trên GitHub: biến `FIREBASE_PROJECT_ID`, `FIREBASE_APP_ID`,
     `FIREBASE_TESTERS` hoặc `FIREBASE_TESTER_GROUPS`; secret
     `FIREBASE_SERVICE_ACCOUNT_JSON` (quyền App Distribution Admin +
     Crashlytics Admin), `ANDROID_KEYSTORE_BASE64`,
     `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`
     (upload key riêng của Bus Loop).
  3. Tạo app AdMob, 2 đơn vị (`revive_double`: có thưởng, `level_complete`:
     xen kẽ); gửi ID để thay ID mẫu trong `app_admob_ids.dart` và
     `build.gradle.kts` **trước bản store đầu tiên**.
  4. Trên Play Console (cần app đã tạo và một bản đã tải lên): sản phẩm
     `remove_ads` (một lần) và `booster_pack` (tiêu thụ được).
- ⬜ Giai đoạn 8–9 theo bảng trên. Workflow `Store build` chép ở giai đoạn 9.

## 12. Nhật ký quyết định

| Ngày | Quyết định |
|---|---|
| 2026-12-19 | Game thứ 4 của họ Pixel, thể loại hyper casual: **Pixel Bus Loop**, `com.chauvb.busloop`, Android trước, chỉ màn hình dọc. Nguồn: spec "Bus Loop 2D" của chủ dự án |
| 2026-12-19 | **Flutter + Flame** (không dùng Unity / Godot): tái sử dụng quảng cáo, IAP, Hive, CI, quy trình store của 3 game trước. Flame chỉ vẽ; mọi luật trong engine Dart thuần |
| 2026-12-19 | **Không có luật ưu tiên giữa các xe**: xe nào chạy qua trước thì đón trước. Chia khách giữa hai xe cùng màu là hệ quả chiến thuật của người chơi. Triết lý: luật đơn giản, không cần giải thích |
| 2026-12-19 | Giữ **khung nhìn giới hạn** (10–14 hàng gần lề, mép mờ dần); kẹt thì hồi sinh bằng booster / quảng cáo (cơ chế chốt sau) |
| 2026-12-19 | **Ít thao tác là mục tiêu** của dòng game này (thư giãn ngắn hạn) |
| 2026-12-19 | Giữ nút **1x / 2x** |
| 2026-12-19 | **Sức chứa xe 20** (thay 30 của spec): 30 không chia hết cho 4 nên cụm 4/8/12/16 buộc mỗi màu là bội của 60, quá lớn. Với 20: mỗi màu là bội của 20 |
| 2026-12-19 | **Cụm khách 4/8/12/16**, khối chữ nhật rộng 2–4 cột, ưu tiên nằm ngang; rải ở nhiều cột và độ sâu để xe không đầy trong một vòng. **Xe không dừng** ở cột |
| 2026-12-19 | **Phong cách pixel art**, tile 16 px, zoom theo bội số nguyên |
| 2026-12-19 | **Layout là dữ liệu**: mạng đường + vùng khách + bến mô tả bằng JSON, để mở rộng sang vòng số 8, tháp, nhiều vùng / lề / lối ra mà không sửa engine. Luật kích thước: đường rộng 2 tile, khung tối đa 14 × 18 tile |
| 2026-12-19 | **Engine tất định** (fixed-point, RNG tự viết, 60 tick / giây, giới hạn theo số bước) để mọi người chơi gặp cùng màn N và solver dùng chính engine |
| 2026-12-19 | **Mỗi màn có ít nhất một cách thắng** (không dùng booster): solver tìm thứ tự chạm bằng simulation trong tool; app lưu **seed đã kiểm** của từng màn. Màn đã phát hành đóng băng, bộ sinh có phiên bản, golden test trong CI. Bảng độ khó đóng gói trong app, không qua Remote Config |
| 2026-12-19 | Một chuỗi màn duy nhất, độ khó tăng dần đơn giản. **Màn 1 vẽ tay, bấm bừa cũng thắng**; từ màn 2 vào thẳng luồng chơi |
| 2026-12-19 | **6 màu cố định cho mọi màn** (nhiều hơn 5 chỗ trên vòng để luôn có thử thách); mỗi màu có chi tiết hình riêng cho người mù màu |
| 2026-12-19 | **Số làn chờ là núm độ khó chính**: nhiều làn dễ, ít làn khó (4 → 3 theo tiến trình, ngược spec gốc) |
| 2026-12-19 | **Xe rời vòng khi đầy hoặc khi hết khách cùng màu trên bàn**; xe trong bến của màu đã hết khách tự rời bến. Cần để booster Hốt Hàng Đáy không làm kẹt vĩnh viễn. Khi chơi bình thường luật này không bao giờ kích hoạt (tổng khách mỗi màu luôn bằng tổng chỗ). Chủ dự án chọn cách này thay vì cho khách bị hốt sang dãy ghế chờ, hoặc tính khách bị hốt như đã lên xe cùng màu |
| 2026-12-19 | **Firebase Analytics + Remote Config từ ngày đầu** (Remote Config chỉ cho quảng cáo / giá / kinh tế) |
| 2026-12-19 | Luật tất định kiểm bằng máy: `check_conventions` cấm `dart:math` (toàn bộ, không chỉ `Random`), `double` và phép chia `/` trong cả `lib/engine/`, thay vì chỉ ba thư mục `simulation/`, `generator/`, `solver/` (đơn giản hơn, layout cũng phải tất định) |
| 2026-12-19 | **Lên xe là tức thì trong engine** (cú nhảy chỉ là hình vẽ), nên điều kiện thắng / kẹt không cần "khách đang nhảy". Xe đang trên đường nhập / chờ nhập mà cùng màu với khách sát lề thì chưa tính là kẹt. Các xe xét đón theo thứ tự chạm. Chạm làn là `World.tapLane`, thư mục `commands/` để dành cho booster |
| 2026-12-19 | **Prototype vẽ cả bến xe trong Flame** (xe từ bến chạy thẳng lên đường nhập), không phải widget Flutter như mục 5; chốt lại vị trí và cách vẽ bến ở giai đoạn 5. **Font đóng gói trong app** (Nunito như Akari, chờ font pixel ở giai đoạn 6): game chơi không cần mạng nên không tải font từ Google |
| 2026-12-19 | Góp ý giao diện prototype: **bến không cho biết số xe còn lại** (xe xếp tới đáy màn hình, không `+N` / `Còn N`); **ô đón khách** sơn trên đường thay vạch lề nét đứt; xe vẽ ngắn hơn chiều dài 3 tile của engine (khoảng cách giữa xe trong engine giữ nguyên) |
| 2026-12-19 | **Badge `x/5` đặt ngay trên bến** thay vì trên HUD (chỗ người chơi nhìn trước khi chạm). **Đường nhập 4 tile** (thay 6): chỉ cần đủ minh hoạ xe từ bến đi lên, một xe chờ nhập |
| 2026-12-19 | Chủ dự án **hoãn chơi thử trên máy thật** (giai đoạn 3) để làm giai đoạn 4; ghi vào Backlog |
| 2026-12-19 | Bộ sinh phiên bản 1: **cụm xếp theo ô đôi 2 cột** (cụm rộng 2 hoặc 4 cột, không có 3 cột) nên hai cột cạnh nhau giống nhau lúc bắt đầu; chấp nhận cho MVP, xem lại khi có số liệu. Màn 31+ bắt đầu từ 18 xe (không giảm về 15 như bảng cũ) để độ khó không tụt |
| 2026-12-19 | Solver: tìm kiếm theo chiều sâu, chọn "chạm làn" hoặc "chờ", tối đa 400 nút mỗi seed; seed đầu tiên thắng được là seed của màn. Màn 1 kiểm mọi thứ tự chạm (chạm ngay khi vòng có chỗ). Tool chạy song song bằng isolate |
| 2026-12-19 | Chưa phát hành nên được chạy lại `build_seeds` và cập nhật golden; đổi `SimConfig` thì bắt buộc chạy lại |
| 2026-12-19 | **Hồi sinh = Hốt Hàng Đáy miễn phí**; lần đầu mỗi màn xem quảng cáo, sau đó 150 xu, không giới hạn. **Kinh tế có xu**: thắng +10 (quảng cáo nhân đôi), booster 100 xu, mở dần ở màn 3 / 5 / 7, tặng 2. Chủ dự án chọn theo đề xuất |
| 2026-12-19 | +1 Xe Vòng **mỗi màn 1 lần**; Hốt Hàng Đáy và +1 Xe Vòng gỡ được kẹt, Xáo Làn thì không. Lưu trữ qua một `GameStore` cho cả 3 box |
| 2026-12-19 | Booster: Hốt Hàng Đáy, +1 Xe Vòng, Xáo Làn; mỗi booster là một lệnh của engine. Cơ chế mở rộng: khách "?", khách đóng băng, xe sức chứa khác |
| 2026-12-19 | **Chi tiết hình mỗi màu là ký hiệu** (♥ ◆ ★ ✚ ☾ ▲) trên áo khách và nóc xe, không dùng mũ / tóc (chủ dự án chọn phương án B). Giữ bảng màu ảnh mẫu, chỉ chỉnh độ sáng đỏ, xanh dương, tím, cam để qua kiểm tra mù màu |
| 2026-12-19 | Hiệu ứng chỉ là hình vẽ, không đổi luật: engine ghi sự kiện đón khách khi được bật (solver không bật). Xe nén là **một khung sprite riêng** (rộng hơn 2 px, ngắn hơn 2 px), không co giãn ảnh. Số ghế trống vẽ bằng chữ số pixel thay chữ Nunito |
| 2026-12-20 | **Project Firebase riêng** cho Bus Loop (chủ dự án chọn): ba game trước dùng chung `chess-app-chauvb` nhưng chỉ cho Crashlytics và App Distribution; Bus Loop dùng thêm Analytics và Remote Config, vốn gắn với cả project |
| 2026-12-20 | Quảng cáo xen kẽ **từ màn 4, 2 màn thắng một lần, cách nhau ≥ 60 giây** (đề xuất ban đầu, chỉnh qua Remote Config). Gói `booster_pack` = 3 mỗi loại + 300 xu. Mở cửa hàng bằng nút xu trên HUD tới khi có màn hình chính (giai đoạn 8) |
| 2026-12-20 | Bản thử dùng **ID AdMob mẫu của Google** tới khi có app AdMob; plugin Firebase chỉ bật khi có `google-services.json`, workflow `Distribute` bỏ qua khi chưa có biến `FIREBASE_APP_ID`, để mọi PR vẫn xanh trong lúc chờ cấu hình |
| 2026-12-20 | **Kotlin Gradle plugin 2.3.21** (Akari, Tents, Nonogram vẫn 2.2.20): `firebase_analytics` kéo `play-services-measurement` 24.0.0 build bằng Kotlin 2.4, Kotlin 2.2 không đọc được metadata nên lần `Distribute` đầu tiên lỗi `compileReleaseKotlin`. Kotlin 2.3 cũng báo lỗi cú pháp cũ `kotlinOptions { jvmTarget }`, nên `android/app/build.gradle.kts` chuyển sang `kotlin { compilerOptions }` |
| 2026-12-19 | Âm thanh **tự tổng hợp bằng numpy** như Akari (không dùng mẫu của bên thứ ba); tiếng đón khách lên dần 8 nốt ngũ cung khi khách lên liên tiếp. Nút âm thanh trên HUD; nút rung và font pixel cho HUD để giai đoạn 8 |

## 13. Còn cần chốt

| Mục | Cần trước giai đoạn | Ghi chú |
|---|---|---|
| Tốc độ xe, gia tốc trọng lực, nhịp đón chính xác | 3 | Chốt bằng prototype; giá trị trong file này là mục tiêu ban đầu |
| Màn Boss: có không, bao lâu một lần | 4 | |
| Phụ đề tên app trên store, kiểm tra nhãn hiệu | 9 | Tránh tên gần các game bus đang có trên store |
