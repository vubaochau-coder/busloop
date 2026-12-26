# Rumbus – Kim chỉ nam phát triển

> Tài liệu gốc của dự án. Mọi quyết định về quy trình, kiến trúc, luật chơi,
> bố cục, bộ sinh màn chơi, độ khó và lộ trình đều ghi ở đây trước khi code.
> Muốn đổi một quyết định thì sửa file này trước (và ghi vào
> [Nhật ký quyết định](#12-nhật-ký-quyết-định)), rồi mới sửa code.
>
> Áp dụng cho mọi người và mọi công cụ AI làm việc trên repo này.

Trạng thái: **đổi lối chơi sang "bãi xe kẹt"** (2026-12-20). Lối chơi
cũ (xe chạy vòng quanh vùng khách) đã làm tới giai đoạn 7 nhưng chơi thử
không hấp dẫn. Phần dùng lại được: kiếm tiền, Firebase, lưu trữ, âm thanh,
sprite. Engine và phần vẽ màn chơi làm lại ở giai đoạn 8–10. Việc nào xong /
còn lại xem ngay ở [Backlog](#backlog) (mục 11), không cần đọc mã nguồn.

Ký hiệu trạng thái dùng trong file: ✅ đã xong và đã merge vào `main` ·
🟡 làm một phần / chưa kiểm trên máy thật · ⬜ chưa làm · ⛔ quyết định không làm.

Nguồn gốc:
- Lối chơi cũ: spec "Bus Loop 2D" của chủ dự án
  ([`bus_loop_spec.md`](bus_loop_spec.md)), nay **chỉ còn giá trị lịch sử**.
- Lối chơi mới: chốt sau khi chủ dự án chơi bản thử web "Bãi xe kẹt" và
  góp ý hai lượt (2026-12-20). Mã bản thử không nằm trong repo.

Chỗ nào file này khác spec thì **file này đúng**.

---

## 1. Mục tiêu

- Tên app: **Rumbus** (đổi từ Pixel Bus Loop ngày 2026-12-23: "rumpus" là
  náo loạn + "bus", tránh cụm "Bus Loop" đang có đơn nhãn hiệu và nhiều
  game trùng). Tên trên store: **Rumbus: Color Bus Sort**; tên dưới icon:
  **Rumbus**.
- Package / bundle ID: **`com.chauvb.rumbus`** (trước 2026-12-23 là
  `com.chauvb.busloop`, chưa từng lên store). **Không đổi được** sau khi
  lên store, kể cả khi đổi tên hiển thị.
- Thể loại: **hyper casual / hybrid casual puzzle**, giải đố **theo lượt**:
  chạm một xe là một nước đi. Xe chạy, khách nhảy lên xe chỉ là hoạt cảnh,
  luật không phụ thuộc thời gian.
- Nền tảng: **Android trước**, chỉ màn hình dọc. iOS và web để sau (engine
  Dart thuần không chặn việc này).
- **Chơi được khi không có mạng**: màn chơi dựng lại trên máy từ seed, tiến
  độ lưu trên máy, không cần tài khoản.

### Tóm tắt lối chơi

Trên cùng là **vùng khách** gồm nhiều cột khách nhiều màu. Ở giữa màn hình
là **trạm đón** có vài **chỗ đỗ**. Phía dưới là **bãi xe**, nơi các xe buýt
đậu chen nhau, mỗi xe quay đầu một hướng. Chạm một xe: nếu đường trước mũi
xe tới mép bãi còn trống thì xe chạy ra trạm và đỗ vào một chỗ trống. Bị chắn
thì xe đứng yên. Khách sát lề cùng màu lên xe đó, xe đầy thì rời trạm và trả
lại chỗ. Thắng khi chở hết khách. Thua (**kẹt**) khi mọi chỗ đỗ đều có xe mà
không xe nào đón được khách đang đứng sát lề.

### Triết lý thiết kế (kim chỉ nam cho mọi quyết định sau này)

Rút ra từ lần chơi thử lối chơi cũ: người chơi không thấy tác động của quyết
định, phải ngồi chờ, thắng mà không biết vì sao.

1. **Mỗi lần chạm là một nước đi, kết quả thấy ngay.** Xe bị chắn thì phản
   hồi trong khoảng 0,1 giây (rung, xe chắn nháy đỏ). Xe đi được thì rời bãi
   ngay; người chơi chạm tiếp được mà không cần chờ xe trước tới trạm.
2. **Thông tin quan trọng luôn nhìn thấy.** Thấy toàn bộ bãi xe, thấy xe nào
   chắn xe nào, thấy các hàng khách gần lề. Người chơi lên kế hoạch được.
3. **Theo lượt, không đếm giờ.** Không ai thua vì tay chậm. Thua chỉ vì chọn
   sai thứ tự.
4. **Luật đơn giản, nhìn là hiểu.** Xe chỉ chạy thẳng theo mũi xe. Chỉ khách
   sát lề lên xe được. Xe đầy thì đi.
5. **Thua phải biết vì sao.** Trạm sắp đầy thì có cảnh báo (viền cam, đỏ).
   Thẻ kẹt nói rõ nguyên nhân. Có hồi sinh và booster để gỡ.
6. **Thắng phải đã.** Xe đầy rời trạm kèm hiệu ứng, nhiều xe đầy liên tiếp
   thì có combo. Bàn trống dần thấy rõ.
7. **Không rề rà.** Màn 1 bấm bừa cũng thắng, từ màn 2 vào thẳng luồng chơi.
   Một màn khoảng 1–3 phút.
8. **Mỗi màn luôn có ít nhất một cách thắng** khi không dùng booster (mục 8).
9. **Pixel art** đồng bộ họ Pixel (mục 6).

## 2. Quy trình, Git & quy ước code

### Nhánh
- **Tên nhánh không được chứa tên AI**: không dùng `claude`, `anthropic`,
  `copilot`, `chatgpt`, `gpt`, `openai`, `gemini`, `bard`, `cursor`, `codex`,
  `devin`... (không phân biệt hoa thường). Đặt tên theo nội dung thay đổi:
  `feat/...`, `fix/...`, `chore/...`, `ci/...`, `docs/...`, `test/...`.
  Có workflow `Branch name` chặn pull request từ nhánh vi phạm (chép từ
  Akari), chỉ chạy khi mở / mở lại pull request.
- Chỉ có một nhánh lâu dài là `main`. Nhánh phụ tạo từ `main` và mở pull
  request vào `main`. Bản thử đẩy lên Firebase App Distribution bằng workflow
  `Distribute` chạy tay (không tự chạy sau mỗi lần merge; APK chỉ có arm64); bản store build từ `main` bằng workflow
  `Store build` chạy tay (số build tự tính, ra file `.aab` đã ký, gắn tag
  `v<version>+<build>`, lưu `.aab` thành artifact của lần chạy; chọn kênh
  thì đẩy luôn lên Google Play).
- Nhánh phụ được xoá sau khi pull request được merge.
- Riêng giai đoạn 0 (file này, `CLAUDE.md`, `README.md`) đẩy thẳng lên `main`
  vì repo còn trống. Từ giai đoạn 1 trở đi luôn qua pull request.
- Nhánh khởi tạo dự án: `chore/project-setup`.

### Commit & tài liệu
- Commit message ngắn gọn theo Conventional Commits, **tiếng Anh**. Loại:
  `feat`, `fix`, `refactor`, `docs`, `chore`, `test`, `ci`, `perf`; có thể
  kèm phạm vi: `feat(engine): …`, `fix(boarding): …`.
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
- **Phát hành công khai phải là `1.x.x`** (chủ dự án yêu cầu): các bản `0.x.x`
  chỉ để thử nội bộ / thử kín. Trước bản đầu tiên lên kênh công khai (production)
  của Play, nâng `version:` lên `1.0.0` (đây là lần nâng major chủ dự án đã
  duyệt); từ đó mọi bản công khai đều là `1.x.x` trở lên.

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
- Lượt push vào `main` sau khi merge **bỏ qua job kiểm tra** nếu cây file trên
  `main` trùng cây đã qua CI của PR (artifact `ci-passed-<tree>`, job `gate`
  vài giây). Chỉ chạy đầy đủ khi `main` khác thật (hai PR merge sát nhau) hoặc
  khi `pubspec.lock` / `.fvmrc` đổi (làm mới cache của `main`).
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
- `lib/game/` (Flame) **chỉ đọc** trạng thái và sự kiện của engine để vẽ /
  phát hoạt cảnh, và chuyển thao tác của người chơi thành lệnh cho engine.
  Không có luật chơi nào nằm trong `lib/game/`.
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
| Độ dài xe (2 hoặc 3 tile) | `length` | `size`, `span` |
| Hướng đầu xe | `heading` (enum `Heading`) | `direction`, `facing`, `orientation` |
| Bãi xe | `lot` | `parking`, `garage`, `grid`, `board` |
| Xe chắn đường | `blocker` | `obstacle`, `blocking` |
| Trạm đón | `station` | `stop`, `depot` |
| Chỗ đỗ ở trạm | `bay` | `slot`, `spot` |
| Thứ tự xe tới trạm | `arrival` | `order`, `index` |
| Khách | `passenger` | `customer`, `rider`, `person`, `people` |
| Màu khách / xe | `color` (enum `BusColor`) | `type`, `kind` (dành cho loại khách) |
| Loại khách (thường, "?"…) | `passenger.kind` | `type`, `variant` |
| Cột khách | `column` | `stack`, `queue`, `pile` |
| Vùng khách đứng (nhóm cột) | `zone` | `area`, `plaza`, `square` |
| Ô lề, nơi khách lên xe | `curb` | `bottom`, `front`, `edge` |
| Đường xe chạy (chỉ hình vẽ) | `road` | `path`, `track`, `street` |
| Lời giải mẫu của bộ sinh | `solution` | `answer`, `path` |
| Kẹt (thua) | `jam` | `deadlock`, `stuck`, `lose` |
| Công cụ hỗ trợ | `booster` | `powerup`, `item`, `tool` |
| Hồi sinh sau khi kẹt | `revive` | `continue`, `rescue` |
| Bố cục màn (bãi, cột, chỗ đỗ) | `layout` | `map` (trùng kiểu `Map` của Dart), `template` |
| Màn chơi (dữ liệu đã dựng) | `level` | `stage`, `puzzle` |
| Số thứ tự màn | `levelNumber` | `index`, `stage` |
| Độ khó | `difficulty` | |
| Seed sinh màn | `seed` | |

Từ của lối chơi cũ (`loop`, `entry`, `exit`, `depot`, `lane`, `segment`,
`cluster`, `tick`) chỉ còn trong code sẽ xoá ở giai đoạn 10; code mới không
dùng.

**5. Kiểm tra chất lượng bắt buộc (quality gates)**
- Mọi luật chơi (xe bị chắn, trạm đầy, vào chỗ đỗ, đón khách theo hàng,
  trọng lực cột, xe đầy rời đi, kẹt, thắng) và **từng booster** bắt buộc có
  unit test.
- Golden test bộ sinh màn (mục 8.5).
- Trước khi push: `dart format` không đổi gì, `flutter analyze` sạch
  (**0 issue**), `tools/check_conventions.dart` pass, `flutter test` pass,
  kiểm tra ghi chú phát hành pass.

## 3. Kiến trúc & thư viện

### 3.1. Thư viện

Giữ giống Akari / Tents, chỉ thêm thư viện khi giai đoạn dùng tới.

| Việc | Thư viện / cách làm | Trạng thái |
|---|---|---|
| Vẽ màn chơi và hoạt cảnh | **`flame`**. Chỉ dùng phần vẽ (component, sprite, camera). **Không dùng** physics của Flame / `forge2d`. Đường xe chạy, khách nhảy chỉ là hoạt cảnh tính trong `lib/game/` | ✅ (vẽ lối chơi cũ, làm lại ở giai đoạn 10) |
| State app (menu, HUD, tiến độ) | `flutter_bloc`, `equatable` | ✅ |
| Lưu trữ | `hive_flutter`, chia box theo nhóm dữ liệu (mục 3.3), giá trị là chuỗi JSON có `"v"` | ✅ |
| Đa ngôn ngữ | `gen-l10n`, **15 ngôn ngữ như họ Pixel** | ✅ (giai đoạn 11a) |
| Giao diện ngoài màn chơi | HUD, thanh booster, màn hình chính, cài đặt là widget Flutter, mọi chữ dùng Nunito | ✅ |
| Âm thanh | `audioplayers` (chép từ Akari, kênh `USAGE_GAME`); bỏ rung ngày 2026-12-23 | ✅ |
| Quảng cáo | `google_mobile_ads` (chép `lib/ads/` từ Akari) | ✅ |
| Mua trong app | `in_app_purchase` (chép `lib/premium/` từ Akari) | ✅ |
| Báo cáo sự cố | `firebase_core` + `firebase_crashlytics` | ✅ |
| Thông báo cập nhật | `in_app_update` 4.2.x (Play In-App Updates; bản 5.x cần Flutter 3.44), chỉ Android, mục 10 | 🟡 chưa thử qua Play |
| **Phân tích & cấu hình từ xa** | **`firebase_analytics` + `firebase_remote_config` ngay từ đầu** (mới so với Akari), xem mục 10 | ✅ |
| Lint | `flutter_lints` + `unawaited_futures` (như Tents) | ✅ |

### 3.2. Cấu trúc thư mục (sau giai đoạn 10)

```
lib/
  main.dart
  core/                 theme, màu, l10n_ext
  audio/                Âm thanh (audioplayers), SoundPlayer (combo), nhạc nền
  engine/               ★ Lõi game – Dart thuần, KHÔNG import Flutter / Flame
    math/               Bộ sinh số ngẫu nhiên tự viết (mục 3.4)
    model/              BusColor, Heading, Bus, Lot, Column, Zone, Bay, Station
    level/              LevelSpec (bãi, cột khách, số chỗ đỗ), mã hoá JSON,
                        mã băm, danh sách seed, nguồn màn
    rules/              Board (trạng thái màn + tapBus), BlockerFinder, Boarding,
                        Outcome; mỗi luật một class
    commands/           Booster và hồi sinh (mục 4.7)
    generator/          Bảng tham số theo số màn, xếp xe vào bãi, tô màu, sinh lời
                        giải mẫu, dựng cột khách, LevelGenerator (phiên bản)
    difficulty/         Chơi lại lời giải mẫu, chấm độ khó bằng chơi ngẫu nhiên,
                        kiểm mọi thứ tự (màn 1), SeedFinder
  game/                 Flame: LotGame (chạm → engine → cảnh), LotComponent (vẽ, chạm)
    layout/             SceneLayout: vị trí vùng khách, trạm, đường, bãi theo màn hình
    motion/             Đường xe chạy (bãi → đường vòng → chỗ đỗ, lùi ra, chạy đi),
                        cẩu, easing
    scene/              LotScene: phát lại sự kiện theo thời gian (xe, khách nhảy,
                        cột tụt), hiệu ứng (rung, nháy đỏ, chữ ĐẦY / COMBO, hạt)
    painters/           Vẽ nền, khách, xe, hiệu ứng (chỉ vẽ)
    sprites/            Bản đồ pixel (khách, xe 1×2 / 1×3) + nướng thành ảnh
  screens/              home, play (HUD + GameWidget + booster), win, jam, settings
  widgets/              nút và bảng pixel dùng chung (mục 6.2)
  ads/ premium/ data/ analytics/ remote/ firebase/ l10n/
assets/
  levels/               seeds.json (seed đã kiểm của từng màn) + màn vẽ tay
  sounds/ fonts/         Nunito (mọi chữ), kèm giấy phép OFL
  branding/             Logo (sinh bằng tools/generate_icons.py)
tools/
  generate_icons.py     Icon, splash, logo (Pillow)
  build_seeds.dart      Sinh + kiểm tra + chấm độ khó, ghi assets/levels/seeds.json
  check_conventions.dart
test/
docs/
```

Code, màn và test của lối chơi cũ đã xoá ở giai đoạn 10 (busloop#15).

### 3.3. Hive box

Tiền tố `busloop_`, mỗi nhóm dữ liệu một box, hậu tố `_vN` là phiên bản cấu
trúc. Quy tắc như Akari: tên box là hằng số ở một chỗ, **không đổi tên sau khi
phát hành**, đổi cấu trúc thì migrate trong cùng box, mọi giá trị JSON có
trường `"v"`.

| Box | Nội dung (dự kiến) |
|---|---|
| `busloop_settings_v1` | Hiệu ứng âm thanh và mức (`sound`, `soundVolume`), nhạc nền và mức (`music`, `musicVolume`), ngôn ngữ (thiếu trường mới thì lấy mặc định; trường `haptics` của bản có rung bị bỏ qua; trường tốc độ 1x / 2x của lối chơi cũ bỏ ở giai đoạn 10, vẫn đọc được dữ liệu cũ) |
| `busloop_progress_v1` | Màn hiện tại, số màn đã thắng, số lần kẹt / hồi sinh tổng |
| `busloop_unfinished_v1` | Màn đang chơi dở, **mỗi màn một khoá** là số màn (màn chính và từng ngày thử thách riêng), xem "Màn đang chơi dở" bên dưới |
| `busloop_inventory_v1` | Xu, số lượng từng booster, booster đã nhận quà mở khoá (booster của lối chơi cũ bị bỏ qua khi đọc; quà mở khoá booster mới tặng lại), `received`: số hàng Play đã cộng theo nguồn (`booster_pack`, `premium_coins`), tuần mua ưu đãi (`weekly_pack`) và ngày nhận quà (`daily_reward`) gần nhất, ngày thử thách đã giải của từng tháng (`daily_challenge_<yyyymm>`, dãy bit) (save cũ không có thì là 0) |
| `busloop_premium_v1` | Gói không quảng cáo; bộ đếm chỉ tăng những gì Play đã giao: `packsBought` (gói booster), `premiumCoinGifts` (lần được 500 xu Premium); `deliveredTokens`: mã 20 giao dịch Play gần nhất đã đếm. Save cũ (`unclaimedPacks`, `coinsDue`) đọc thành bộ đếm, nên đúng phần còn nợ vẫn được cộng |
| `busloop_daily_v1` | Quà hằng ngày: ngày lịch của lần nhận gần nhất, số lần đã nhận |
| `busloop_shop_v1` | Cửa hàng xu: tuần mua ưu đãi tuần gần nhất |
| `busloop_cosmetics_v1` | Không dùng (2026-12-25): skin đã mua nằm trong `received` của `busloop_inventory_v1` (cùng lần lưu với xu), skin đang dùng nằm trong `busSkin` / `passengerSkin` của `busloop_settings_v1` |
| `busloop_update_v1` | Lần cuối người chơi từ chối bản cập nhật: số build và hạn không hỏi lại (`lib/update/`, ngoài `GameStore`) |

Mỗi box lưu **một** chuỗi JSON dưới khoá `data` (ví dụ `{"v":1,"levelNumber":12,
"levelsWon":11,"jams":3,"revives":1}`). Đọc lỗi thì coi như người chơi mới.
(Riêng `busloop_unfinished_v1`: mỗi số màn một khoá, đọc lỗi thì màn đó chơi từ đầu.)
Code đọc / ghi qua một interface `GameStore` (Hive trong app, bộ nhớ trong
test), gọn hơn Akari (mỗi box một store) vì dữ liệu còn ít.

**Màn đang chơi dở** (chủ dự án yêu cầu 2026-12-25). Thoát giữa màn (bấm
back, tắt app, máy tắt app) rồi vào lại thì chơi tiếp đúng chỗ đó:

- **Lưu sau mỗi thay đổi của bãi** (chạm xe, booster, mở chỗ, hồi sinh),
  ngay khi engine xử lý xong, không đợi hoạt cảnh hay sự kiện vòng đời app;
  nên app bị tắt đột ngột cũng không mất. Vào lại thì hoạt cảnh dang dở
  coi như đã xong.
- **Lưu trạng thái, không lưu chuỗi nước đi** (`BoardCodec`): bãi (xe "?",
  khoá, barie), cột khách kèm chìa / thẻ, trạm, số lần xáo màu. Kèm màn gốc
  (`LevelSpec`) để chơi lại. Nhờ vậy cập nhật app đổi luật hay bộ sinh màn
  thì ván cũ vẫn mở được, và thử thách mở lại không phải dò seed.
- Lưu thêm: đã dùng hồi sinh bằng quảng cáo chưa, đang ở bảng kẹt chưa (để
  không đếm lần kẹt hai lần), số lần chạm và số giây cho analytics. Vào lại
  không gửi thêm `level_start`.
- Thoát lúc xe cuối đang chạy (engine đã thắng / kẹt) thì vào lại hiện bảng
  thắng / kẹt.
- **Xoá bản lưu** khi thắng hoặc bấm chơi lại. Màn chính chỉ giữ màn hiện
  tại; thử thách giữ từng ngày của tháng (hôm qua dở thì chơi bù vẫn tiếp
  được), sang tháng thì xoá khi mở thử thách.
- Mua Premium trong lúc màn còn dở thì vào lại chỗ VIP mở luôn.

**Xu và booster chỉ đổi qua `Wallet`** (`lib/economy/wallet.dart`, một ví
cho cả app, giữ trong `AppServices`). Ví là chỗ duy nhất đọc / ghi
`busloop_inventory_v1` (qua interface hẹp `InventoryStore`; trong `lib/`,
ngoài ví và `lib/data/` mà gọi `saveInventory` thì `check_conventions` báo
lỗi). API công khai:

- `inventory` (số hiện tại), `changes` (stream mỗi lần lưu), `load()`.
- `apply(WalletChange)`: cộng / trừ xu, booster, đánh dấu quà mở khoá; trừ
  quá số đang có thì từ chối, không đổi gì (`null`).
- `update(decide, afterSave)`: `decide` chọn thay đổi dựa trên
  kho **tại lượt của mình** (ví dụ còn booster thì dùng, hết thì trả xu);
  cái gì không được tách rời khỏi xu thì nằm trong `received` (cùng một lần
  ghi: gói Play đã cộng, tuần đã mua ưu đãi, ngày đã nhận quà); `afterSave`
  chỉ chép lại sang box khác, mất cũng tự bù từ `received`.

Mọi yêu cầu xếp hàng, chạy **lần lượt** theo thứ tự gọi: yêu cầu sau thấy
kho đúng như yêu cầu trước để lại, kiểm tra rồi mới lưu. Vì vậy hai yêu cầu
cùng lúc (dùng booster đúng lúc gói Play về, chạm đúp nút nhận quà) không
ghi đè nhau, không tiêu cùng một số xu hai lần, không nhận quà hai lần. Màn
chơi, cửa hàng, màn hình chính chỉ gửi yêu cầu và vẽ lại theo `changes`,
không giữ bản kho riêng để ghi.

**Hàng Play giao: cộng đúng một lần** (chủ dự án hỏi 2026-12-24). Hai bộ
đếm chỉ tăng: `ShopCubit` đếm cái Play đã giao (`busloop_premium_v1`), ví
đếm cái đã cộng (`Inventory.received`, nằm cùng xu trong
`busloop_inventory_v1`). Phần còn nợ = đã giao − đã cộng, tính trong lượt
của ví (`ShopRewards.due`), và xu, booster cùng số "đã cộng" mới được lưu
trong **một lần ghi**. Tắt app ở bất kỳ đâu: chưa ghi thì lần sau cộng
lại, đã ghi thì lần sau thấy hết nợ; không mất, không cộng đôi. Ví không
cần biết Play: nó chỉ lưu `received` như một phần của `WalletChange`.

**Lưu trước, đóng đơn sau.** Play còn giữ một giao dịch cho tới khi app gọi
`PurchaseGateway.finish` (consume gói booster, acknowledge Premium), và
`ShopCubit` chỉ gọi khi giao dịch đã được đếm và lưu kèm mã (`purchaseToken`).
Không dùng `autoConsume` của `in_app_purchase` (plugin đóng đơn trước khi app
kịp lưu, app tắt lúc đó thì mất gói đã trả tiền). Mỗi lần mở app hoặc mở cửa
hàng, `refresh` hỏi Play các giao dịch đang giữ: chưa đếm thì đếm, đếm rồi
thì chỉ đóng lại.

### 3.4. Tất định (bắt buộc)

Cùng một `(levelNumber, phiên bản bộ sinh)` phải ra **đúng một màn giống hệt
nhau trên mọi máy**, và cùng một chuỗi chạm phải ra cùng một kết quả. Điều
này cần cho phân tích dữ liệu (mọi người chơi cùng một màn N), cho kiểm tra
cách thắng trên máy dev đúng với game thật, và cho test.

1. **Bộ sinh số ngẫu nhiên tự viết** trong `lib/engine/math/` (SplitMix32
   hiện có, chỉ phép tính số nguyên 32-bit có mặt nạ, chạy đúng cả trên Dart
   VM lẫn web). **Cấm import `dart:math`** trong toàn bộ `lib/engine/`.
2. **Engine chỉ dùng số nguyên**: vị trí xe là toạ độ tile, cột khách là
   số thứ tự. **Cấm `double` và phép chia `/`** (dùng `~/`) trong toàn bộ
   `lib/engine/`.
3. **Engine không có thời gian.** Mỗi lần chạm xe là một lệnh; engine xử lý
   xong toàn bộ hệ quả (xe ra trạm, khách lên xe, xe đầy rời đi, kẹt / thắng)
   ngay trong lệnh đó và trả về **danh sách sự kiện** theo đúng thứ tự xảy
   ra. `lib/game/` phát lại các sự kiện thành hoạt cảnh. Hoạt cảnh nhanh hay
   chậm không đổi kết quả.
4. **Duyệt dữ liệu theo thứ tự cố định**: `List`, hoặc `Map` giữ thứ tự chèn;
   không duyệt `Set` / `HashMap` khi kết quả phụ thuộc thứ tự.
5. **Màn đã phát hành thì đóng băng**: xem mục 8.5.

`tools/check_conventions.dart` chặn `dart:math`, `double`, `.toDouble()` và
`/` trong `lib/engine/` (bỏ qua comment và chuỗi). Test trong `test/` không bị
giới hạn. Phần hoạt cảnh trong `lib/game/` được dùng `double`.

## 4. Luật chơi

### 4.1. Thành phần

- **Bãi xe (`lot`)**: lưới `w × h` tile (lớn nhất 11 × 11). Mỗi ô trống hoặc
  thuộc đúng một xe.
- **Xe (`bus`)**: nằm thẳng hàng theo trục ngang hoặc dọc, dài **2 hoặc 3
  tile** (`length`), một màu, **sức chứa = 2 × độ dài** (`capacity` 4 hoặc 6).
  **Hướng đầu xe (`heading`)**: lên / phải / xuống / trái, luôn dọc theo trục
  của xe. Hình vẽ cho thấy hướng bằng kính lái và đèn pha.
- **Vùng khách (`zone`)**: `C` **cột (`column`)** rộng 1 tile, lớn nhất 12
  cột. Mỗi cột có **ô lề (`curb`)** ở đáy, nhìn ra trạm. Khách trong cột xếp
  dọc, **chỉ khách ở ô lề lên xe được**. Khách rời lề thì cả cột tụt xuống
  một bậc (trọng lực).
- **Trạm đón (`station`)**: nằm giữa vùng khách và bãi xe, có `B` **chỗ đỗ
  (`bay`)** xếp ngang ở giữa (mọi màn 4; mở thêm tối đa 2 chỗ khoá bằng
  chạm chỗ khoá / hồi sinh, cộng 1 chỗ VIP cho người có gói Premium, tối
  đa 7; mục 4.10). Xe đỗ ở chỗ nào **không ảnh hưởng** ai lên xe
  (mục 4.3).
- **Khách (`passenger`)**: một màu, `kind` mặc định là khách thường.
- **6 màu cố định** (mục 6.2). Màn đầu dùng ít màu, tăng dần tới đủ 6 (mục 9).
- **Luật số lượng**: tổng khách mỗi màu **bằng** tổng sức chứa các xe màu đó.

### 4.2. Chạm xe

Chỉ xe trong bãi chạm được. Khi người chơi chạm một xe:

1. **Bị chắn**: đi từ ô trước mũi xe theo hướng đầu xe tới mép bãi, gặp ô có
   xe khác thì xe đó là **xe chắn (`blocker`)** đầu tiên. Xe không đi; hoạt
   cảnh xe rung về phía trước, xe chắn nháy đỏ. Không tính là một nước đi.
2. **Trạm đầy**: không chỗ đỗ nào trống. Xe không đi; trạm nháy đỏ kèm chữ
   "Trạm đầy" hiện **ngay trên xe vừa chạm trong bãi** (chỗ mắt người chơi
   đang nhìn; trước 2026-12-22 hiện ở vùng khách, không ai thấy). Không tính là một nước đi.
   **Đường đầy** (chủ dự án chốt 2026-12-23; thay luật "trạm trên màn hình
   cũng tính" của 11d-5): engine trả chỗ ngay khi xe đầy, nên chạm vẫn được
   nhận dù trên màn hình mọi khung còn xe. Xe đã chạm mà chưa có khung trên
   màn hình thì **chờ ngoài đường**, tối đa **bằng số khung đang mở** (4
   khung thì 4 xe chờ). Đủ số đó thì chạm bị từ chối ngay như trạm đầy
   (trạm nháy đỏ, chữ "Đường đầy" trên xe vừa chạm; Cẩu Xe cũng vậy, không
   trừ booster). Không đổi kết quả màn: các chạm vẫn đi vào engine đúng thứ
   tự.
3. **Đi được**: xe rời bãi ngay (ô của nó trống ngay cho các xe khác), đỗ vào
   **chỗ đỗ trống có số nhỏ nhất** (trái sang phải), nhận **số thứ tự tới
   trạm (`arrival`)** tăng dần. Sau đó engine chạy đón khách (4.3) và kiểm
   tra kết quả (4.4).

Xe chỉ chạy thẳng theo hướng đầu xe, không lùi, không rẽ trong bãi. Mọi
ô bên ngoài bãi là đường; ra khỏi bãi rồi thì xe luôn tới được trạm.

### 4.3. Đón khách

- **Quét từng hàng, từ trái sang phải** (chủ dự án chốt 2026-12-21): mỗi
  lượt quét đi qua các cột từ trái sang phải; khách ở ô lề của mỗi cột (mỗi
  cột tối đa **một** khách mỗi lượt) lên **xe cùng màu tới trạm sớm nhất**
  còn ghế. Cột đó tụt xuống một bậc. Hết lượt thì quét lượt sau (tức hàng
  kế tiếp), tới khi một lượt không ai lên được.
- Ví dụ: xe đỏ còn 2 ghế, cột 1 có 2 khách đỏ ở đầu, cột 2 có 1 khách đỏ ở
  đầu: lên khách đầu cột 1, rồi khách đầu cột 2; khách thứ hai của cột 1
  chờ lượt sau.
- Xe **đầy** thì rời trạm ngay, chỗ đỗ trống ngay.
- **Vị trí chỗ đỗ không bao giờ ảnh hưởng ai lên xe** (bỏ "cột neo" từ
  2026-12-21: luật cũ lấy khách ở cột gần chỗ đỗ nhất, người chơi khó đoán).
  Chỉ thứ tự tới trạm quyết định khi có nhiều xe cùng màu.
- Một lần chạm có thể làm nhiều xe đầy liên tiếp: hoạt cảnh tính **combo**.

### 4.4. Thắng / kẹt

- **Thắng**: không còn khách nào. Khi đó mọi xe đã đầy và rời đi, bãi trống
  (do luật số lượng).
- **Kẹt (`jam`)**: sau khi đón khách xong, **mọi chỗ đỗ đều có xe** và
  **không xe nào ở trạm cùng màu với khách ở ô lề nào**. Kiểm tra ngay, không
  có thời gian chờ.
- Còn chỗ đỗ trống thì không bao giờ kẹt: luôn có ít nhất một xe trong bãi
  đi được (mục 8.1). Từ khi có khoá và barie thì không còn đúng; luật kẹt
  mở rộng ở mục 4.12.
- Kẹt thì hiện bảng: hồi sinh, dùng booster ở thanh dưới, hoặc chơi lại. Bảng
  nói rõ: "Trạm đầy, không xe nào đón được khách đang đứng sát lề".

### 4.5. Cảnh báo

- Trạm còn **1 chỗ trống**: viền trạm màu cam.
- Trạm **đầy** (dù chưa kẹt): viền trạm nháy đỏ.
- Mục đích: người chơi thấy nguy hiểm tới gần trước khi thua (triết lý 5).

### 4.6. Hồi sinh

- **Hồi sinh = mở 1 chỗ khoá** cho tới hết màn (như chạm chỗ khoá, mục
  4.10), gỡ kẹt ngay vì có chỗ cho xe tiếp theo. Tính vào 2 chỗ khoá của
  màn; đã mở hết chỗ khoá mà vẫn kẹt thì chỉ còn chơi lại (Cẩu Xe cần chỗ
  đỗ trống, Xáo Màu không đổi xe ở trạm).
- Lần hồi sinh **đầu tiên của mỗi lượt chơi màn là xem quảng cáo**, các lần
  sau trả **150 xu**. Chơi lại màn thì được lại lượt quảng cáo.

### 4.7. Booster

Mỗi booster là một **lệnh** (`command`) tác động lên trạng thái engine, tất
định, trả về sự kiện như lệnh chạm, có unit test.

| Booster | Tác dụng | Mở ở màn |
|---|---|---|
| 🏗️ **Cẩu Xe** | Chọn một xe bất kỳ trong bãi, cẩu thẳng ra trạm, bỏ qua xe chắn. Cần một chỗ đỗ trống | 3 |
| 🔀 **Xáo Màu** | Đổi màu các xe **trong bãi** với nhau, chỉ giữa các xe cùng độ dài (để tổng sức chứa mỗi màu không đổi). Dùng bộ sinh số của màn với seed `(seed màn, số lần đã xáo)` nên vẫn tất định | 7 |

- Booster dùng được cả khi đang kẹt. Khi kẹt, Cẩu Xe không dùng được (không
  còn chỗ đỗ); chạm chỗ khoá thì gỡ kẹt ngay.
- **Bỏ booster +1 Chỗ Đỗ** (2026-12-21): thêm chỗ đỗ giờ là chạm chỗ khoá
  trên trạm (mục 4.10). +1 Chỗ Đỗ còn trong kho của bản thử bị bỏ (chưa
  phát hành).
- Xáo Màu có thể làm màn không còn cách thắng; người chơi vẫn còn hồi sinh
  và các booster khác. Chấp nhận, như booster ở các game cùng thể loại.
- Kinh tế booster và hồi sinh: mục 10.

### 4.8. Hoạt cảnh (chỉ là hình, không đổi luật)

- **Đường ngắn nhất tới lối ra (chủ dự án chốt 2026-12-22; trước là một
  chiều T → R → B → L → Đ của 11d-4)**: gọi bãi là P, bốn cạnh đường quanh
  bãi là T (trên), R (phải), B (dưới), L (trái), đường dưới trạm là Đ, các
  khung 1–7 từ trái sang. Lối ra duy nhất là đầu làn L. Xe đi đường ngắn
  nhất từ cạnh nó ra khỏi bãi: ra **L** thì chạy thẳng lên L; ra **B** thì
  rẽ trái trên B rồi lên L; ra **T** thì rẽ trái trên T tới góc T–L rồi
  thẳng ra Đ; ra **R** thì lên R, rẽ trái chạy hết T rồi ra Đ. **Khung 1
  thẳng hàng với L**: xe lên hết L chạy thẳng vào khung 1; khung khác thì
  rẽ sang Đ, chạy sang phải rồi rẽ lên. Không quay đầu. T là đoạn đường
  riêng giữa bãi và Đ, sâu 1,5 tile (trước là 1,2: xe rẽ từ T sang L cần
  chỗ quét đuôi). **Đuôi xe quẹt qua xe khác khi vào cua là chấp nhận
  được** (chủ dự án chốt 2026-12-23: làm hoạt cảnh quá khắt khe thì khó, và
  đào sâu T thêm 1 tile làm bố cục mất cân bằng): xe chỉ chờ xe chạm sau
  nó khi hai xe sẽ đâm thẳng vào nhau, tức phần giữa thân xe (bớt 0,35
  tile mỗi phía) chạm nhau.
  **Hàng rào** (11d-5) chạy ngang màn hình ở mép Đ giáp T, chỉ chừa **một
  lối** quanh đầu làn L, rộng **2 làn** (mỗi bên hở thêm nửa làn; trước
  2026-12-25 đúng bằng làn L, xe vừa qua lối vừa rẽ nên góc xe quẹt cọc
  rào): nhìn là hiểu xe phải đi vòng T → R → B → L mới ra được Đ.
  Làn L, R nằm thẳng dưới khung 1, khung 7; khoảng cách giữa hai khung
  `max(1,75 tile, (rộng bãi + 1,2) / 6)` để vòng luôn bao quanh bãi (bãi
  hẹp thì vòng rộng hơn bãi). **Cổng chung** (11d-5): đỉnh làn L, mũi xe
  sát lối mở của hàng rào, ngoài đường Đ. Xe ra L hoặc B xếp hàng ở đó;
  **xe ra T hoặc R chạy ra ngay** (lên T, hoặc lên R rồi rẽ trái vào T),
  chạy sang trái trên T và **xếp hàng trên T**, mũi xe đầu hàng sát bên
  phải làn L (bản thử theo góp ý 2026-12-23 của chủ dự án: trước đó xe ra
  T chờ trong bãi tới khi cả đường vào khung trống, chạm rồi đứng im vài
  giây). Xe quay lên ở cột sát làn L không đủ chỗ rẽ trái trước điểm chờ
  đó thì chờ lấn thêm tối đa nửa tile (mũi vừa chạm mép làn L); vẫn không
  đủ (cột đầu; xe 3 tile thì hai cột đầu) thì chờ ngay hàng đầu của bãi,
  mũi hướng lên, tới lượt mới rẽ. Tới lượt thì chạy tiếp sang trái, rẽ lên L, qua lối mở. **Vào khung đúng thứ tự chạm****Vào khung đúng thứ tự chạm** (chủ dự án
  chốt 2026-12-23; trước là theo thứ tự tới cổng, và xe ra T / R xuất phát
  trước rồi giữ cả đường khiến xe chạm trước phải nhường): xe chưa nhận
  khung lúc chạm mà xếp hàng theo thứ tự chạm; khi một khung **trống hẳn
  trên màn hình** (xe cũ đã lùi ra), xe đầu hàng nhận khung trống trái
  nhất rồi vào khi cả đường từ chỗ chờ vào khung không vướng xe. Xe chạm
  sau không chen trước xe chạm trước ở chỗ nhập đường: nó dừng trước phần
  đường còn lại của xe chạm trước (kể cả đường vào khung dự kiến) cho tới
  khi xe đó đã đi qua, rồi bám theo. Bán kính cua
  0,6 tile trên vòng, 0,8 tile khi rẽ vào khung. **Tốc độ đều 8
  tile/giây** trên mọi đường, kể cả từ cổng vào khung (chủ dự án góp ý
  2026-12-21 và 2026-12-22; trước là 11,5 tile/giây, tăng tốc trên đường
  dài, rồi 8 trên đường và 9 khi vào khung).
- **Xe rời bãi**: tăng tốc theo hướng đầu xe ra **đường vòng quanh bãi**,
  chạy một chiều theo mục trên, **vào cua mượt**, rồi **phanh dần** và đỗ vào chỗ đỗ, mũi xe hướng về vùng
  khách. Thời gian khoảng 0,8–2 giây tuỳ quãng đường (bản thử:
  `0,45 s + quãng đường / 300 px/s`, tăng tốc và phanh dạng ease-in-out).
- **Xe chạy ngay khi chạm, như giao thông thật** (11d-5; trước là lịch
  thời gian cố định, xe chạy xuyên qua nhau): các xe xuất phát cách nhau
  0,26 giây, mỗi xe tăng tốc (0,3 giây) tới tốc độ tối đa và phanh khi
  phía trước có xe, **không bao giờ đè lên xe khác** (`RoadDriver`):
  - xe nhìn trước 3 tile (xe còn trong bãi 6 tile) và dừng cách xe phía
    trước 0,2 tile;
  - xe trên đường đi trước xe đang từ bãi ra: xe trong bãi chỉ nhập làn khi
    phía trước xe trên làn trống ít nhất 2,5 tile (hoặc quãng xe đó chạy
    trong 0,6 giây); nếu phải chờ thì chờ hẳn trong bãi, không thò đầu ra
    đường (như không vào ngã tư khi chưa qua được);
  - xe giữ trống 2 tile phía trước xe **đi trước nó** trên đường (chỗ đuôi
    xe dài quét qua khi vào cua);
  - trong bãi, **xe chạm trước đi trước**: xe chạm sau giữ trống 2 tile
    phía trước xe đó, còn xe chạm trước đi qua xe chạm sau (và xe trên
    đường đi qua xe chưa rời chỗ) như đi qua xe đang đỗ trong bãi; nhờ
    vậy hai xe không bao giờ chờ nhau mãi;
  - xe đang rẽ vào khung và xe đầy đang chạy đi được **giữ trọn đường còn
    lại**: xe khác dừng trước đường đó. Xe đầy chỉ bắt đầu lùi ra khi không
    xe đang rẽ vào nào nằm trên đường ra của nó;
  - **xe chạy sau bám theo xe trước** (chủ dự án chốt 2026-12-22): xe chờ ở
    cổng hoặc trong bãi mà xe đang rẽ vào khung đã ở phía trước trên chính
    đường của nó (cùng chiều) thì xuất phát luôn, không chờ xe đó vào khung
    xong. Xe trước chỉ giữ chỗ xe sau nhập vào đường của nó và đoạn nó rẽ
    khỏi đường đó, tính tới chỗ nó đang đứng; trên đoạn đi chung, xe sau
    giữ khoảng cách như mục trên. Xe chạm sau còn đứng ở chỗ trong bãi
    không chặn xe chạm trước xuất phát.
  Xe đã rời bãi trong engine nhưng chưa xuất phát vẫn vẽ ở chỗ cũ.
- **Đường ngang hai nửa**: xe tới trạm chạy ở nửa dưới (gần bãi), xe đầy
  chạy đi ở nửa trên (gần trạm). Xe chỉ rời cổng khi xe trước của khung đó
  đã lùi ra hẳn. Xe được cẩu chờ trong bãi tới khi chỗ đỗ trống.
- **Khách lên xe**: nhảy theo đường vòng cung từ ô lề vào xe (0,3 giây),
  khách lên lần lượt cách nhau khoảng 0,11 giây; số trên nóc xe tăng dần.
  Khách chỉ bắt đầu nhảy khi xe đã đỗ xong; mỗi cột giữ đúng thứ tự, xe
  đỗ trước không phải chờ xe đỗ sau.
- **Xe đầy**: chữ "ĐẦY!" (hoặc "COMBO xN": N đếm theo thứ tự xe **chạy đi
  trên màn hình**, không theo thứ tự engine, để không hiện x3 trước x2),
  lùi ra khỏi chỗ đỗ, quay đầu sang
  phải rồi tăng tốc chạy khỏi màn hình (khoảng 1,3 giây). Chỗ đỗ trống trong
  engine ngay; trên màn hình khung chỉ trống khi xe đã lùi ra hẳn, và xe
  đầu hàng chờ nhận khung đó (mục 4.2, 4.8).
- **Cột tụt xuống** khi khách ở lề rời đi.
- Thẻ kết quả (thắng / kẹt) chỉ hiện khi mọi hoạt cảnh đã xong.
- **Hiệu ứng "đã tay"** (chủ dự án chọn 2026-12-22): xe **nhún** (bè ra
  rồi dài ra, khoảng 0,3 giây) khi vừa chạm và nhún nhẹ hơn khi đỗ xong vào
  chỗ; xe bị chặn vừa xô về trước vừa **lắc** hai bên. Mỗi khách đáp lên xe
  bật một **vòng vuông màu khách** ("pop"), xe nảy nhẹ, kèm tiếng pop sẵn có
  (lớp âm thanh hiệu ứng).
- **Thắng màn**: pháo giấy pixel bắn lên từ hai điểm trên vùng chơi rồi rơi
  lả tả (khoảng 2,5 giây); khi bảng thắng trượt lên xong (0,42 giây), xu bay
  từ số xu trên bảng về ví trên HUD, tối đa 10 đồng cách nhau 0,07 giây; số
  xu trên HUD tăng theo từng đồng đáp, mỗi đồng một tiếng xu. Xu
  nhân đôi bằng quảng cáo cũng bay về như vậy. Xu đã được cộng và lưu ngay,
  hoạt cảnh chỉ là hình. Tắt hoạt cảnh trong máy thì không có pháo giấy, xu
  vào ví ngay.
- Không còn nút **1x / 2x**: lối chơi theo lượt không cần.

### 4.9. Cơ chế mở rộng (mở dần theo màn, chốt 2026-12-24)

Làm trong 14 ngày thử kín, **xong trước bản 1.0** (sau 1.0 màn bị đóng
băng, mục 8.5). Màn 1–29 giữ nguyên; trong chuỗi màn chính, cơ chế chỉ
xuất hiện từ màn 30, mỗi cơ chế mở bằng một **màn vẽ tay** (`level_<N>.json`)
khi cần (xe "?" không cần: màn sinh có ít xe "?" hơn) kèm **thẻ "Cơ chế
mới"** khi gặp lần đầu (`MechanicWidget`). Số màn mở cơ chế là đề xuất,
chỉnh khi chơi thử. Engine chừa sẵn `passenger.kind`.

| Cơ chế | Trạng thái | Mở ở màn | Luật |
|---|---|---|---|
| Thử thách hằng ngày | ✅ 0.6.0 | 10 | Mục 9 |
| Xe "?" (Xe bí ẩn) | ✅ 0.6.0 | 30 | 4.11 |
| Khoá + chìa do khách cầm (trên xe) | ✅ 0.6.0 | 35 | 4.12 |
| Barie mở bằng thẻ từ | ✅ 0.6.0 | 40 | 4.12 |
| Nhà xe (ô chứa vài xe xếp hàng, xe đầu ra thì xe sau hiện ở cửa) | ⬜ sau 1.0 | — | Cần xem xét kỹ |
| Khách đổi cột (khách cột đông sang cột vừa trống) | ⬜ sau 1.0 | — | Chưa chốt luật |
| Đoàn khách (2–3 khách cùng màu nối dây, chỉ lên khi một xe còn đủ ghế cho cả đoàn) | ⬜ sau 1.0 | — | Đổi luật 4.3 |
| Cổng không gian: một cặp cổng trong bãi, xe chạy vào cổng này thì ra ở cổng kia và chạy tiếp theo hướng cũ, nên phải xem đường ở cả hai đầu cổng | ⬜ sau 1.0, mockup đã duyệt | — | 4.13. Ứng viên điểm nhấn cho một bản cập nhật lớn sau 1.0 |
| Ô bê tông / hàng rào cố định | ⛔ | — | Xe chỉ chạy thẳng: vật chắn vĩnh viễn trước mũi xe thì xe không bao giờ ra, nên bộ sinh không được cho xe chĩa vào, tức vật chắn không chắn ai. Thay bằng barie mở được |
| Khách "?" (lẻ hoặc theo cụm) | ⛔ | — | Che khách sau lề trái triết lý 2; cụm cùng màu thì vô nghĩa, khác màu thì đoán mò |
| Xe ngủ (đếm lượt) | ⛔ | — | Nhiều xe ngủ mở lần lượt hay cùng lúc không rõ |
| Xe dài 4 | ⛔ | — | Không vừa khung chỗ đỗ, phải sửa hoạt cảnh |
| Trạm hai phía / nhiều vùng khách | ⛔ | — | Không vừa màn hình dọc |

### 4.11. Xe "?" (chốt 2026-12-24, làm ở 0.6.0)

- Xe "?" vẽ xám có dấu `?`, **lộ màu khi đường trước mũi xe ra tới mép bãi
  trống**, tức đúng lúc xe chạm được. Không bao giờ phải chạm mù.
- Đã lộ thì không ẩn lại: xe không bao giờ vào lại bãi nên đường chỉ thoáng
  thêm. Engine không lưu trạng thái lộ: "đang ẩn" = xe có cờ ẩn và
  `blockerOf` khác null. Có sự kiện lộ màu cho hoạt cảnh.
- Bộ sinh chỉ đặt "?" lên xe đang bị chắn lúc đầu màn. Luật thắng / kẹt,
  lời giải mẫu, chơi bừa không đổi.
- Cẩu Xe nhấc xe "?": lộ màu lúc nhấc. Xáo Màu: xe "?" vẫn ẩn, màu thật vẫn
  bị xáo.
- Không chọn: lộ khi xe bên cạnh rời đi (khó đoán), lộ khi tới trạm (chạm mù).
- **Đã làm (0.6.0, chủ dự án duyệt mockup 2026-12-24, ảnh trong
  `mystery-bus/` của project)**: tên trong game "Xe bí ẩn". Thân xám
  `#9AA1AB` / `#5D6470`, vẫn có mũi tên hướng chạy; **số ghế cũng ẩn**
  (dấu `?` thay số). Engine: `Bus.hidden`, `Lot.isHidden` (= `hidden` và
  `blockerOf` khác null), sự kiện `BusesRevealed` ngay sau `BusParked`
  của xe vừa mở đường (chạm hoặc Cẩu Xe). Màn hình: xe lộ màu 0,18 giây
  sau khi xe chắn bắt đầu chạy, lấp lánh và nảy (`HiddenBuses`).
- **Số xe "?"**: màn 30 có 3, từ màn 31 quay vòng 4, 5, 6
  (`DifficultyTable.hiddenCountFor`); thử thách hằng ngày cũng có. Bộ sinh
  dựng màn như cũ rồi chọn xe bị chắn bằng `Rng` riêng, nên bãi, cột khách,
  lời giải mẫu và seed đã kiểm không đổi (`generatorVersion` 2, chỉ màn
  30+ đổi mã băm).
- **Không vẽ tay màn 30**: thẻ "Cơ chế mới" (hình xe "?" bị chắn → lộ màu,
  hai dòng giải thích) hiện lần đầu gặp màn có xe "?", kể cả trong thử
  thách hằng ngày (mở từ màn 10, có thể gặp trước màn 30); lưu
  `mechanicsSeen` trong tiến độ để chỉ hiện một lần.

### 4.12. Khoá, chìa, thẻ từ và barie (chốt 2026-12-24; làm ở 0.6.0)

- **Xe khoá**: một xe trong bãi có ổ khoá; một khách trong vùng khách cầm
  **chìa** cùng màu khoá. Khách đó lên xe thì khoá mở (hoạt cảnh chìa bay
  từ khách xuống ổ khoá). Chạm xe đang khoá: không đi, ổ khoá rung, khách
  cầm chìa nháy; không tính nước đi. Xe khoá vẫn chắn đường như xe thường.
- **Hình (chủ dự án duyệt mockup 2026-12-24, ảnh trong `locked-bus/` của
  project)**: kiểu A, xe giữ màu thật (khác hẳn xe "?" xám), **xích bạc
  quấn ngang thân + ổ khoá** ở chỗ số ghế; số ghế ẩn khi còn khoá (sức
  chứa luôn là 2 × độ dài). Khách cầm chìa có **chìa lơ lửng trên đầu**.
  **Phân biệt cặp khoá–chìa bằng màu khoá: vàng, bạc** (ký hiệu ♥ ● ◆ cỡ
  3 pixel không đọc được), nên **mỗi màn tối đa 2 xe khoá**. Mở khoá: chìa bay theo đường cong từ xe ở
  trạm tới ổ khoá, ổ khoá bật mở bay lên, xích vỡ, lấp lánh.
- **Tần suất (chủ dự án chốt 2026-12-24)**: xe khoá mở ở **màn 35**; từ
  màn 35, **ít nhất một nửa số màn** có xe khoá, mỗi màn **1 hoặc 2 xe**
  rải ngẫu nhiên, không cố tăng dần theo màn. Màn 35 luôn có 1 xe khoá.
  Chọn bằng `Rng` riêng sau khi dựng màn, nên bãi, cột khách, lời giải
  mẫu và seed của mọi màn giữ nguyên (như xe "?"); màn 1–34 và các màn
  không có khoá giữ nguyên mã băm. Không chèn màn mới vào giữa (lệch số
  màn của tiến độ đã lưu và golden test). Xe khoá không bao giờ là xe "?".
- **Xe khoá dễ thấy hơn (chủ dự án chốt 2026-12-24, ảnh trong
  `barrier-card/v3`, `v4` của project)**: xe khoá giữ màu thật nhưng **phủ
  tối** cả thân, thêm **viền hồng `#FF3FD0` vuông góc** dày 2 pixel sprite
  sát quanh thân (không bo góc: bo tròn nhoè, góc cắt trông như viền đứt).
  Hồng không trùng màu xe nào và khác hẳn xe "?" xám. Ổ khoá giữ cỡ cũ (ổ
  phóng to trông như xe vàng / xe "?").
- **Barie (chủ dự án chốt 2026-12-24, mockup màn 48 trong `barrier-card/`
  của project)**: thanh chắn sọc đỏ trắng nằm trên cạnh giữa hai ô hoặc
  trên mép bãi, không chiếm ô; chắn mọi xe chạy qua cạnh đó tới khi khách
  cầm **thẻ từ** cùng màu lên xe. Một barie thường chặn 2–3 xe nối nhau.
- **Thẻ từ mở barie, chìa chỉ mở xe khoá**: để một màn có đủ **2 xe khoá
  và 2 barie** mà không nhầm. Thẻ cũng hai màu **vàng, bạc**; thẻ hình chữ
  nhật có sọc từ, lơ lửng trên đầu khách như chìa (hình khác hẳn chìa).
  Cột barie có đầu đọc thẻ cùng màu và đèn: đỏ khi đóng, xanh khi mở. Mở:
  thẻ bay tới cột, đèn xanh, thanh chắn nâng lên còn một đoạn ngắn.
- **Không đặt barie ngoài bãi**: đường vòng quanh bãi có xe chạy (hoạt
  cảnh), barie ở đó vướng xe. Barie cỡ cũ, nằm trong bãi; chỗ cho barie lấy
  bằng cách **phóng to ô bãi, giữ cỡ xe** (mục 6.1).
- **Tần suất**: barie mở ở **màn 40** (chủ dự án chốt, nối tiếp xe "?" màn
  30 và xe khoá màn 35), màn 40 có 1 barie, từ màn 41 **mỗi màn 1–2 barie**
  ngẫu nhiên (`DifficultyTable.barrierCountFor`, `generatorVersion` 4), chọn
  bằng `Rng` riêng sau khi dựng màn nên bãi, cột khách, lời giải mẫu giữ
  nguyên. Kiểm tra trên mockup (màn 35–300, bãi giữ nguyên): mọi màn đều có
  chỗ đặt barie chặn ít nhất 2 xe mà lần đầu bị chặn không nằm trong một
  phần tư đầu lời giải; khoảng 60% số màn có chỗ chặn từ 3 xe. Không đặt
  barie giữa hai ô của cùng một xe.
- **Bộ sinh**: khách cầm chìa / thẻ chọn trong số khách lên xe **trước**
  lúc lời giải mẫu cần lấy xe khoá (hoặc xe đầu tiên đi qua barie). Cột khách dựng
  theo lời giải mẫu nên mỗi màn vẫn có ít nhất một cách thắng. Kiểm tra "gỡ
  được", chơi bừa và lời giải mẫu tính cả khoá.
- **Mở rộng luật kẹt** (4.4): với khoá, còn chỗ đỗ trống mà mọi xe đi được
  đều đang khoá là có thể xảy ra. Kẹt = không xe nào chạm được **và** không
  ai lên xe được (gồm trường hợp cũ: trạm đầy, không xe nào đón được khách
  sát lề). Thẻ kẹt nói rõ nguyên nhân.
- **Cẩu Xe nhấc được xe khoá** (để gỡ trường hợp trên); xe cẩu đi thì khoá
  của nó bỏ, chìa của khách thành khách thường.

### 4.13. Cổng không gian (duyệt mockup 2026-12-25; chưa làm, sau 1.0)

- **Luật**: mỗi màn tối đa **một cặp cổng**, mỗi cổng chiếm một ô, không
  xe nào đỗ trên đó, nằm cố định suốt màn. Xe chạy vào cổng này thì ra ở
  cổng kia và **chạy tiếp theo hướng cũ**; dùng được cả hai chiều và mọi
  hướng. Đường đi của xe gồm cả đoạn sau cổng ra: xe hay barie ở đoạn đó
  cũng chắn.
- **Hai cổng không cùng hàng, không cùng cột**: nếu cùng, xe có thể ra ở
  cổng kia rồi lại chạy vào cổng cũ mãi. Khác hàng và khác cột thì mỗi xe
  qua cổng nhiều nhất một lần.
- **Hình (ảnh và mã vẽ trong `space-portal/` của project)**: kiểu A, **hố
  xoáy** tròn 18 px sprite, viền ngọc `#2FF3E0`, vệt sáng `#D9FFFA`, xoáy
  `#149AA0` / `#0B4C5C`, lòng `#07131F`, xoáy liên tục. Màu ngọc không
  trùng 6 màu xe, viền hồng của xe khoá, vàng / bạc của chìa và thẻ.
- **Hoạt cảnh**: mũi xe ló ra ở cổng kia trong khi đuôi còn ở cổng này,
  mỗi cổng có một vạch sáng ở chỗ cắt, cả hai cổng sáng lên. Lửa của Tên
  lửa và bụi của F1 theo đuôi xe. Chạm xe bị chắn ở đầu kia: xe rung, hai
  cổng nháy, vệt chấm chỉ đường tới xe chắn, xe chắn nháy đỏ.
- **Khi làm**: sửa `blockerOf`, `barrierOf`, bộ sinh màn và hoạt cảnh. Bộ
  sinh phải cố ý xếp xe hướng vào cổng: bãi minh hoạ 25 xe rải ngẫu nhiên
  chỉ có 3 xe qua cổng. Còn cần chốt: mở ở màn nào, tần suất.

### 4.10. Chỗ đỗ khoá, chỗ VIP (giai đoạn 11d: 11d-1 phần vẽ, 11d-2 chạm chỗ khoá, VIP)

Học từ các game cùng thể loại đang hot (chủ dự án góp ý 2026-12-21). Chỉ
lấy ý tưởng lối chơi; hình vẽ vẫn là pixel của mình.

- **Trạm luôn vẽ đủ 7 chỗ đỗ** dạng khung nét đứt: **4 chỗ mở sẵn + 2 chỗ
  khoá + 1 chỗ VIP** (chốt 2026-12-21, mockup `station2.png`). Chỗ khoá vẽ
  ổ khoá + giá. Người chơi thấy trước còn bao nhiêu chỗ có thể mở.
- **Khung chỗ đỗ**: hẹp (xe 15 px + 3 px mỗi bên), các chỗ cách nhau rộng
  cho thoáng. **Khung phải bao trọn xe dài nhất** (xe 3 tile = 46 px, cộng
  lề trên dưới), mockup đầu còn để xe dài lòi ra ngoài: khi code tính chiều
  cao khung từ `busPixelLength` của xe dài nhất. **Xe đỗ sát mép trên** của
  khung (không căn đáy, để xe ngắn khỏi thụt xuống).
- **Chỗ khoá mở tối đa 2 lần mỗi màn** (2 chỗ khoá), bằng booster, xu hoặc
  quảng cáo.
- **11d-1 (đã làm)**: trạm vẽ 7 khung cố định giữa màn hình (khung 21 × 52
  px sprite, cách nhau 7 px; zoom bãi giảm nếu cần để đủ chỗ cho 7 khung),
  chỗ đã mở là khung nét đứt màu cảnh báo của trạm (vàng / cam / đỏ, mục
  4.5), 3 chỗ còn lại vẽ khoá (nền tối, nét đứt xám, ổ khoá pixel), chưa
  ghi giá. Mở chỗ vẫn như cũ (booster +1 Chỗ Đỗ, hồi sinh), lấp khung từ
  trái sang phải; **xe đang đỗ không trượt** khi mở thêm chỗ. Chưa có chạm
  chỗ khoá, chỗ VIP, giá: để 11d-2, sau khi chốt tiền tệ, đồng xu và
  booster.
- **Chạm chỗ khoá = mở chỗ đó** (11d-2, chủ dự án chốt 2026-12-21): mỗi
  chỗ khoá ghi **100 xu** (`bay_price`, Remote Config); không đủ xu thì
  ghi **icon quảng cáo pixel** và chạm là xem quảng cáo có thưởng
  (`open_bay`). Không có booster +1 Chỗ Đỗ nữa, nên cũng hết thông báo
  "mỗi màn 1 lần": giới hạn là số chỗ khoá còn lại. Mở từ màn 1. Thanh
  booster còn Cẩu Xe, Xáo Màu. Hồi sinh cũng mở một chỗ khoá.
  **Hoạt cảnh mở khoá** (chủ dự án yêu cầu 2026-12-23): trả xu / xem quảng
  cáo xong (cả hồi sinh), tấm khoá rung mạnh dần, ổ khoá phồng lên, rồi
  tấm khoá vỡ tung (mảnh xám, tia vàng, vòng vàng, loé trắng) và ổ khoá bay
  lên mờ dần, khoảng 0,8 giây. Chỉ là hình, không đổi luật.
- **Chỗ VIP**: thêm **1 chỗ đỗ vĩnh viễn** cho người mua gói **Premium**
  (là gói `remove_ads` cũ, giữ mã sản phẩm; nay gồm bỏ quảng cáo xen kẽ +
  chỗ VIP; chủ dự án chọn 2026-12-21). Chưa mua thì khung cuối là khung
  tím viền vàng, vương miện + chữ VIP; chạm thì mở bảng Premium (mô tả,
  link "Gói có gì?" mở danh sách lợi ích, nút mua). Đã mua thì chỗ VIP là
  khung mở thứ 5 (ngay sau 4 chỗ của màn) có vương miện ở giữa, hai khung
  cuối là chỗ khoá. Mua giữa màn thì chỗ VIP mở ngay.
- Engine: số chỗ đỗ đầu màn = `bayCount` của màn (+1 nếu có VIP), **`bayCount`
  mặc định 4** (trước là 5), tối đa `bayCount + 2 (+1 VIP)` (`Station.limit`,
  không quá `Station.maxBays` = 7). Lệnh `OpenBayCommand` (chạm chỗ khoá),
  `ReviveCommand`, `Board.openVipBay`. Chưa có bản store
  nên được sinh lại màn: bộ sinh màn, bộ kiểm độ khó và golden test chỉnh
  theo 4 chỗ (đã làm ở 11d-1). Analytics thêm tham số `vip` (11d-2).
- Câu hỏi còn mở: mục 13.

## 5. Bố cục màn hình (dọc)

**Màn hình chính** (mở app vào đây): một cảnh pixel kín màn hình, vẽ bằng
màu và sprite của game. Trên cùng là trời có mây trôi, xu ở góc phải (nền
tối mờ), **logo chữ pixel** ở giữa trời: chữ `RUMBUS` vàng viền tối có
bóng (`wordmark_pixels.dart`, không phụ thuộc ngôn ngữ). Dưới trời là nhà ga như trong màn chơi (mái, tường gạch,
cửa sổ, đồng hồ, mái hiên sọc xanh kem, cửa mở), khách đủ màu đứng chờ ở
cửa và thỉnh thoảng nhún; rồi đường hai làn, xe đủ màu **nhìn ngang** (cùng
góc nhìn với người và nhà ga, khác xe nhìn từ trên trong màn chơi) chạy qua
hai chiều: làn xa đi sang trái, làn gần đi sang phải, mỗi xe giữa làn.
Xe nhìn hơi từ trên cho có khối: thấy nóc, mặt trước trong bóng, thân
sáng dần xuống tối; có hàng cửa sổ, cửa lên xuống, vài khách mặc áo cùng màu xe;
ban đêm cửa sổ sáng vàng, đèn pha chiếu xuống đường, đèn hậu đỏ
(`bus_side_pixels.dart`, `HomeBusSprites`). Xe chạy không như trên băng
chuyền: mỗi làn có 3 vị trí cố định trên trục Y và 3 tốc độ (chậm, vừa,
nhanh); cứ vài giây một xe mới vào làn với vị trí, tốc độ, màu, độ dài
chọn ngẫu nhiên (tất định theo số thứ tự xe) và vào trước khi xe trước
kịp ra hết, nên làn luôn có xe; xe không bao giờ đâm xe phía trước cùng vị
trí (đổi vị trí hoặc chạy chậm), xe nhanh vượt xe chậm ở vị trí khác, xe
gần người xem vẽ đè xe xa; xe làn trên có thể che chân khách trên vỉa hè
(`HomeRoadSchedule`). Bánh xe quay theo quãng đường đi, thân xe nảy một
pixel khi qua khe nối mặt đường (`HomeTrafficPainter`).
Dưới đường là hàng rào và bãi cỏ có hoa, trên đó nút lớn `Chơi · Màn N`
và hàng nút Cửa hàng, Cài đặt. Cảnh đứng yên khi máy tắt hiệu ứng chuyển
động. Từ màn chơi về màn hình chính bằng nút nhà trên HUD (hoặc nút Back).

**Cài đặt** là một bảng từ dưới lên (`SettingsSheetWidget`), mở từ nút Cài
đặt ở màn hình chính và nút bánh răng trên HUD (cùng một bảng): **nhạc nền**
và **hiệu ứng âm thanh**, mỗi thứ một thanh chỉnh mức (0–100, mặc định nhạc
60, hiệu ứng 100), chạm icon để tắt / mở hẳn (mở lại về mức cũ; mức dưới 10
thì về mặc định), kéo về 0 là tắt; ngôn ngữ (16 lựa chọn: theo điện
thoại hoặc một trong 15 ngôn ngữ, đổi là cả app đổi ngay); quyền riêng tư
quảng cáo (chỉ hiện khi luật đồng ý áp dụng); **Hiệu ứng xe** (công tắc,
mặc định bật: đèn pha, lửa, bụi, vệt bánh, mục 10). Cài đặt dùng chung một
`SettingsCubit` cho cả app.

**Nhạc nền**: một bản lặp êm, chậm (72 nhịp/phút, Đô trưởng: pad ấm, piano
điện rải hợp âm, bass tròn, giai điệu hộp nhạc, lượt hai thổi sáo), dài
khoảng 107 giây, **tự tổng hợp bằng numpy** (`tools/generate_music.py`, không
dùng mẫu của bên thứ ba, dùng thương mại thoải mái), Ogg Vorbis để lặp không
khựng trên Android. Phát suốt app (màn hình chính và màn chơi), tách khỏi
hiệu ứng âm thanh, trộn chung với nhạc của người chơi; tạm dừng khi app vào
nền (nút Home) hoặc khi quảng cáo toàn màn hình đang hiện (theo
`AdService.showingFullScreen`, vì màn quảng cáo AdMob trong suốt nên app
không vào nền), và mờ dần vào khi phát lại.

**Màn chơi**, từ trên xuống, giống bản thử:

| Vùng | Chiều cao (gần đúng) | Nội dung |
|---|---|---|
| HUD | ~8% | Nút về màn hình chính, số màn, xu, Cài đặt (bánh răng, thay nút âm thanh từ 2026-12-22; nút **chơi lại** cạnh Cài đặt từ 2026-12-25: hỏi lại trước khi xoá ván, mờ khi màn chưa làm gì hoặc đã thắng / kẹt; bỏ thanh tiến độ rồi cả chữ `Khách còn x / y` ngày 2026-12-22: ít giá trị, cột khách đã cho thấy còn bao nhiêu) |
| Nhà ga | ≥ 0,5 ô khách (+ phần dư) | Mặt tiền nhà ga gạch: mỗi cột khách một cửa, hàng thứ 7 (vẽ mờ) đứng trong cửa như khách vừa bước ra; mái hiên sọc, đồng hồ, mái, trời có mây trôi. Chiều cao dư của màn hình dồn lên đây trước (tối đa 2 ô khách) nên dưới bãi không còn khoảng trống |
| Vùng khách | ~22% | `C` cột, hiện **6 hàng gần lề**, hàng thứ 7 vẽ mờ để biết phía sau còn khách. Khách đứng trên **nền gạch xám trắng**, hai bên có **lan can** ngăn với bãi cỏ (cỏ, hoa đung đưa, bướm bay). Vạch lề màu be ở đáy |
| Trạm đón | ~12% | `B` chỗ đỗ ở giữa màn hình, kẻ vạch vàng; viền trạm vàng / cam / đỏ theo mục 4.5 |
| Đường ngang | ~6% | Đường rộng 2 tile có vạch giữa: nửa dưới cho xe tới, nửa trên cho xe đầy chạy đi; nối trạm với đường vòng quanh bãi |
| Bãi xe | phần còn lại (~46%) | Lưới bãi xám có vạch ô mờ, đường vòng một chiều T, R, B, L quanh cả bốn phía (T nằm giữa bãi và đường ngang). Đất trống quanh vòng và giữa vòng với bãi (bãi hẹp hơn khoảng giữa khung 1 và 7) là bãi cỏ tối có cỏ, hoa, bụi cây, không còn nền đen |
| Thanh booster | ~8% | 2 booster, mỗi nút **xếp ngang**: icon, tên, rồi số đang có (`x3`) ở cuối hàng; hết thì hiện giá xu, chưa mở thì hiện ổ khoá + `Màn N`. Nút pixel nền giấy kem (khung, góc khuyết, bóng cứng như nút Xong), số lượt và giá trong ô tối; chưa mở thì nền xám. **Nhấn giữ** một nút (kể cả nút chưa mở) mở bảng mô tả cả hai booster; bảng "mở khoá booster" nhắc cách này (2026-12-23: bỏ ô vuông vàng **"i"** ở góc nút cho thanh booster thấp hơn). Cẩu Xe đang chờ chọn xe thì nút chuyển vàng, ghi `Huỷ` (chạm để huỷ), lời nhắc "Chạm một xe trong bãi để cẩu" hiện thành thông báo nhanh (bỏ băng chỉ dẫn vàng trên bãi) |
| Bảng trên màn chơi | — | Bảng trượt lên từ đáy vùng chơi (dễ bấm khi cầm máy một tay): mở khoá booster (kèm quà); thắng (xu; hàng 1 "Nhân đôi xu" bằng quảng cáo + "Màn tiếp" cạnh nhau, hàng 2 link "Trang chủ"); kẹt (hồi sinh, gợi ý booster, link "Chơi lại"). Bảng không che thanh booster |

Máy dài hơn 9:16 thì phần thừa nới cho bãi xe, không kéo giãn hình. Bãi
11 × 11 trên máy rộng 360 dp: ô khoảng 28 dp, đủ để chạm chính xác (chạm
trúng ô nào thì là xe chiếm ô đó).

## 6. Kích thước & đồ họa pixel

### 6.1. Lưới tile

**Đơn vị là tile, 1 tile = 16 × 16 px trong sprite.**

| Thành phần | Kích thước |
|---|---|
| Khách | 1 tile (vẽ 10 × 16 px giữa ô: tóc, mặt, áo màu, chân) |
| Cột khách | Rộng 1 tile |
| Xe trong bãi | **1 × 2 hoặc 1 × 3 tile** (rộng × dài), vẽ chừa 1 px mỗi bên |
| Chỗ đỗ ở trạm | Rộng khoảng 1,6 tile, sâu 3 tile (vừa xe dài 3) |
| Đường quanh bãi | Rộng khoảng 1,2 tile (chỉ để vẽ, engine không có đường) |
| Bãi lớn nhất | 11 × 11 tile; vùng khách lớn nhất 12 cột |

**Ô bãi có thể rộng hơn xe (chủ dự án chốt 2026-12-24, cho barie, mục
4.12)**: xe vẫn vẽ theo đơn vị 16 px sprite, nhưng ô bãi được tới **18 px
sprite** (khe giữa hai xe nối đuôi rộng gấp ba) khi màn hình còn chỗ. Chỗ
lấy từ **dải trời** (bỏ) và phần đất hai bên bãi; không bớt hàng khách (6
hàng giữ nguyên để người chơi thấy đủ khách khi tính nước). Ô tăng theo
từng pixel sprite nguyên (16, 17, 18) để không nhoè. Màn hình thấp (như
360 × 640) không còn chỗ thì giữ ô 16, barie sát xe hơn: chấp nhận.

Vùng khách và bãi xe **zoom riêng**, làm tròn xuống bội số 16 px vật lý để
pixel sắc nét, trừ khi làm tròn mất quá 10% kích thước thì giữ kích thước
thật (xe to quan trọng hơn pixel tròn). **Khách không bao giờ vẽ to hơn ô
bãi** (ô khách ≤ ô bãi), để xe không trông bé hơn khách. Xe đang chạy trên đường được xoay
mọi góc (hoạt cảnh vào cua); lúc đỗ và lúc ở bãi luôn thẳng trục.

### 6.2. Màu & hình

- **6 màu khách / xe, cố định.** Không thêm màu thứ 7.
- **Chỉ phân biệt bằng màu** (chủ dự án bỏ ký hiệu trên áo khách và nóc xe,
  2026-12-20):

  | Màu | Thân | Phần tối |
  |---|---|---|
  | Đỏ | `#E33C32` | `#A02822` |
  | Xanh dương | `#548EE7` | `#2758B0` |
  | Vàng | `#F6C531` | `#B88A12` |
  | Xanh lá | `#3BAA50` | `#22702F` |
  | Tím | `#8630CB` | `#532383` |
  | Cam | `#E0760D` | `#984C0C` |

  Màu chung: viền `#1E2128`, da `#F2C9A0`, tóc `#5A3A22`, kính xe tối
  `#242832` có vệt sáng `#5C687C` (11d; trước là `#CFE8F5`), mũi tên trắng.
  Bảng màu đã kiểm bằng mô phỏng mù màu đỏ, lục, lam (Machado 2009, khoảng
  cách CIELAB): cặp gần nhau nhất ΔE ≥ 17.
- **Xe nhìn từ trên xuống, rộng 15 px** (11d; trước là 14): số lẻ để mũi
  tên 5 px nằm đúng giữa, mỗi bên chừa nửa pixel trong tile. **Đầu xe** bo
  tròn, hai đèn vàng, kính lái lớn **màu tối** có vệt sáng (để mũi tên trắng
  không lẫn vào kính), gương chiếu hậu chìa ra hai bên; **đuôi xe** vuông,
  mảng màu tối, hai đèn đỏ ở góc. Thân có viền tối hai bên.
- **Mũi tên hướng chạy (11d)**: xe **trong bãi** có mũi tên trắng (bóng màu
  thân tối ngay dưới) trên nóc, cách kính lái một hàng, chỉ hướng đầu xe.
  Kiểu **B** (chốt 2026-12-21, mockup `arrows2.png`), rộng 5 px, cao 6 px:
  `..a..` / `.aaa.` / `aaaaa` / `..a..` ×3 (đầu tam giác đặc, đuôi 3 px).
  Ra khỏi bãi thì bỏ mũi tên. Sprite có mũi tên nướng riêng (`lotBuses`).
- **Số trên xe = số chỗ còn trống** (11d; trước là `số khách / sức chứa`):
  `capacity` trừ số khách đã lên, Nunito ExtraBold cỡ 6,5 / 16 tile, chữ
  trắng viền tối, **luôn thẳng đứng** dù xe quay hướng nào. Hiện **ngay từ
  trong bãi** (lúc này bằng `capacity`), nằm giữa phần nóc từ sau mũi tên
  tới đuôi xe, giữ chỗ đó cả khi mũi tên đã bỏ. Đủ khách (số 0) thì ẩn, vì
  xe đang chạy ra.
- **Sprite là bản đồ pixel trong code** (`lib/game/sprites/`, mỗi chữ cái một
  màu), nướng thành ảnh một lần khi mở game, vẽ không làm mịn
  (`FilterQuality.none`). Dùng lại khách, bảng màu của giai đoạn 6;
  xe vẽ lại theo cỡ 1 × 2 và 1 × 3.
- **Nền**: vùng khách lát gạch vuông nửa ô khách, hai màu xám `#CDD1D6` /
  `#DADDE1` xen kẽ, mạch mờ, cột chẵn sẫm hơn một chút; hai bên là lan can
  kim loại (đế `#5B616B`, thanh `#B9C0C9`, cọc `#3E434B` mỗi nửa ô) rộng
  0,35 ô khách, ngăn với cỏ `#3D6B4F` (`ZoneFloorPainter`); vạch lề be `#C9B98F`;
  trạm xám `#4A4F57` vạch vàng `#F2C94C`; đường `#30343B` vạch giữa be; bãi
  `#3A3F47` vạch ô trắng mờ.
- **Nhà ga và cây cỏ (11d-6)**: mặt tiền gạch `#B5653F` (mạch `#94502F`),
  cửa mở `#2B2533` có hai cánh kính `#7FA8C9` thẳng trên mỗi cột khách,
  cửa sổ ở ngoài vùng cột, mái hiên sọc xanh `#4F8EDB` / kem `#E9DDBE`,
  đồng hồ kim quay, mái `#4A4F57`, trời `#8FC6E8` có mây trôi
  (`TerminalPainter`, vẽ theo pixel của ô khách). Đất trống quanh vòng là
  cỏ tối `#2F5640`. Cỏ, hoa (đỏ, vàng, trắng; 2–3 khung hình đung đưa
  lệch nhịp), bụi cây, bướm là bản đồ pixel trong
  `lib/game/sprites/scenery_pixels.dart`; chỗ đặt chọn bằng hàm băm theo ô
  (`SceneryPlanner`), không bao giờ đè lên đường, bãi, trạm hay cột khách.
- **Ngày đêm và thời tiết (11d-6)**: trang chủ và màn chơi vẽ theo giờ
  trên máy người chơi: **ngày** 7:00–17:00 (như hình gốc), **chạng vạng**
  5:00–7:00 và 17:00–19:00 (ánh cam `#F4CDB4`, trời ửng cam ở chân), **đêm**
  19:00–5:00 (ánh xanh đêm `#5A6AA0`, sao nhấp nháy, trăng pixel, cửa sổ và
  cửa nhà ga sáng đèn vàng `#FFD98A`, đèn đường bật sáng). **Đèn đường**:
  ban ngày tắt (kính xám `#AEB6C2`), ban đêm kính sáng `#FFE7A0` và hắt
  vũng sáng vàng ấm lên nền. Trang chủ: cột đèn cao nhìn ngang trên vỉa hè
  (cách giữa ±32 và ±80 pixel, đúng mép ô cửa, không đè khách), vươn lên
  quá mái nhà ga, cần đèn chìa vào giữa, chụp đèn treo; ban đêm hắt vòng
  sáng elip xuống vỉa hè ngay dưới đèn. Xe chạy ở trang chủ bật đèn pha khi
  về đêm (theo ảnh mẫu của chủ dự án): mỗi bóng đèn chiếu một búp sáng
  vàng ấm viền nhòe (dài khoảng 1,7 lần bề ngang xe, cộng sáng `plus`),
  sáng nhất sát bóng và mờ dần về 0 ở đầu bo tròn, hai búp chạy song song
  chạm nhau phía trước mũi xe, gọn trong làn;
  đèn hậu là quầng đỏ nhỏ trên từng đèn (màn chơi không có đèn xe). Tâm
  vòng sáng của đèn đường ngang chân cột; màn chơi:
  đèn nhìn từ trên (cột tròn 7 × 7 pixel) trên bãi cỏ cạnh cột khách gần
  lề, hai bên vòng đường, giữa vòng và bãi, dưới vòng (`LampPlanner`,
  `StreetLampPainter`, `HomeLampPainter`). Ánh đèn vẽ sau ánh sáng giờ và
  trước xe, khách nên không đổi màu xe, khách. Thời tiết gieo một lần mỗi 3 giờ từ
  ngày giờ (hàm băm, máy nào cũng như nhau): 30% **tuyết** từ tháng 12 tới
  tháng 2, còn lại trời quang (không còn mưa: bỏ 2026-12-23 vì khó vẽ đẹp).
  Không có bướm khi trời tối hoặc có tuyết. Ánh sáng chỉ **nhân lên phần
  nền đã vẽ** (chỉ làm tối đi); xe, khách, khung chỗ đỗ (màu cảnh báo),
  icon khoá vẽ sau nên **giữ nguyên màu**, nền tối đi nên xe còn nổi hơn
  ban ngày (có test). Chỉ là hình, không đổi luật (`Ambience`,
  `AmbiencePainter`).
  **Cảnh tuyết (mùa đông)**: tuyết đọng gồ ghề trên mái, đồng hồ, bậu và
  mép cửa sổ, mái hiên, thanh rào, dọc chân tường, mép vỉa hè và mép
  đường, cột băng dưới mái, đống tuyết dưới chân cây (`SnowCoverPainter`);
  tuyết vẽ sau ánh sáng giờ bằng ánh riêng (ngày trắng, hoàng hôn ửng hồng,
  đêm xanh ánh trăng) cho khỏi xám. Bông tuyết rơi chỉ ở trang chủ, màn
  chơi không có cho đỡ rối. Người tuyết ở trang chủ đứng ở cửa trống, hai
  cửa bên cạnh để trống cho nổi. Khách mặc áo khoác có cúc, khoảng nửa số
  khách đội mũ len có gân và quả bông (hồng hoặc nâu: không trắng vì lẫn
  với nền ô khách, không trùng màu xe), khoảng một phần ba quàng khăn;
  mỗi khách giữ nguyên đồ khi xếp hàng và khi nhảy lên xe
  (`WinterWearPainter`).
  **Giáng sinh**: từ 1/12 tới 6/1 với mọi thời tiết, và mọi lúc có tuyết
  (`Ambience.holiday`). Trang chủ: dây đèn dọc mái hiên (ban đêm nhấp
  nháy), vòng nguyệt quế hai bên đồng hồ, cột đèn quấn sọc kẹo gậy, cây
  thông có sao và hộp quà cạnh người tuyết (`HomeHolidayPainter`). Màn
  chơi: dây đèn dọc mái hiên và thanh rào, cứ cách một cây cỏ đứng yên lại
  thay bằng người tuyết (khi có tuyết), cây thông kèm quà, hoặc chồng quà
  (`WeatherDetailPainter`); không đè khách, ô đón khách hay xe. Khoảng một
  phần ba số mũ là mũ ông già Noel. Cột đèn trang chủ vẽ sau trang trí của
  nhà ga (đứng trước mái hiên, dây đèn).
  **Người chơi tự chọn cảnh vật** (dòng "Cảnh vật" trong bảng Cài đặt mở
  một bảng nhỏ): Thời gian Tự động / Ngày / Hoàng hôn / Đêm và Thời tiết
  Tự động / Nắng / Tuyết, mỗi nhóm chọn riêng; mặc định Tự động như
  trên. Chọn tuyết thì có tuyết ở mọi tháng. Lưu trong `Settings`
  (`scenePhase`, `sceneWeather`, `null` là tự động), đổi là trang chủ và
  màn chơi vẽ lại ngay (`SceneChoice`). Mỗi lựa chọn là **một ô ảnh nhỏ**
  của chính cảnh trang chủ (giữa nhà ga, hai cột đèn, dải trời; ảnh tĩnh)
  kèm tên bên dưới, ô đang chọn viền vàng có dấu tích (góp ý chủ dự án):
  ô giờ luôn vẽ trời quang, không theo thời tiết; ô thời tiết vẽ theo giờ
  đang chọn; ô Tự động vẽ cảnh lúc này (`SceneryTileWidget`).
- **Chữ**: Nunito cho **mọi chữ và mọi con số**, kể cả tiêu đề; app không
  còn font pixel (gỡ 2026-12-25: khó đọc mà không thêm được gì). Tên game ở
  màn hình chính là logo chữ pixel vẽ trong code. Tiêu đề lấy từ
  `TitleStyle` (`lib/core/`), ExtraBold, chỉ hai cỡ:
  - `TitleStyle.screen` 22: tiêu đề trên đầu màn hình (Cửa hàng, Thử thách
    hằng ngày, Bộ sưu tập cúp).
  - `TitleStyle.sheet` 28: tiêu đề bảng trượt từ đáy.
- **Hàng rào** giữa Đ và vòng quanh bãi (11d-5): thanh ngang be `#D9C9A0`
  cao 2 px, cọc gỗ `#6B5A3E` 2 × 4 px cách nhau khoảng 8 px, bóng tối 1 px
  dưới chân; hở 2 làn quanh đầu làn L (`FencePainter`).
- **Nút và bảng (11d-5)**: một kiểu chung cho cả app, trong `lib/widgets/`.
  `PixelButtonWidget`: hộp pixel viền `#1E2128` dày 3 dp, góc khuyết một
  pixel, vệt sáng mép trên, bóng cứng 2 pixel phía dưới, bấm thì lún xuống;
  kiểu `primary` vàng `#F2C94C` (hành động chính), `secondary` xanh
  `#4F8EDB` (quảng cáo, phụ), `neutral` xám đậm (nút trên nền tối), `link`
  chữ gạch chân (lối ra ít nổi bật). `PixelSheetWidget`: bảng nền giấy
  `#F4EFE2` viền pixel, sát đáy màn hình, tiêu đề Nunito (`TitleStyle.sheet`). Mọi popup là
  bảng từ dưới lên: thắng / kẹt / mở khoá (trong vùng chơi), Premium, chọn
  ngôn ngữ, Cài đặt (`PixelSheetWidget.show`). Cửa hàng là màn hình riêng
  (`ShopScreen`, mục 10). Không dùng `AlertDialog`, `Card` hay
  nút Material mặc định cho popup mới.
- **Component pixel (2026-12-22)**: mọi điều khiển theo lưới 3 dp, góc
  khuyết, bóng cứng như `PixelButtonWidget`, không dùng component Material
  mặc định (`Slider`, `Switch`, `IconButton`, `ListTile`, `InkWell`,
  `SnackBar` trơn, vòng xoay). `PixelSliderWidget`: rãnh be `#D8CFBA`, phần
  đã kéo vàng `#E0A800`, vạch 25 / 50 / 75%, núm vuông kem có bóng, bước
  5%; ngón tay chạm đâu thì núm nhảy tới đó và lún xuống ngay, bong bóng
  tối hiện `%`, nhấc tay thì lưu. Hàng âm lượng: icon và tên cùng hàng,
  thẳng cột với Ngôn ngữ; thanh nằm dưới tên. `PixelToggleWidget`: hộp
  xanh `#3BAA50` có dấu ✓ khi bật, xám `#9EA2A8` có ✗ khi tắt, núm vuông
  trượt. `PixelIconButtonWidget`: nút vuông xám đậm một icon (HUD, Cửa
  hàng). `PixelPressableWidget`: hàng bấm được, nền be `#E9E1CC` vuông góc
  khi bấm, nền vàng nhạt `#FFE9A8` cho mục đang chọn; ô tick pixel ở danh
  sách ngôn ngữ (`PixelIcon.boxEmpty` / `boxChecked`, lưới 16 × 16 nét mảnh như biểu tượng), mũi tên `PixelIcon.next`.
  `PixelToastWidget`: thông báo nhanh nền giấy có khung (màn chơi: nổi trên
  thanh booster). `PixelLoadingWidget`: 8 khối pixel sáng lần lượt. Nút
  booster: `BoosterButtonWidget`, ô số lượt / giá `BoosterChipWidget`
  (bỏ ô "i" `BoosterHelpBadgeWidget` 2026-12-23: nhấn giữ nút để xem giải
  thích). Bản thiết kế:
  `pixel-ui-components/` trong thư mục dự án.
- **Biểu tượng trong app (11d-6)**: pixel art 16 × 16, bản đồ chữ cái trong
  code như sprite (`PixelIcon`, `lib/widgets/pixel_icon_pixels.dart`), vẽ
  bằng `PixelIconWidget` không làm mịn. Mỗi pixel của bản đồ là **cùng một
  số nguyên pixel vật lý** (theo `devicePixelRatio`), biểu tượng co lại dưới
  một ô cho vừa và căn giữa; trước đây làm tròn theo pixel logic nên ở cỡ
  18 / 20 / 24 dp ô rộng ô hẹp xen kẽ, trông vỡ. Mọi biểu tượng có viền tối `#1E2128`
  để đọc được cả trên bảng giấy lẫn nền tối, màu lấy từ bảng màu xe. Bộ hiện
  có: xu (đồng vàng), Trang chủ (nhà mái đỏ), Cài đặt (bánh răng), Cẩu Xe (cần cẩu vàng nhấc xe đỏ),
  Xáo Màu (mũi tên đỏ và xanh
  đuổi nhau), quảng cáo (màn hình có nút phát), premium (vương miện), khoá
  (ổ khoá vàng), Cửa hàng (mái hiên sọc đỏ trắng), quay lại (mũi tên trắng), mở danh sách (mũi tên xám nhỏ). Thay icon Material ở HUD,
  thanh booster, banner chọn xe, bảng mở khoá / thắng / kẹt, màn hình chính,
  Cài đặt. Biểu tượng mới vẽ cùng cách, không dùng icon Material.
  **Icon trong bảng Cài đặt** (chủ dự án chọn kiểu A 2026-12-25): mỗi dòng
  một ô màu 16 × 16 cùng cỡ, hình trắng ở giữa: nhạc (tím), âm thanh (đỏ),
  ngôn ngữ (xanh dương), cảnh vật (xanh ngọc), hiệu ứng xe (xanh lá); nhạc
  / âm thanh tắt thì ô xám có dấu X. Dòng mới trong bảng cũng vẽ kiểu này.
- **Icon, splash**: `tools/generate_icons.py` (Pillow) dựng mọi ảnh từ một
  ảnh gốc `assets/branding/icon_source.png` (1024 × 1024, chủ dự án chọn
  2026-12-23): xe buýt vàng nghiêng 3/4 đang nhảy, ba khách giơ tay (nóc
  xe, hai cửa sổ), khói, lấp lánh, nền tia nắng xanh trời, cho cảm giác vui
  nhộn, năng động. Ảnh gốc chỉ trông giống pixel art (các "pixel" không nằm
  trên một lưới), nên **không chép thành sprite** (chép sẽ nhoè, đứt viền):
  script chỉ thu nhỏ (Lanczos), bo góc, đặt lên khung. Đổi logo thì thay
  ảnh gốc rồi chạy lại script. Adaptive icon: cả ảnh nằm ở lớp nền, rộng
  70/108 (xe trong vùng an toàn 66/108), vòng ngoài kéo dài các tia nắng
  ra lề; lớp trước để trống. Sinh
  icon Android (kèm adaptive icon), splash Android ≤ 11 và 12+ (nền tối
  `#2A2F36`, màu tối của app), logo `assets/branding/`.

## 7. Bố cục màn (layout)

- Layout của một màn gồm: kích thước bãi `w × h`, số cột khách `C`, số hàng
  khách hiện `R`, số chỗ đỗ `B`.
- **MVP**: một kiểu bố cục duy nhất (vùng khách trên, trạm giữa, bãi chữ nhật
  dưới). Layout **tính từ tham số độ khó** (mục 9), không cần file JSON vẽ tay.
- Trạm luôn vẽ đủ 7 khung (mở hoặc khoá, mục 4.10) giữa màn hình. Vì vị trí
  chỗ đỗ không ảnh hưởng luật (4.3), **cảnh tự chọn khung** cho xe: khung
  mở bên trái nhất chưa có xe nào trên màn hình (kể cả xe đang chạy tới);
  hết thì khung có xe đã đầy sắp đi (`BayPlaces`). Engine vẫn có số chỗ đỗ
  riêng của nó, chỉ dùng để đếm chỗ trống.
- **Sau MVP**: bãi có ô bê tông (hình bãi tự do), trạm hai phía, nhiều vùng
  khách. Khi đó layout thành dữ liệu JSON trong `assets/layouts/`.

## 8. Bộ sinh màn chơi

### 8.1. Xếp xe vào bãi

- Đặt ngẫu nhiên từng xe (độ dài 3 với xác suất `l3`, còn lại 2; nằm ngang
  hay dọc 50/50; hướng đầu xe ngẫu nhiên dọc trục) vào ô còn trống, tối đa
  6000 lần thử, tới khi đủ `n` xe. Không đủ thì thử lại từ đầu.
- **Bãi phải gỡ được**: lặp "bỏ mọi xe đang có đường ra" cho tới khi bãi
  trống. Còn xe mà không xe nào ra được (ví dụ hai xe chĩa mũi vào nhau) thì
  loại. Rút xe chỉ mở thêm đường, nên bãi gỡ được thì **lúc nào cũng còn ít
  nhất một xe đi được**.
- **Tỷ lệ xe bị chắn lúc đầu** ≥ `minBlocked` (núm độ khó): ít xe đi được
  ngay thì người chơi phải gỡ nhiều tầng.

### 8.2. Tô màu

- `n` xe chia đều cho `k` màu (xe thứ `i` nhận màu `i mod k`), rồi xáo ngẫu
  nhiên. Số khách mỗi màu = tổng sức chứa xe màu đó.

### 8.3. Sinh lời giải mẫu và cột khách

- **Lời giải mẫu (`solution`)**: mô phỏng một người chơi chơi thắng. Trạm giữ
  tối đa `conc` xe (núm độ khó, nhỏ hơn số chỗ đỗ `B`): còn chỗ thì lấy ngẫu
  nhiên một xe đang đi được trong bãi; trạm đủ `conc` xe thì cho một khách
  lên một xe ngẫu nhiên trong trạm (xe tới sớm nhất cùng màu nhận), xe đầy
  thì rời trạm. Ghi lại thứ tự lấy xe và **thứ tự khách lên xe**.
- **Cột khách**: lần lượt theo thứ tự khách lên xe, đặt mỗi khách lên đỉnh một
  cột ngẫu nhiên trong các cột đang thấp (cao không quá cột thấp nhất + 1).
  Như vậy trong mỗi cột, khách gần lề hơn luôn lên xe sớm hơn trong lời giải
  mẫu, nên khách cần lên luôn đã ở ô lề đúng lúc.
- `B − conc` chỗ đỗ còn lại là **chỗ dư** cho xe chắn đường và cho sai lầm.

### 8.4. Kiểm tra có ít nhất một cách thắng

- **Chơi lại lời giải mẫu bằng chính engine** (luật 4.2–4.4, gồm luật đón
  khách theo hàng): phải thắng. Không thắng (vì luật đón khách của engine khác cách mô
  phỏng ở 8.3) thì loại seed. Không cần tìm kiếm như solver cũ.
- Booster và hồi sinh **không** tính vào cách thắng.
- **Chấm độ khó bằng chơi ngẫu nhiên**: chạy 300 lượt chạm ngẫu nhiên (mỗi lượt
  chọn đều một xe đang đi được) với bộ sinh số cố định; tỷ lệ thắng phải nằm
  trong khoảng mục tiêu của màn (mục 9), không thì thử seed kế tiếp.
- **Không có bẫy khoá** (chủ dự án báo thử thách 24/12/2026 kẹt khi trạm còn
  trống 3 chỗ): khách cầm chìa / thẻ cần xe màu X, mà các xe màu X còn lại
  đều nằm sau chính khoá / barie đó. `LockTrapCheck` chơi thử mỗi khoá và
  barie lúc đặt, mở đủ 7 chỗ đỗ: 60 lượt chạm ngẫu nhiên, cộng 24 lượt cho
  mỗi khoá / barie cố giữ nó đóng lâu nhất có thể. Có lượt nào kẹt vì khoá
  hay barie thì đổi khách cầm (tối đa 4 khách), rồi đổi xe / cạnh. Đây là
  chơi thử chứ không phải chứng minh, nên bẫy rất hiếm vẫn có thể lọt.
  Kẹt vì trạm đầy vẫn là cách thua bình thường.
- **Màn 1**: thử **mọi thứ tự chạm** hợp lệ (7 xe, vài nghìn thứ tự), thứ tự
  nào cũng phải thắng.
- Thực tế bản thử: sinh một màn 34 xe mất khoảng 20–300 ms trên trình duyệt.
  Bản Dart (giai đoạn 9): sinh một màn 5–30 ms, tìm seed đạt (gồm 300 lượt
  chơi bừa) 5–65 ms; `build_seeds` cho 1000 màn khoảng 20 giây.
- Mỗi seed thử tối đa 400 lần xếp bãi (`LevelGenerator.maxAttempts`); seed
  không ra màn nào thì bỏ qua. `SeedFinder` thử seed 0, 1, 2… tối đa 1500
  seed (11d-1: trước là 400; với 4 chỗ đỗ, màn sau màn 150 hiếm khi đạt
  khoảng thắng khi chơi bừa, 400 seed không đủ cho vài màn).

### 8.5. Seed, đóng băng màn và phiên bản bộ sinh

- **Màn N dựng lại từ `(N, phiên bản bộ sinh, seed)`.** Tool
  `tools/build_seeds.dart` chạy trên máy dev: sinh, kiểm tra (8.4), chấm độ
  khó, rồi lưu **seed đã đạt** của từng màn vào `assets/levels/seeds.json`
  (mỗi màn một con số). Trong app, dựng màn từ seed không cần kiểm lại.
- Màn vượt quá danh sách seed: sinh và kiểm ngay trên máy (vài trăm ms),
  chuẩn bị sẵn trong isolate khi người chơi đang chơi màn trước. Vì tất định
  nên mọi máy vẫn ra cùng màn.
- **Màn đã phát hành thì đóng băng.** Bộ sinh có số phiên bản; muốn cải tiến
  thì phiên bản mới chỉ áp dụng từ màn K trở đi, code phiên bản cũ giữ nguyên.
  **Bảng tham số độ khó đóng gói trong app, không đặt qua Remote Config.**
- **Golden test**: CI so mã băm của màn 1–1000 với file đã lưu; đổi nhầm màn
  là CI đỏ.
- Bộ sinh bãi xe bắt đầu lại từ **phiên bản 1** (bộ sinh của lối chơi cũ chưa
  phát hành nên xoá hẳn, không cần giữ).
- Màn vẽ tay (màn giới thiệu cơ chế mới) là JSON trong `assets/levels/`,
  **ghi đè** màn sinh tự động ở đúng số màn đó.
- Mọi sự kiện phân tích gửi kèm `levelNumber` và phiên bản bộ sinh.
- Định dạng: `seeds.json` = `{"generatorVersion": 1, "seeds": [0, 3, …]}`
  (phần tử N−1 là seed của màn N, `null` là màn vẽ tay). Màn vẽ tay
  `level_<N>.json`: `width`, `height`, `bayCount`, `seed`, danh sách xe
  `{x, y, length, heading, color}` (id là thứ tự trong danh sách), cột khách
  là chuỗi chữ cái theo màu `r b y g p o` tính từ lề ra. Mã băm: FNV-1a 32
  bit trên toàn bộ nội dung màn, lưu ở `test/golden/level_hashes.txt`.
- **Phiên bản 2** (0.6.0): như phiên bản 1, thêm xe "?" từ màn 30 (mục
  4.11). Seed giữ nguyên vì xe "?" không đổi cách chơi; `dart run
  tools/build_seeds.dart --hashes-only` đóng dấu phiên bản mới vào
  `seeds.json` và ghi lại mã băm mà không tìm lại seed.
- **Phiên bản 3** (0.6.0): như phiên bản 2, thêm xe khoá từ màn 35 (mục
  4.12) bằng `Rng` riêng sau xe "?"; seed giữ nguyên, chỉ màn có khoá đổi
  mã băm (`--hashes-only`).
- **Phiên bản 5** (0.9.0): như phiên bản 4, nhưng không đặt khoá / barie có
  bẫy (mục 8.4). Seed, bãi và cột khách giữ nguyên; từ màn 35 đổi chỗ khoá,
  barie, chìa, thẻ (`--hashes-only`). Dựng một màn tốn thêm khoảng 50 ms
  trên máy dev, chạy trong isolate.
- **Trước khi phát hành lần đầu** được sửa bộ sinh và chạy lại
  `tools/build_seeds.dart` thoải mái (chưa ai chơi). Đổi luật đón khách thì
  **bắt buộc chạy lại tool** để kiểm lại mọi seed.

## 9. Độ khó & tiến trình

- Không có lựa chọn mức độ khó: **một chuỗi màn duy nhất**, độ khó tăng dần
  theo bảng tham số. Từ khoảng màn 30, cứ vài màn mở một cơ chế mới (mục 4.9)
  để người chơi không chán.
- **Màn 1 bấm bừa cũng thắng** (mục 8.4). **Từ màn 2 vào thẳng luồng chơi.**

Bảng tham số ban đầu (lấy từ bản thử, chỉnh lại theo số liệu chơi thật):

| Màn | Bãi | Xe | Màu | Chỗ đỗ `B` | `conc` | Xe dài 3 | Bị chắn lúc đầu | Cột khách | Thắng khi chơi bừa |
|---|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| 1 | 6 × 6 | 7 | 2 | 4 | 2 | 15% | ≥ 30% | 6 | 100% |
| 2–5 | 7 × 8 | 10–14 | 3 | 4 | 2 | 20% | ≥ 40% | 8 | ≥ 80% |
| 6–10 | 9 × 9 | 16–22 | 4 | 4 | 3 | 25% | ≥ 50% | 10 | 50–85% |
| 11–20 | 10 × 10 | 24–30 | 5 | 4 | 3 | 25% | ≥ 55% | 10 | 30–65% |
| 21+ | 11 × 11 | 30–36 | 6 | 4 | 3 | 25–30% | ≥ 60% | 12 | 15–45% |

- Số xe tăng đều trong mỗi nhóm (`DifficultyTable`): màn 2–5 là 10, 11, 12,
  14; màn 6–10 là 16, 17, 19, 20, 22; màn 11–20 từ 24 lên 30; từ màn 21 số xe
  quay vòng 30 → 36 và tỷ lệ xe dài 3 quay vòng 25 → 30% để hai màn liền nhau
  khác nhau.
- Số đo 1000 màn trong `seeds.json` (phiên bản 1, 4 chỗ đỗ, đón khách theo
  hàng từ 11d-3, tỷ lệ thắng khi chơi bừa, thấp nhất / trung vị / cao
  nhất): màn 1: 100%; 2–5: 82 / 94 / 99%; 6–10: 50 / 72 / 76%; 11–20: 31 /
  41 / 64%; 21–1000: 15 / 20 / 45%; seed lớn nhất 154 (khi còn 5 chỗ và
  cột neo: 94 / 100 / 100, 69 / 78 / 84, 30 / 47 / 63, 15 / 25 / 45). Với 4 chỗ, màn ngẫu nhiên từ màn 21 thường chỉ thắng 0–5%
  khi chơi bừa; seed đạt khoảng 15–45% hiếm hơn nhiều. Nếu chơi thử thấy
  quá khó thì giảm số màu / số xe ở các nhóm cuối (chủ dự án quyết).

- Hiện 6 hàng khách gần lề ở mọi màn.
- Số đo bản thử (300 lượt chơi bừa): màn mẫu 1 / 2 / 3 / 4 / 5 thắng 100% /
  98% / 72% / 35% / 21%.
- **Không có màn khó định kỳ trong chuỗi màn chính** (chủ dự án chốt
  2026-12-24): nâng thành **thử thách hằng ngày** (chủ dự án duyệt mockup
  2026-12-24, ảnh trong `daily-challenge/` của project):
  - **Màn**: mỗi ngày lịch một màn ngoài chuỗi chính (không đổi số màn,
    không đụng `seeds.json` và golden test). Engine coi ngày `d` (số ngày
    từ 1970-01-01 theo lịch máy) là màn số `1000000 + d` (`DailyLevel`):
    tham số nhóm màn khó (từ màn 21), seed tìm ngay trên máy bằng
    `SeedFinder` (đo trên máy tính: 20 ms tới 1 giây), offline, mọi máy
    cùng màn. Màn thử thách không đóng băng như chuỗi chính: đổi bộ sinh
    thì màn của các ngày sau đổi theo. Cơ chế mới (4.9) vào thử thách khi
    có.
  - **Mở từ màn 10**. Nút là ô vuông icon lịch cạnh nút Chơi, hiện ngay
    từ đầu: trước màn 10 nút xám có ổ khoá, chạm thì báo "Thử thách hằng
    ngày mở ở màn 10" (chủ dự án chốt 2026-12-25: ẩn hẳn thì người chơi không
    biết có tính năng); từ màn 10 nút xanh, **chấm đỏ khi hôm nay chưa
    giải**.
  - **Màn lịch** của tháng hiện tại (tuần bắt đầu thứ Hai): ngày đã giải
    hiện **ngôi sao** (icon `star_rounded` của Flutter, không pixel: chủ dự
    án thấy sao pixel không đẹp), ngày bỏ lỡ hiện số như thường, ngày chưa
    tới khoá, hôm nay có nhãn "Hôm nay". Ngày sẽ chơi có viền cam nhấp
    nháy: **hôm nay nếu chưa giải, không thì ngày chưa giải gần nhất trước
    đó trong tháng** (chơi bù, chỉ trong tháng). Nút **Chơi · Ngày N** ở
    dưới, nhãn `+20 xu` gắn chéo ở góc; hết ngày trống thì nút xám "Đã
    hoàn thành thử thách".
  - **Thưởng**: mỗi ngày giải xong **+20 xu**, kể cả ngày chơi bù; nút x2
    xem quảng cáo có thưởng như màn thường. Thua thì chơi lại tuỳ ý,
    booster và hồi sinh như màn thường; không có quảng cáo xen kẽ khi rời
    màn thắng. Màn thắng có nút **Về lịch** thay "Màn tiếp": về lịch thì ô
    ngày vừa giải **phồng lên, bắn tia, thành sao**, rồi viền nhảy sang
    ngày trống kế tiếp.
  - **Cúp tháng**: thanh sao trên lịch có 3 mốc, **đồng 10 sao, bạc 20
    sao, vàng khi đủ sao mọi ngày của tháng** (28–31 tuỳ tháng; chủ dự án
    muốn "full tháng sao", đặt cứng 31 thì tháng ngắn không bao giờ đạt).
    Nút cúp trên lịch mở **bộ sưu tập cúp**: tổng số cúp từng loại và một
    thẻ cho mỗi tháng đã chơi.
  - **Lưu**: ngày đã giải của mỗi tháng là một dãy bit trong
    `Inventory.received` (`daily_challenge_<yyyymm>`, bit `n - 1` là ngày
    `n`), ghi cùng một lần với 20 xu: không mất sao, không nhận xu hai
    lần, không cần box mới. Dãy bit chỉ tăng nên hợp luật "chỉ đếm lên".
  - **Chống chỉnh giờ**: lịch máy lùi về trước ngày đã giải muộn nhất thì
    không có ngày nào để chơi cho tới khi qua lại ngày đó. Chỉnh giờ tới
    chỉ mượn trước ngày sau (như quà hằng ngày).
  - Analytics `daily_challenge_start`, `daily_challenge_win` (kèm ngày
    trong tháng và việc có phải chơi bù không).

## 10. Kiếm tiền & dữ liệu

- **Quảng cáo có thưởng**: hồi sinh lần đầu mỗi màn (thêm 1 chỗ đỗ, mục 4.6),
  nhân đôi xu khi thắng.
- **Kinh tế (giai đoạn 5, mặc định trong `EconomyConfig`, Remote Config ghi
  đè được ở giai đoạn 7)**: thắng màn **+10 xu** (xem quảng cáo nhân đôi);
  mỗi booster **100 xu** khi hết; hồi sinh sau lần đầu **150 xu**; mở một
  chỗ khoá **100 xu**, không đủ thì xem quảng cáo (mục 4.10). Booster
  **mở dần**: Cẩu Xe từ màn 3, Xáo Màu từ màn 7 (mục 4.7);
  mở ra **tặng 2** cái (người chơi vượt qua mốc mà chưa nhận thì nhận bù).
- **Quà hằng ngày** (điểm danh, `DailyRewards`): mỗi ngày lịch của điện
  thoại nhận một lần, vòng **7 ngày chỉ có xu**: 10, 10, 20, 20, 30, 35,
  rồi ngày 7 là **50 xu**; hết ngày 7 quay lại ngày 1. Một vòng 175 xu (350
  nếu ngày nào cũng nhân đôi), ít hơn xu thắng màn của một tuần chơi đều
  (chủ dự án chốt 2026-12-24 để chống lạm phát xu; trước là 250 xu + 4
  booster, khoảng 650 xu theo giá booster).
  **Điểm danh theo chuỗi: lỡ một ngày là quay lại ngày 1** (chủ dự án chốt
  2026-12-22: quà các ngày sau càng giá trị, giữ chuỗi mới được quà lớn).
  Bảng tự hiện ở màn hình chính khi còn quà hôm nay, từ khi đã thắng màn 1
  (lần mở app đầu vào thẳng màn chơi); đóng bảng thì để dành quà tới lần
  sau. Nút hộp quà góc trên trái màn hình chính (chấm đỏ khi còn quà) mở
  lại bảng bất cứ lúc nào; ngày đã nhận vẫn hiện quà, có dấu tick pixel. Nút **"Nhận x2"** xem quảng cáo có thưởng (vị trí
  `daily_reward`) để nhân đôi quà (`DailyPrize` vẫn chở được booster,
  booster cũng nhân đôi, nhưng bảng mặc định chỉ có xu). Booster chưa mở vẫn được
  cộng vào kho. Ngày lùi về trước lần nhận gần nhất (chỉnh giờ máy) thì
  không cho nhận tới khi qua ngày đó. Xu và booster được lưu trước, rồi mới
  ghi đã nhận, để tắt app giữa chừng không mất quà.
- Bản không có quảng cáo (web, iOS chưa làm) cho thưởng ngay. Quảng cáo
  có thưởng chưa tải xong thì báo "Quảng cáo chưa sẵn sàng", không cho
  thưởng.
- **Quảng cáo xen kẽ** khi bấm "Màn tiếp" ở thẻ thắng: **không hiện sau màn
  1–3**, từ màn 4 thì **cứ 2 màn thắng một lần**, cách nhau **ít nhất 60
  giây** (tính từ lúc mở app với lần đầu). Quảng cáo có thưởng không tính.
  Cả ba con số đặt qua Remote Config. Gói không quảng cáo tắt quảng cáo xen
  kẽ, giữ quảng cáo có thưởng (người chơi tự chọn xem).
- **Cửa hàng là màn hình riêng** (`ShopScreen`, mở từ nút Cửa hàng ở màn
  hình chính và nút xu trên HUD; nút mũi tên / Back quay lại): nền tối,
  mỗi sản phẩm một thẻ pixel (icon, tên, mô tả, thứ có trong gói, nút giá
  rộng hết thẻ), Premium đầu tiên trên thẻ vàng. Sản phẩm là enum
  `ShopProduct` (mã Play, mua nhiều lần hay không); thêm sản phẩm = thêm
  một giá trị enum + chữ trong `shop_product_labels.dart` + mã trên Play
  Console. Nút giá theo `ShopOfferStatus`: có giá thì hiện giá; đang hỏi
  store thì `…`; store không có giá (chưa khai báo trên Play Console, hoặc
  không bán ở nước đó) hay máy không có store thì nút xám **"Sắp có"**,
  kèm một dòng giải thích trên đầu. Đã mua Premium thì thẻ không có nút,
  cạnh chữ "Premium" có thẻ xanh **"Đã kích hoạt"** (`shopActive`). Thẻ
  Premium không có dòng mô tả dưới tên (bỏ "Mua một lần, dùng mãi mãi"
  2026-12-24; bảng Premium vẫn giữ). Tiêu đề màn hình chỉ có chữ, không có
  icon Cửa hàng.
  Mở màn hình là hỏi lại giá. Chạm chỗ VIP trong màn chơi vẫn mở bảng
  Premium.
- **Cửa hàng chia 4 tab** (chủ dự án chọn mockup A 2026-12-25; `ShopTab`,
  `ShopTabBarWidget`), thanh tab ở **đáy màn hình** cho gần ngón cái, mỗi
  tab một icon và một tên ngắn, tab đang mở trên nền vàng. Mở cửa hàng là
  vào tab đầu:
  - **Ưu đãi**: Premium, Gói booster, rồi **Ưu đãi tuần cuối cùng**. Tab có
    **chấm đỏ** khi ưu đãi tuần chưa mua.
  - **Booster**: x1 và Combo x3, mua bằng xu.
  - **Xe**, **Khách**: skin (`SkinTabWidget`). Trên cùng là **khung xem
    thử** (`SkinStageWidget`), dưới khung là tên và một nút (giá / "Dùng" /
    "Đang dùng"), rồi lưới thẻ nhỏ 3 cột. Chạm thẻ chỉ đổi skin trên khung,
    **không mua**; mua hay dùng bằng nút trên khung. Lúc mở, khung chiếu
    skin đang dùng.
  - Khung xe (chủ dự án chốt 2026-12-25, thay đường chạy vòng;
    `StageDrive`), màu nền như trong màn chơi: bên trái là bãi đỗ 4 × 3 ô có
    3 xe (hai xe 3 ô, một xe 2 ô). Khung chỉ cao 112 px và thẻ skin 110 px
    để chừa chỗ cho nhiều skin (chủ dự án yêu cầu thu chiều cao). Xe đỏ 2 ô nổ máy như lúc chờ xe khác (đèn pha
    sáng, tên lửa lửa nhỏ), rồi chạy sang phải qua hai khúc cua và ra khỏi
    khung, với đúng hiệu ứng khi chạy của skin. Xe ra khỏi khung thì chu
    trình lặp lại từ đầu.
  - **Xe đua F1 trong cửa hàng** (thẻ skin và xe đỏ chạy thử) luôn vẽ như
    khi ra đường: có tay đua, không có mũi tên
    (`SkinPreviewPainter.arrowOn`). Hai xe đỗ vẫn có mũi tên như trong bãi.
  - Khung khách: 6 khách đủ 6 màu đứng một hàng, nhảy lần lượt. Máy
    tắt hiệu ứng chuyển động thì khung đứng yên; tắt "Hiệu ứng xe" trong Cài đặt
    thì xe trên khung cũng không có hiệu ứng, đúng như trong bãi.
- **IAP** (Google Play): `remove_ads`, hiện tên
  **Premium** (một lần, bỏ quảng cáo xen kẽ + chỗ đỗ VIP vĩnh viễn, mục
  4.10; mở cả từ chỗ VIP trên trạm; khôi phục khi cài lại, thu hồi khi
  hoàn tiền; **tặng ngay 500 xu** khi mua, chủ dự án chọn 2026-12-24,
  `premiumCoins`: lúc mua tăng `premiumCoinGifts` trong `busloop_premium_v1`;
  khôi phục khi cài lại không tặng thêm) và
  `booster_pack` (mua nhiều lần: 3 mỗi loại booster + 300 xu). Gói đã trả
  tiền được đếm vào `packsBought` trước, để không mất khi app tắt giữa
  chừng. Cộng ngay khi Play giao hàng, ở màn hình đang mở (`ShopRewards`:
  màn hình chính, cửa hàng hay màn chơi), đúng một lần nhờ bộ đếm "đã cộng"
  trong kho (mục 3.3). Skin xe bán bằng xu, xem mục Skin xe bên dưới.
- **Cửa hàng xu** (chủ dự án chốt 2026-12-24; `CoinShop`, `CoinItem`):
  ưu đãi tuần cuối tab Ưu đãi, còn lại ở tab Booster, **mỗi món một hàng** (thẻ pixel): bên trái icon và
  tên ghi rõ món (`x1 Cẩu Xe`, `Combo x3 Xáo Màu`), bên phải nút giá xu
  (số Nunito). Món có giảm giá thì thẻ đỏ `-N%` ở góc trên phải. Số xu
  đang có ở góc phải thanh trên cùng của cửa hàng. Thứ tự:
  - **Ưu đãi tuần** (thẻ vàng, `-50%`): 1 Cẩu Xe + 1 Xáo Màu, **100 xu**,
    mua **một lần mỗi tuần lịch** của điện thoại (thứ Hai đến Chủ nhật);
    đã mua thì nút xám ghi "Đã mua".
  - **x1 Cẩu Xe**, **x1 Xáo Màu**: **100 xu** (`booster_price`, giá "chim
    mồi").
  - **Combo x3 Cẩu Xe**, **Combo x3 Xáo Màu**: **270 xu** (`-10%`).
  Chạm nút giá là mua ngay (không hỏi lại), tiếng xu và thông báo
  `+3 Cẩu Xe`; thiếu xu thì báo "Không đủ xu". Booster chưa mở vẫn mua
  được. **Chống chỉnh giờ** (game offline): lưu tuần của lần mua ưu đãi tuần
  gần nhất; tuần hiện tại phải lớn hơn tuần đó mới mua được. Lùi giờ không
  mua thêm được; chỉnh giờ tới tuần sau để mua sớm thì ưu đãi bị khoá tới
  hết tuần đó theo giờ thật, tức chỉ "mượn" ưu đãi của tuần sau, không có
  thêm. Ưu đãi tuần được ghi đã mua trước khi trừ xu, để tắt app giữa
  chừng không mua được hai lần. Nút Cửa hàng ở màn hình chính có **chấm
  đỏ** khi ưu đãi tuần chưa mua (từ khi Cẩu Xe mở, màn 3). Mở cửa hàng từ
  HUD thì quay lại màn chơi đọc lại kho.
- **Skin xe** (chủ dự án chốt 2026-12-25; `BusSkin`, `SkinShop`): chỉ
  bán bằng **xu**, không bán tiền thật. Tab "Xe" của cửa hàng,
  nút dưới khung xem thử: **Đang dùng** (xám), **Dùng** (đã mua), giá xu
  (chưa mua; thiếu xu thì báo "Không đủ xu").
  Chạm giá là mua ngay và dùng luôn. Có 3 skin:
  - **Thành phố**: xe gốc, miễn phí, mặc định.
  - **Tên lửa** (**1500 xu**): mũi tròn, cửa sổ tròn, vây nhỏ ở hai góc
    đuôi, ống xả có 2 đèn đỏ. Chóp mũi sắc đậm, thân ghép tấm: đường ghép
    và đinh tán sắc đậm, vệt sáng bên hông ngắt ở đường ghép. Không có mũi
    tên.
  - **Xe đua F1** (**2000 xu**): cánh gió trước sắc đậm của màu xe, bánh
    trước nhỏ sát thân, bánh sau to, cánh gió sau xám có 2 đèn đỏ. Có mũi
    tên như xe Thành phố. Bản đồ pixel do chủ dự án tự vẽ; bỏ buồng lái
    tối vì ở cỡ thật chỉ còn là một chấm đen (2026-12-25). Thân có
    nắp máy thon về đuôi, sống sáng và khe gió sắc đậm của màu xe, cả trong
    bãi lẫn ngoài đường. Ra khỏi bãi, hết mũi tên thì hiện thêm tay đua đội
    mũ trắng trong buồng lái (sát số ghế); trong bãi không vẽ tay đua vì mũ
    trắng sát mũi tên trắng nhìn rối.

  **Luật vẽ skin** (để tôn trọng luật màu xe): thân xe vẫn là đúng 6 màu
  (`fill`), chi tiết chỉ dùng sắc đậm (`dark`), sắc sáng (`fill` pha 35%
  trắng) của chính màu xe, hoặc màu trung tính (viền, xám, kính tối, trắng,
  đèn hậu đỏ như xe gốc); **không dùng màu nào trong 6 màu xe** cho chi
  tiết, vì một vây đỏ trên xe vàng sẽ bị nhầm là xe đỏ. Skin vừa khít
  khung sprite xe cũ (15 × `16 × length − 2` pixel), nên luật chơi, đường
  chạy và vị trí số ghế không đổi. Skin bỏ mũi tên chỉ khi **dáng xe đã
  cho thấy đầu xe** cả ban đêm (mũi nhọn, đuôi có ống xả như Tên lửa). Xe "?" của skin
  vẫn xám (thay `fill` / `dark` bằng xám), xe khoá vẫn phủ tối và viền
  hồng như cũ. Bóng xe theo đúng dáng skin. Xe chạy ở trang chủ chưa đổi
  theo skin.

  **Hiệu ứng khi chạy** (chủ dự án đề xuất 2026-12-25; `SkinTrails`,
  `SkinLightPainter`, `SkinTrailPainter`), chỉ là hình, không đổi luật:
  - **Thành phố**: chạm xe là bật đèn pha, tắt khi vào ô đỗ; ban đêm sáng
    hơn ban ngày. Hai đèn vẽ gộp thành một luồng, khúc giao nhau không
    sáng hơn hai bên.
  - **Tên lửa** (`RocketFirePainter`): phun lửa ở đuôi khi chạy tới; đứng
    chờ thì chỉ còn lửa nhỏ. Vào cua: lửa đuôi ngắn lại, tia khí trắng phụt
    ở hông mũi phía ngoài cua và hông đuôi phía đối diện, càng gắt càng
    dài. Lùi khỏi ô đỗ: tắt lửa đuôi, hai tia khí ở mũi phụt về phía trước.
  - **Xe đua F1**: bụi xám sau đuôi khi chạy tới; khúc cua để lại 2 vệt
    bánh, sau 3 giây thì mất (mờ dần trong giây cuối). Vệt đi theo tâm xe,
    vì đuôi xe dài văng rộng sẽ để lại vệt chéo nhau. Ban đêm vệt đổi sang
    xám xanh sáng, bụi sáng và đậm hơn, vì màu ban ngày chìm vào nền tối.

  **Dáng chạy riêng từng skin** (chủ dự án chọn 2026-12-26 sau các GIF;
  `BodySpring`, `SkinSway`): một lò xo kéo theo tốc độ rẽ của xe làm thân xe
  lệch khỏi đường chạy rồi về lại. Chỉ là chỗ **vẽ** thân xe
  (`SkinSway.bodyOf`); xe nối đuôi, tránh nhau và luật chơi vẫn tính theo
  `LotScene.poseOf`, nên đường chạy và tốc độ không đổi.
  - **Thành phố**: thân nặng, nghiêng ra ngoài cua rồi lắc nhẹ về chỗ. Bật
    xi-nhan cam phía sắp rẽ từ trước khúc cua 2,6 tile (`TurnSignals`,
    `SignalLampPainter`); lùi khỏi ô đỗ thì sáng đèn lùi trắng và nháy cả
    hai bên. Các đèn này vẽ trên thân xe.
  - **Xe đua F1**: drift. Mũi vào cua sớm, đuôi văng ra ngoài kèm khói lốp
    rồi bật thẳng lại; lùi khỏi ô đỗ thì quất đầu mạnh hơn.
  - **Tên lửa**: lơ lửng. Thân xoay trễ theo quán tính rồi bắt kịp; hơi
    nhấc khỏi mặt đường khi chạy, nhấc cao nhất khi lùi.

  Đuôi F1 và Tên lửa có thể lấn nhẹ qua hàng rào hay xe bên cạnh trong khúc
  cua (chủ dự án đã xem và chọn mức này). Khung thử trong cửa hàng chạy cùng
  dáng.

  Hiệu ứng trên mặt đường vẽ **dưới** mọi xe và khách, để ánh sáng không
  làm lệch màu xe khác. Xe do Cẩu Xe nhấc không có hiệu ứng. Số vệt bánh
  tối đa `SkinTrails.maxMarks`. Người chơi tắt được bằng công tắc "Hiệu ứng
  xe" trong Cài đặt (`busEffects` trong `busloop_settings_v1`, mặc định
  bật): tắt là mất ngay, kể cả bụi, vệt bánh đang có và dáng chạy riêng.

  **Lưu**: mua = một lần `Wallet.update` trừ xu và ghi `received`
  `bus_skin_<tên>` = 1, nên không bao giờ trừ xu mà không có skin, cũng
  không mua hai lần. Skin đang dùng là `busSkin` trong cài đặt (không có
  hoặc không biết thì là Thành phố; skin chưa mua cũng về Thành phố). Đặt
  tên `bus_skin_*` để sau này thêm skin khách (`passenger_skin_*`) cùng
  cách. Giá trong `EconomyConfig.skinPrices` (Remote Config chưa đè).
  Analytics: `coin_shop_buy` với `item` `bus_skin_rocket` /
  `bus_skin_raceCar`.
- **Skin khách** (chủ dự án chốt 2026-12-25; `PassengerSkin`,
  `SkinShop`, `SkinShelf`): cũng chỉ bán bằng **xu**. Tab "Khách"
  của cửa hàng, cùng khung xem thử, thẻ và nút như tab "Xe". Có 3 skin:
  - **Mặc định**: khách gốc, miễn phí.
  - **Phi hành gia** (**800 xu**): mũ kính trắng thấp có kính tối, bộ đồ
    màu khách, găng tay và khoá kéo trắng.
  - **Tay đua** (**800 xu**): mũ bảo hiểm màu khách có sọc trắng và kính
    tối rộng, bộ đồ đua màu khách có khoá kéo trắng, găng xám.

  **Luật vẽ**: cùng lưới 16 × 16 và cùng chân như khách gốc; áo / bộ đồ
  luôn là màu khách (`fill` / `dark`) và **phủ ít nhất bằng khách gốc**,
  để cột khách vẫn đọc ra màu ngay; chi tiết chỉ dùng màu trung tính
  (viền, trắng, xám, kính tối), không dùng 6 màu xe. Mũ kính trắng của
  Phi hành gia là ngoại lệ của luật "đồ của khách không trắng" (mục 6.2)
  vì có viền đen và nhỏ hơn nửa người. Chìa / thẻ từ vẫn lơ lửng trên
  đầu như cũ. Mùa đông: khách đội mũ bảo hiểm (`PassengerSkin.helmet`)
  không đội mũ len / mũ Noel, vẫn khoác áo và quàng khăn. Khách ở trang
  chủ và trong thẻ "Cơ chế mới" vẫn là khách gốc.

  **Lưu**: như skin xe, `received` `passenger_skin_<tên>` = 1 trong cùng
  lần trừ xu, đang dùng là `passengerSkin` trong cài đặt (không có, không
  biết hoặc chưa mua thì là Mặc định). Giá trong
  `EconomyConfig.passengerSkinPrices`. Analytics: `coin_shop_buy` với
  `item` `passenger_skin_astronaut` / `passenger_skin_racer`.

  **Giáng sinh không phải skin**: trang trí mùa (mục 6.2) tự bật cho mọi
  người, chồng lên skin đang dùng, không bán trong cửa hàng.
- **Firebase Analytics ngay từ đầu**: `level_start`, `level_win`, `jam`,
  `revive` (`paid_with` ad / coins), `bay_open` (mở chỗ khoá, `paid_with`),
  `booster_use`, `daily_reward` (`day` 1–7, `doubled` 0 / 1),
  `coin_shop_buy` (`item` crane / recolor / craneCombo / recolorCombo / weeklyPack / bus_skin_rocket / bus_skin_raceCar / passenger_skin_astronaut / passenger_skin_racer, `price`), `ad_shown`
  (theo vị trí),
  `ad_impression` (doanh thu từng lượt hiển thị); sự kiện màn kèm
  `level_number`, `generator_version`, `seconds` (thời gian thật trên màn,
  engine không có thời gian) và `taps` (số lần chạm xe đi được);
  `level_start` kèm `vip` (0 / 1).
- **Remote Config chỉ cho quảng cáo, giá và kinh tế**, không cho bảng độ khó
  (mục 8.5), không cho màn mở booster và không cho bảng quà hằng ngày. Khoá: `win_coins`,
  `win_ad_multiplier`, `booster_price`, `revive_price`, `bay_price`, `unlock_gift`,
  `pack_boosters`, `pack_coins`, `premium_coins`, `combo_boosters`, `combo_price`,
  `weekly_boosters`, `weekly_price`, `interstitial_first_level`,
  `interstitial_every_wins`, `interstitial_min_seconds`; mặc định đóng gói
  trong app lấy từ `EconomyConfig` / `InterstitialPolicyConfig`. Giá trị tải
  về áp dụng từ lần mở app sau (giá không đổi giữa chừng).
- **Thông báo cập nhật** (Google Play In-App Updates, `lib/update/`,
  chỉ Android, chỉ app cài từ Play): kiểm tra một lần mỗi lần mở app, sau
  khi cửa hàng và quảng cáo đã khởi động.
  - Mặc định **linh hoạt**: Play hiện hộp thoại của Play, người chơi đồng ý
    thì tải ngầm trong lúc chơi. Tải xong, **màn hình chính** hiện bảng pixel
    "Có bản mới!" với "Khởi động lại" và "Để sau" (không bao giờ hiện giữa
    màn chơi: đợi người chơi quay về màn hình chính). "Để sau" thì bản đã
    tải được cài ở lần mở app sau, và lần mở sau hỏi lại.
  - Người chơi từ chối ở hộp thoại của Play: **không hỏi lại bản đó trong 3
    ngày**; bản mới hơn thì hỏi ngay.
  - **Bắt buộc** (Play che màn hình tới khi cài xong) khi bản phát hành có
    độ ưu tiên **≥ 4**. Độ ưu tiên (0–5) chỉ đặt được qua Play Developer API
    lúc tải bản lên, không có trên Play Console: biến môi trường
    `IN_APP_UPDATE_PRIORITY` của `play_upload.py` (mặc định 0). Chỉ dùng cho
    lỗi nặng.
- **Project Firebase riêng** cho Rumbus (không dùng chung
  `chess-app-chauvb` với ba game trước): Analytics và Remote Config gắn với
  cả project, dùng chung sẽ lẫn số liệu và tham số, và không chuyển app sang
  project khác được. Chưa có `android/app/google-services.json` thì app vẫn
  chạy, chỉ không có Firebase.

## 11. Lộ trình

Mỗi giai đoạn là một hoặc vài pull request vào `main`. Chỉ sang giai đoạn sau
khi giai đoạn trước đã merge và test pass. Giai đoạn 2–6 làm cho lối chơi cũ;
phần nào còn dùng được ghi rõ trong Backlog.

| # | Giai đoạn | Nội dung | Xong khi |
|---|---|---|---|
| 0 | ✅ **Chốt quy tắc** | File này, `CLAUDE.md`, `README.md` | Chủ dự án duyệt |
| 1 | ✅ Khởi tạo dự án | `flutter create`, `.fvmrc`, `pubspec`, lint, CI, `Branch name`, `check_conventions`, `release_notes/`, script Play | CI xanh trên project rỗng |
| 2 | ✅ Lõi engine (lối chơi cũ) | Vòng xe, giãn cách, nhập làn, đón khách khi chạy qua | Thay bởi giai đoạn 8 |
| 3 | ⛔ Prototype Flame (lối chơi cũ) | Phần code đã xong; phần chơi thử trên máy thật bỏ vì đổi lối chơi | — |
| 4 | ✅ Bộ sinh + solver (lối chơi cũ) | Rải cụm, solver bằng simulation, `seeds.json`, golden test | Thay bởi giai đoạn 9 (giữ cách làm seed + golden) |
| 5 | ✅ Gameplay đầy đủ | Booster, kẹt / hồi sinh, thắng, lưu tiến độ, kho booster, xu | Giữ phần lưu trữ, kinh tế, `PlayCubit`; đổi lệnh booster ở giai đoạn 8 |
| 6 | ✅ Pixel art & âm thanh | Sprite 6 màu, hiệu ứng, âm thanh, rung | Giữ âm thanh, bảng màu, ký hiệu, sprite khách; xe vẽ lại ở giai đoạn 10 |
| 7 | 🟡 Kiếm tiền & dữ liệu | Quảng cáo, IAP, Analytics, Remote Config, Crashlytics, App Distribution | Code xong, bản thử đã lên App Distribution, đã có ID AdMob thật; còn sản phẩm IAP trên Play |
| 8 | ✅ **Engine bãi xe** | Model (bãi, xe, cột, trạm), `tapBus`, đón khách theo cột neo, kẹt / thắng, sự kiện, 3 booster + hồi sinh mới | Test từng luật và từng booster; một màn chơi trọn bằng test |
| 9 | ✅ **Bộ sinh bãi xe** | Xếp xe, tô màu, lời giải mẫu, cột khách, kiểm tra cách thắng, chấm độ khó bằng chơi bừa, bảng tham số, `build_seeds`, golden test | Sinh ổn định theo seed, tỷ lệ thắng khi chơi bừa đúng bảng mục 9 |
| 10 | ✅ **Màn chơi mới** | Flame: bãi, trạm, vùng khách, xe chạy theo đường, hoạt cảnh mục 4.8, sprite xe mới; nối lại HUD, booster, thẻ, xu, quảng cáo, analytics; xoá engine và phần vẽ cũ | Chơi liên tục nhiều màn trên máy thật, chủ dự án duyệt cảm giác |
| 11 | 🟡 Hoàn thiện | 15 ngôn ngữ (✅ 11a), màn hình chính, cài đặt (rung, ngôn ngữ) (✅ 11b), font pixel, icon, splash (✅ 11c), trạm có chỗ khoá / VIP và mũi tên trên xe (11d), trang store (11e) | Sẵn sàng close testing |
| 12 | ⬜ Phát hành | Kiểm tra nhãn hiệu tên, `Store build` | Bản store |
| 13 | ⬜ Cơ chế trước 1.0 | Làm trong 14 ngày thử kín: thử thách hằng ngày, xe "?", khoá + chìa, barie, luật kẹt mở rộng (mục 4.9, 4.11, 4.12, 9); chỉnh độ khó theo số liệu thử kín, chạy lại `build_seeds` lần cuối | Bản 1.0.0, màn đóng băng |
| 14+ | ⬜ Mở rộng | Nhà xe, cổng không gian, khách đổi cột, đoàn khách, trang trí mua bằng xu, sự kiện mùa, lưu đám mây… | Theo số liệu phân tích |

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

- ✅ Giai đoạn 8 (busloop#13, `feat/lot-engine`): engine cũ chuyển vào
  `lib/engine/legacy/`. Engine bãi xe: `model/` (`Heading`, `Bus`, `Lot` với
  `blockerOf` / `freeBuses`, `Column`, `ParkedBus`, `Station` với cột neo và
  tối đa 7 chỗ), `level/LevelSpec` (kiểm luật 4.1), `rules/` (`Board.tapBus`
  / `sendToStation` / `addBay` / `copy`, `Boarding`, `Outcome`,
  `BoardStatus`, sự kiện `BusParked`, `PassengerBoarded`, `BusLeft` (combo),
  `BayAdded`, `BusesRecolored`, kết quả chạm `TapBlocked`, `TapStationFull`,
  `TapAccepted`), `commands/` (`CraneCommand`, `ExtraBayCommand`,
  `ReviveCommand`, `RecolorCommand`, `BoosterKind`). Test: xe chắn đầu tiên,
  trạm đầy, chỗ đỗ trái nhất, đón khách (xe tới trước, cột gần cột neo, trái
  khi bằng, cột tụt), xe đầy rời đi, combo, kẹt, thắng, từng booster, hồi
  sinh, tất định, một màn chơi trọn. App vẫn chạy engine cũ.

- ✅ Giai đoạn 9 (busloop#14, `feat/lot-generator`): `generator/`
  (`GeneratorParams`, `DifficultyTable`, `LotBuilder` (xếp xe, bãi gỡ được,
  tỷ lệ xe bị chắn), `ReferenceSolution`, `ColumnBuilder`, `LevelGenerator`
  phiên bản 1), `difficulty/` (`SolutionCheck`, `RandomPlay`,
  `EveryOrderCheck`, `SeedFinder`), `level/` (`SeedList`, `LevelSpecCodec`
  cho màn vẽ tay, `LevelHash`, `LevelSource`). `tools/build_seeds.dart` viết
  lại: `assets/levels/seeds.json` và `test/golden/level_hashes.txt` mới cho
  1000 màn. Màn của lối chơi cũ chuyển sang `assets/levels/legacy/` (app vẫn
  đọc ở đó tới giai đoạn 10). Test: bảng tham số, xếp bãi, lời giải mẫu, cột
  khách, tất định, chơi bừa, mọi thứ tự màn 1, golden 1000 màn.

**Đang làm (🟡)**

- ✅ Giai đoạn 10 (busloop#15, `feat/lot-play-screen`): `lib/game/` viết
  lại: `LotGame` (chạm gửi cho engine, Cẩu Xe chờ chọn xe), `LotComponent`,
  `layout/SceneLayout` (zoom theo bội số 16 px, căn giữa dọc),
  `motion/` (`PathTrack` bo cua, `RoutePlanner`: xe ra bãi theo hướng đầu
  xe, chạy đường vòng tới chỗ đỗ, lùi ra chạy đi, cẩu xe), `scene/`
  (`LotScene` phát lại sự kiện: xe xuất phát cách nhau 0,26 s, xe mới chờ
  xe cũ rời chỗ đỗ, khách nhảy lần lượt 0,11 s, cột tụt, ĐẦY / COMBO xN,
  trạm thêm chỗ thì xe trượt sang chỗ mới; thẻ kết quả chỉ hiện khi cảnh
  đã xong), `painters/`, sprite xe 1 × 2 / 1 × 3 (ghế trên nóc, ký hiệu
  thẳng đứng). Màn chơi: HUD "Khách còn x / y", thanh booster mới (Cẩu Xe,
  +1 Chỗ Đỗ, Xáo Màu, `PlayBoosters`), thẻ kẹt mới (hồi sinh = +1 chỗ đỗ,
  hết khi đủ 7 chỗ), viền trạm vàng / cam / đỏ. Analytics `seconds` đo
  bằng thời gian thật. `Settings` bỏ `speed`. Xoá engine, màn, golden và
  painter của lối chơi cũ, `PrototypeTuning`. Phiên bản 0.2.0, ghi chú
  phát hành 15 ngôn ngữ. Test: bố cục, đường xe, phát lại sự kiện (chơi
  ngẫu nhiên, sau mỗi lần cảnh xong thì cột khách, chỗ đỗ, ghế khớp engine),
  sprite xe. Chủ dự án đã chơi thử trên máy thật.
- ✅ Sửa theo góp ý chơi thử bản 0.2.0 (`fix/lot-scene-feedback`): xe chạy
  ngay khi chạm (trước đây xe được chỗ đỗ vừa trống phải đứng chờ trong
  bãi), đường ngang hai nửa (xe tới / xe đi), xe chờ ở cổng cạnh chỗ đỗ,
  `TrafficGuard` chặn xe rẽ vào / lùi ra cắt ngang nhau, khách nhảy theo
  thứ tự từng cột khi xe đã đỗ. Bỏ ký hiệu màu; nóc xe ghi `số khách /
  sức chứa` bằng Nunito viền tối; vẽ lại xe cho rõ đầu / đuôi; xe to
  hơn so với khách (ô khách ≤ ô bãi, zoom làm tròn mất tối đa 10%). Phiên bản
  0.2.1, ghi chú phát hành 15 ngôn ngữ.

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

- ⬜ **Giai đoạn 13, cơ chế trước 1.0** (chủ dự án chốt 2026-12-24), mỗi
  đợt một bản thử kín:
  1. ✅ Bản 0.6: việc nền (✅ thẻ "Cơ chế mới" `MechanicWidget`, ✅ số xe
     "?" theo màn trong `DifficultyTable`, ✅ `generatorVersion` 2 từ màn
     30), ✅ thử thách hằng ngày (mục 9, lịch tháng, chơi bù, cúp tháng),
     ✅ xe "?" (4.11, `feat/hidden-bus`).
  2. ✅ Khoá + chìa trên xe, luật kẹt mở rộng, Cẩu Xe nhấc xe khoá (4.12,
     `feat/locked-bus`). Định làm bản 0.7, nhưng chưa có tag store nào sau
     0.5.1 nên vẫn là 0.6.0 (mục 2, số phiên bản).
  3. ✅ Barie mở bằng thẻ từ, xe khoá phủ tối + viền hồng, ô bãi rộng tới
     18 px (4.12, 6.1, `feat/barrier-card`, `generatorVersion` 4). Chưa có
     tag store nào sau 0.5.1 nên vẫn là 0.6.0.
  4. ⬜ Chỉnh bảng độ khó theo số liệu thử kín, chạy lại `build_seeds` lần
     cuối, đóng băng màn, nâng `1.0.0`.
- ⛔ ~~Chơi thử lối chơi cũ trên máy thật, chốt `SimConfig`~~: bỏ, vì đổi
  lối chơi (2026-12-20).
- ✅ Chủ dự án chơi bản `Distribute` của giai đoạn 10 trên máy thật, duyệt
  cảm giác (tốc độ xe, nhịp khách lên, độ khó các màn đầu) để giai đoạn 10
  thành ✅.
- ✅ Nút bật / tắt rung trong màn cài đặt (busloop#19). Font pixel cho HUD
  và các thẻ: tiêu đề đã dùng Handjet (busloop#20); HUD nằm trong việc nâng
  cấp giao diện bên dưới.
- ⬜ **Việc của chủ dự án để bản thử chạy thật** (giai đoạn 7):
  1. ✅ Project Firebase `pixel-bus-loop`, app Android `com.chauvb.busloop`
     (App ID `1:218520639666:android:5733cbace0abf4e8c8d1ab`),
     `android/app/google-services.json` (busloop#9; từ 2026-12-23 thêm app
     `com.chauvb.rumbus`, App ID `1:218520639666:android:31eb01e51c0c0215c8d1ab`,
     biến `FIREBASE_APP_ID` trỏ app này), Crashlytics, Remote
     Config, App Distribution (nhóm `internal-testers`). Hướng dẫn:
     [`setup_firebase.md`](setup_firebase.md).
  2. ✅ Biến và secret trên GitHub (Firebase, upload key). Lần `Distribute`
     đầu tiên xanh sau busloop#10 và busloop#11 (Kotlin 2.3).
  3. ✅ App AdMob `ca-app-pub-8391885617554349~3068320226`, 2 đơn vị
     (`revive_double`: có thưởng, `level_complete`: xen kẽ), đã thay ID mẫu
     trong `app_admob_ids.dart` và `build.gradle.kts` (`chore/admob-ids`).
     Bản release dùng ID thật, bản debug vẫn dùng ID mẫu.
  4. ⬜ Trên AdMob: thông báo đồng ý GDPR, liên kết Firebase, kiểm tra máy
     thử; khi app lên Play thì liên kết app với Play và thêm `app-ads.txt`.
  5. ⬜ Trên Play Console (cần app đã tạo và một bản đã tải lên): sản phẩm
     `remove_ads` (một lần) và `booster_pack` (tiêu thụ được).
- Giai đoạn 11, chia 4 PR nhỏ, mỗi PR merge và `Distribute` riêng:
  1. ✅ 11a (`feat/l10n`): 15 ngôn ngữ bằng `gen-l10n` (`lib/l10n/`), mọi chữ
     trên HUD, thanh booster, thẻ, cửa hàng và chữ bay trong màn chơi
     (`LotTexts`); ngôn ngữ theo máy (`resolveAppLocale`, zh TW/HK/MO dùng
     chữ phồn thể); test mọi ngôn ngữ cùng khoá, có ghi chú phát hành, và
     không tràn chữ ở 360 × 640. Thẻ cuộn được khi bãi thấp. Phiên bản 0.3.0.
     ✅ busloop#18.
  2. ✅ 11b (`feat/home-settings`): màn hình chính (`HomeScreen`: tên game,
     cảnh bãi xe pixel nhỏ `HomeScenePainter`, nút lớn "Chơi · Màn N", hàng
     nút Cửa hàng, Cài đặt) và cài đặt (`SettingsScreen`: âm thanh, rung,
     chọn ngôn ngữ, quyền riêng tư quảng cáo). `SettingsCubit` dùng chung cả
     app (bỏ cài đặt khỏi `PlayCubit`), `Settings` thêm trường `language`
     (đọc được dữ liệu cũ). Nút nhà trên HUD. Cửa hàng chuyển sang
     `lib/screens/shop/`. Test bố cục 15 ngôn ngữ thêm màn hình chính và
     cài đặt. Vẫn 0.3.0 (đã nâng bậc minor từ bản store gần nhất).
     ✅ busloop#19.
  3. ✅ 11c (`feat/title-font-icon`, busloop#20): font pixel Handjet cho
     tiêu đề lớn (mục 6.2), icon, splash, logo `assets/branding/` sinh bằng
     `tools/generate_icons.py`. Icon vẽ lại theo góp ý của chủ dự án
     (`feat/icon-bus-stop`): xe ở trạm, khách chờ, nền trời xanh. Ghi chú phát hành không thêm ý (bản store
     đầu tiên, các file đã sát 500 ký tự).
  4. 🟡 11d: giao diện trạm và xe theo góp ý 2026-12-21 (mục 4.10, 6.2).
     Làm trước trang store vì ảnh chụp store cần giao diện cuối.
     - ✅ 11d-1 (`feat/station-bays-bus-arrow`): xe rộng 15 px, kính tối,
       mũi tên kiểu B trên xe trong bãi, số trên xe = chỗ còn trống; trạm 7
       khung cố định (4 mở, 3 khoá), khung bao trọn xe dài, xe sát mép trên,
       cột neo theo 7 vị trí; mọi màn 4 chỗ đỗ, sinh lại `seeds.json` và
       golden test.
     - ✅ 11d-3 (`feat/row-scan-boarding`): đón khách quét từng hàng từ
       trái sang phải, xe tới trước ưu tiên, bỏ cột neo (mục 4.3); cảnh tự
       chọn khung trống trên màn hình nên xe không đứng chờ ở cổng khi còn
       khung trống; combo đếm theo thứ tự xe chạy đi trên màn hình; sinh
       lại `seeds.json` và golden test.
     - ✅ 11d-4 (`feat/one-way-loop`): đường đi một chiều T → R → B → L → Đ
       (mục 4.8), thêm đoạn T giữa bãi và Đ, làn L / R thẳng dưới khung 1 /
       khung 7, xe tới khung 1 chạy thẳng lên từ L; đường dài chạy nhanh
       hơn (tối đa 2,2 giây). Test: không xoay tại chỗ, đúng thứ tự vòng.
     - ✅ 11d-5 (`feat/pixel-sheets-fence`, busloop#27): popup thành bảng từ dưới lên,
       một kiểu pixel chung cho nút và bảng (mục 6.2); bảng thắng rộng hết
       màn hình, hàng 1 "Nhân đôi xu" + "Màn tiếp", hàng 2 link "Trang chủ"
       (có quảng cáo xen kẽ như "Màn tiếp"); Cửa hàng, chọn ngôn ngữ, nút màn
       hình chính cùng kiểu; hàng rào giữa Đ và vòng, chỉ hở quanh làn L (mục 4.8).
       Sửa lỗi hàng chờ: trạm trên màn hình đầy thì chạm bị từ chối (mục
       4.2), xe chạy như giao thông, xếp hàng ở cổng chung đầu làn L, không
       còn hai xe đè nhau (mục 4.8). Test chạy ngẫu nhiên nhiều màn, hai cỡ
       màn hình: không xe nào đè nhau, không kẹt. Kèm busloop#28 bật lint
       `unawaited_futures` như Tents.
     - ✅ 11d-6 **Nâng cấp giao diện** (chủ dự án ưu tiên làm tiếp, trước
       11d-2 và 11e): đưa phần còn dùng widget Material mặc định sang bộ
       pixel `lib/widgets/` (cài đặt, HUD, thanh booster, banner chọn xe),
       chia nhiều PR nhỏ theo góp ý của chủ dự án. Xem
       [`dev_notes.md`](dev_notes.md) mục 3 (chụp ảnh bản web) và mục 6.
       - ✅ Bộ biểu tượng pixel (`feat/pixel-icons`): xu, Trang chủ, Cài
         đặt, âm thanh, ba booster, quảng cáo, vương miện, khoá, Cửa hàng
         (mục 6.2), thay icon Material ở mọi chỗ đang dùng (trừ nút phát và
         vài icon trong Cài đặt).
       - ✅ busloop#31: Cảnh nhà ga trên vùng khách (khách bước ra từ cửa), cỏ hoa
         động hai bên cột, bãi cỏ thay nền đen quanh vòng và giữa vòng với
         bãi; chiều cao dư dồn lên nhà ga (mục 5, 6.2).
       - ✅ Ngày đêm và thời tiết (busloop#39, `feat/day-night-weather`, góp ý
         2026-12-22): trang chủ và màn chơi đổi theo giờ trên máy (ngày,
         chạng vạng, đêm), mưa / tuyết ngẫu nhiên mỗi 3 giờ; xe, khách,
         khung chỗ đỗ giữ nguyên màu (mục 6.2). Test: khung giờ, thời
         tiết giữ nguyên trong 3 giờ và tỉ lệ từng tháng, ngày quang
         không đổi gì, mưa tuyết rơi theo đồng hồ trong vùng vẽ, khung
         chỗ đỗ giữ màu cảnh báo ban đêm, xe nổi trên bãi ít nhất như
         ban ngày ở mọi kiểu trời. Chủ dự án đã thử trên máy thật.
       - ✅ Đèn đường ban đêm (busloop#42, `feat/night-street-lamps`, góp ý
         2026-12-22 sau bản build 17): cột đèn ở trang chủ và màn chơi, đèn
         pha xe ở trang chủ,
         tắt ban ngày, bật sáng khi về đêm (mục 6.2). Test: đèn chỉ đứng
         trên nền trống (không đè đường, bãi, trạm, cột khách), mọi cỡ bãi
         và màn hình đều có đèn. Chủ dự án đã thử trên máy thật.
       - 🟡 Tự chọn cảnh vật trong Cài đặt (busloop#57,
         `feat/scenery-setting`, góp ý 2026-12-23): giờ (tự động, ngày,
         hoàng hôn, đêm) và thời tiết (tự động, nắng, tuyết), mục 6.2. Test: lưu / đọc JSON, giá trị
         lạ về tự động, chọn cố định thắng đồng hồ, chọn trong bảng lưu
         ngay, ô ảnh vẽ đúng cảnh của lựa chọn, bảng vừa 360×640 ở 15
         ngôn ngữ.
       - 🟡 Cảnh tuyết và Giáng sinh, bỏ mưa (`feat/weather-details`, góp
         ý 2026-12-23): tuyết đọng, người tuyết, áo khoác, mũ len, khăn,
         mũ Noel, dây đèn, vòng nguyệt quế, cây thông, hộp quà, cột kẹo
         gậy (mục 6.2). Test: không còn mưa, tuyết chỉ tháng 12–2, mùa
         Giáng sinh 1/12–6/1 hoặc khi có tuyết, đồ mùa đông không trùng
         màu xe và không trắng, cây cỏ nhường chỗ xen kẽ cho trang trí,
         tuyết đêm vẫn sáng.
     - ⬜ Đuôi xe quét qua ô bên cạnh khi rẽ từ bãi ra vòng (1–3 khung
       hình), xem [`dev_notes.md`](dev_notes.md) mục 5.
     - ✅ Hiệu ứng chạm xe và thắng màn (busloop#37, `feat/tap-win-effects`, mục
       4.8): xe nhún khi chạm / khi đỗ, lắc khi bị chặn, vòng pop và rung
       nhẹ khi khách lên xe; pháo giấy pixel và xu bay về ví khi thắng.
       Test: độ nhún, vòng pop, chia xu, xu đáp dần, ví trên HUD, rung,
       tắt hoạt cảnh. Chủ dự án đã thử trên máy thật.
     - ✅ Bỏ chữ "Khách còn x / y" trên HUD (`feat/hud-no-passenger-count`,
       góp ý 2026-12-22 trước bản store đầu tiên).
     - ✅ 11d-2 (busloop#32, `feat/locked-bays-premium`): bỏ nút chơi lại trên HUD; bỏ
       booster +1 Chỗ Đỗ, chạm chỗ khoá để mở (100 xu hoặc quảng cáo, tối
       đa 2 mỗi màn tính cả hồi sinh); chỗ VIP cho gói Premium (gói
       `remove_ads` cũ), vương miện + bảng Premium kèm lợi ích; xe chạy
       đều 8 tile/giây. Ô đỗ dùng icon xu, quảng cáo, vương miện, khoá của
       bộ `PixelIcon`. Thêm theo góp ý 2026-12-22: xe ra khỏi bãi đi
       đường ngắn nhất tới lối ra (mục 4.8, T rộng 1,5 tile, xe ra T / R
       chờ trong bãi), mọi đoạn đường cùng 8 tile/giây, "Trạm đầy" hiện
       trên xe vừa chạm, vùng khách lát gạch có lan can hai bên, thanh
       booster xếp ngang có nút "!" mô tả, bỏ thanh tiến độ trên HUD. Test
       chạy ngẫu nhiên 130 màn, hai cỡ màn hình: không kẹt; đè nhau chỉ
       còn lỗi đuôi quét đã biết. Chủ dự án đã thử trên máy thật.
     - ✅ Xe chạm sau bám theo xe trước (busloop#48, `fix/bus-follow-traffic`, mục
       4.8, góp ý 2026-12-22): trước đây xe chạm sau đứng ở cổng / trong
       bãi chờ xe trước vào khung xong dù còn chỗ. Test: hai xe chạm liên
       tiếp ở màn 25 cùng chạy; chạy ngẫu nhiên 50 màn, ba cỡ màn hình:
       tổng thời gian hoạt cảnh giảm khoảng 12 %, không kẹt; đè nhau chỉ
       còn lỗi đuôi quét đã biết (thêm màn 85). Chủ dự án đã thử trên máy thật.
     - 🟡 Xe vào khung đúng thứ tự chạm (`fix/tap-order`, mục 4.2, 4.8,
       góp ý 2026-12-23): khung trên màn hình chỉ trống khi xe cũ lùi ra
       hẳn; xe chạm xếp hàng theo thứ tự chạm, xe đầu hàng nhận khung trống
       trước; xe ra R chờ ở đầu làn R; xe chạm sau không chen ở chỗ nhập
       đường; tối đa số xe chờ bằng số khung, quá thì báo "Đường đầy".
       Test: thứ tự nhận khung, giới hạn hàng chờ, khung chỉ trống khi xe
       lùi ra, xe chạm khi mọi khung có xe vẫn chạy ra đường; chạy ngẫu
       nhiên 50 màn × 3 cỡ màn hình: không kẹt, không đè nhau. Chưa kiểm
       trên máy thật.
     - 🟡 Xe ra T / R chạy ra ngay, nối đuôi trên T (`feat/up-bus-wait-lane`,
       chủ dự án chốt 2026-12-23, mục 4.8): giữ T sâu
       1,5 tile, cho đuôi xe quẹt qua xe chạm sau khi vào cua; thanh booster
       bỏ ô "i" (nhấn giữ nút để xem giải thích), đệm trên 14 → 6 dp, dưới
       8 → 4 dp. Chạy ngẫu nhiên 50–75 màn ở 4 cỡ màn hình: không kẹt,
       không xe nào chạy xuyên qua xe khác; xe hướng lên chờ trung bình
       0,7–0,8 giây từ lúc chạm tới lúc chạy (trước 6,3 giây), xe hướng
       phải 0,2 giây (trước 1,9). Chưa kiểm trên máy thật.
     - 🟡 Hoạt cảnh mở khoá chỗ đỗ (`fix/tap-order`, mục 4.10, góp ý
       2026-12-23): tấm khoá rung rồi vỡ, ổ khoá bay lên. Test: hiệu ứng
       rung rồi vỡ rồi hết; mở chỗ thì hiệu ứng nằm đúng khung đó.
  5. ✅ 11f (`feat/home-logo-redesign`): thiết kế lại trước khi lên store
     (mục 5, 6.2). Icon app tối giản, chủ dự án chọn trong 3 phương án:
     xe buýt vàng nhìn thẳng mặt trước, nền xanh sáng (thay
     xe ở biển trạm trên nền trời). Màn hình chính: logo
     chữ pixel `PIXEL` / `BUS LOOP` thay chữ Handjet, cảnh nhà ga, khách
     chờ, xe chạy hai chiều trên đường, bãi cỏ dưới các nút (thay cảnh bãi
     xe nhỏ trên nền tối). Test: logo, đồng hồ cảnh (đứng yên khi tắt
     hiệu ứng), bố cục 15 ngôn ngữ ở 360 × 640.
  6. ⬜ 11e: nội dung trang store 15 ngôn ngữ (trước là 11d).
  7. 🟡 Đổi tên game thành **Rumbus** (`feat/rumbus-name`, mục 1): logo
     chữ pixel `RUMBUS` (bỏ bảng `PIXEL`), tên dưới icon, `appTitle` 15
     ngôn ngữ, ghi chú phát hành. Icon, splash, `assets/branding/` không
     có chữ nên giữ nguyên. Package `com.chauvb.rumbus` (app Firebase mới,
     `google-services.json` có cả hai app). Còn lại: chủ dự án đổi biến
     `FIREBASE_APP_ID` lúc merge, đổi tên app AdMob, gỡ bản cũ trên máy thử.
  8. ✅ Icon app vui nhộn hơn (`feat/playful-app-icon`, mục 6.2): xe nghiêng
     đang nhảy, ba khách giơ tay, nền tia nắng; icon, adaptive icon,
     splash, logo store dựng từ ảnh gốc `assets/branding/icon_source.png`.
- ✅ Quà hằng ngày (busloop#34, `feat/daily-reward`, việc nhỏ trước khi lên store):
  vòng 7 ngày xu + booster theo chuỗi (lỡ ngày về ngày 1), "Nhận x2" bằng
  quảng cáo, bảng ở màn hình chính từ khi thắng màn 1, nút hộp quà mở lại
  bảng (mục 10); icon pixel hộp quà và dấu tick; box `busloop_daily_v1`,
  sự kiện `daily_reward`, vị trí quảng cáo `daily_reward`. Test: lưu /
  đọc, nhận một lần mỗi ngày, qua nửa đêm, lỡ ngày về ngày 1, lùi ngày,
  ngày có booster, nhân đôi, hết vòng, bảng nhận / nhân đôi / đóng / xem
  lại, không tràn chữ 15 ngôn ngữ. Chủ dự án đã thử trên máy thật.
- ✅ Hiệu ứng nhận quà hằng ngày (busloop#40, `feat/daily-reward-animation`, góp ý
  chủ dự án 2026-12-22): bấm Nhận thì ô ngày nảy lên, chuyển sang đã nhận,
  dấu tick bật ra; xu bay từ ô ngày lên ví góc trên phải màn hình chính
  (dùng lại hiệu ứng xu bay của bảng thắng, busloop#37), ví đếm dần kèm
  tiếng xu; bảng **không tự đóng**, hiện "Quay lại vào ngày mai" và nút
  Đã hiểu. Tắt hiệu ứng thì xu vào ví ngay. Test: bảng ở lại sau khi
  nhận, xu bay rồi mới vào ví, tổng xu đúng.
- ✅ Giảm quà hằng ngày (`feat/daily-reward-rebalance`, chủ dự án yêu cầu
  2026-12-24, mục 10): vòng 7 ngày chỉ có xu 10 / 10 / 20 / 20 / 30 / 35 /
  50 (175 xu, trước 250 xu + 4 booster). Test: tổng một vòng, chỉ có xu;
  ngày booster và nhân đôi booster vẫn test bằng bảng quà riêng.
- ✅ Cửa hàng xu (`feat/coin-shop`, chủ dự án yêu cầu 2026-12-24, mục 10):
  mỗi món một hàng: ưu đãi tuần (1 Cẩu Xe + 1 Xáo Màu, 100 xu, một lần mỗi
  tuần, chống chỉnh giờ), x1 mỗi loại 100 xu, combo x3 mỗi loại 270 xu;
  số xu ở thanh trên, chấm đỏ ở nút Cửa hàng khi ưu đãi tuần chưa mua; box
  `busloop_shop_v1`, sự kiện `coin_shop_buy`, khoá Remote Config
  `combo_*`, `weekly_*`. Test: giá, tuần từ thứ Hai, mua lẻ / combo / gói
  tuần, thiếu xu, một lần mỗi tuần, qua thứ Hai mở lại, lùi giờ, chỉnh giờ
  tới rồi lùi, lưu / đọc, cửa hàng (tên món, mua, thiếu xu, "Đã mua",
  không tràn chữ 15 ngôn ngữ), chấm đỏ, màn chơi đọc lại kho.
- ✅ Skin xe trong cửa hàng (`feat/bus-skins`, chủ dự án chốt 2026-12-25,
  mục 10): Tên lửa 1500 xu, Xe đua F1 2000 xu (trước 0.7.0: 1200 / 1500), mua bằng xu, chọn "Dùng";
  bản đồ pixel trong `lib/game/sprites/skin_pixels.dart`, bóng theo dáng
  skin. Test: bản đồ đúng khung và chỉ dùng chữ cái được phép, mua / thiếu
  xu / không mua hai lần, skin chưa mua về Thành phố, cài đặt đọc / ghi
  `busSkin`, mục Skin xe trong cửa hàng. Chưa làm: xe chạy ở trang chủ
  theo skin.
- 🟡 Hiệu ứng khi chạy theo skin xe (`feat/skin-motion-effects`, chủ dự án
  đề xuất 2026-12-25, mục 10): đèn pha Thành phố, lửa Tên lửa, bụi và vệt
  bánh F1. Bản 0.7.0. Test: chỉ F1 có bụi / vệt bánh, vệt chỉ ở khúc cua,
  mất sau 3 giây, giới hạn số vệt, lúc nào phun lửa; công tắc "Hiệu ứng
  xe" trong Cài đặt lưu / đọc, tắt là sạch hiệu ứng. Chưa làm: đo trên
  máy thật.
- ✅ Thẻ skin và xe chạy thử F1 trong cửa hàng hiện tay đua và nắp máy
  (`fix/shop-skin-detail`, mục 10); F1 trong bãi cũng có nắp máy và khe gió.
  Test: chỉ F1 bỏ mũi tên trong cửa hàng, nắp máy trong bãi và ngoài đường
  giống nhau.
- ✅ Dáng chạy riêng từng skin (`feat/skin-handling`, chủ dự án chọn
  2026-12-26 sau các GIF, mục 10): Thành phố lắc thân, xi-nhan, đèn lùi; F1
  drift; Tên lửa lơ lửng. Bản 0.9.0. Test: thân về đúng chỗ sau cua, không
  lệch quá mức, mỗi skin lệch đúng kiểu, xi-nhan đúng phía, xe chạy y như
  khi không có hiệu ứng, tắt "Hiệu ứng xe" là hết. Chưa làm: xem trên máy
  thật.
- ✅ Xe quay lên ở cột trái không còn quay ngoắt 90–180 độ khi ra bãi
  (`fix/exit-spin`, mục 4.8). Test: mọi cột trái, xe 2 và 3 tile, đường ra
  và đường vào nối liền hướng.
- ✅ Thân Tên lửa có chi tiết (`feat/rocket-details`, chủ dự án chọn
  2026-12-25 trong 3 mockup, mục 10): đường ghép tấm, đinh tán, vệt sáng,
  chóp mũi sắc đậm. Test: đủ đường ghép ở xe 2 và 3 tile.
- ✅ F1 có tay đua khi ra khỏi bãi, Tên lửa có tia khí khi vào cua và lùi
  (`feat/skin-moves`, chủ dự án chọn 2026-12-25 sau các GIF, mục 10). Test:
  buồng lái chỉ hiện khi không có mũi tên và không đè số ghế; tia khí đúng
  phía khi rẽ trái / phải, tắt lửa đuôi khi lùi.
- ✅ Đèn pha skin Thành phố gộp thành một luồng sáng đều
  (`feat/merged-headlights`, chủ dự án chọn 2026-12-25 sau ảnh so sánh, mục
  10). Test: khúc giao nhau sáng bằng giữa mỗi đèn, cả ngày, chiều và đêm.
- ✅ Skin F1 dễ nhìn hơn, nhất là ban đêm (`feat/race-car-night`, chủ dự án
  chọn 2026-12-25 sau các mockup, mục 10): bỏ buồng lái, thêm mũi tên; vệt
  bánh và bụi sáng hơn ban đêm. Bản 0.7.1. Test: mũi tên đúng chỗ như xe
  Thành phố, mất khi ra đường, không còn buồng lái, màu vệt ngày / đêm.
- ✅ Cửa hàng chia 4 tab (#83, `feat/shop-tabs`, chủ dự án chọn mockup A
  2026-12-25, mục 10): Ưu đãi, Booster, Xe, Khách ở đáy màn hình; ưu đãi
  tuần nằm sau Gói booster; khung xem thử skin chuyển động dùng lại hiệu
  ứng khi chạy (`SkinTrails.race`). Test: chấm đỏ, thứ tự, xem thử không
  mất xu, mua / dùng, đứng yên khi tắt hiệu ứng, 15 ngôn ngữ máy nhỏ.
- ✅ Skin khách trong cửa hàng (#80, `feat/passenger-skins`, chủ dự án chốt
  2026-12-25, mục 10): Phi hành gia 800 xu, Tay đua 800 xu, mua bằng xu,
  chọn "Dùng"; bản đồ pixel trong `lib/game/sprites/passenger_pixels.dart`.
  Test: bản đồ 16 × 16, chỉ chữ cái được phép, màu phủ ít nhất bằng khách
  gốc, cùng chân; mua / thiếu xu / không mua hai lần, skin chưa mua về Mặc
  định; cài đặt đọc / ghi `passengerSkin`; mục Skin khách trong cửa hàng,
  không tràn chữ 15 ngôn ngữ. Chưa làm: khách ở trang chủ theo skin.
- ✅ Huy hiệu VIP ở màn hình chính và quà 500 xu của Premium
  (`feat/premium-badge`, chủ dự án chọn phương án C và 500 xu 2026-12-24,
  mục 10): đã mua Premium thì cạnh nút quà điểm danh (góc trên trái) có
  huy hiệu pixel vàng vương miện + "VIP" (2026-12-24 bỏ vương miện, xem
  mục sửa biểu tượng bên dưới), chạm mở bảng Premium; Premium
  thêm lợi ích "Nhận ngay 500 xu" (khoá Remote Config `premium_coins`).
  Test: đọc / lưu `coinsDue` (save cũ không có cờ), mua thì có xu, khôi
  phục thì không, tặng một lần, màn chơi cộng xu, huy hiệu hiện / ẩn / mở
  bảng Premium.
- 🟡 Sửa biểu tượng pixel bị vỡ ở cỡ nhỏ, số về Nunito
  (`fix/pixel-icons-nunito-digits`, chủ dự án 2026-12-24): `PixelIconPainter`
  vẽ mỗi ô bằng cùng một số nguyên pixel vật lý (dấu tích, xu, vương miện
  ở cỡ 18–24 dp hết lệch ô); số lượt / giá trên nút booster, giá xu và số xu
  ở Cửa hàng dùng Nunito ExtraBold, bỏ bộ chữ số pixel vẽ tay. Huy hiệu VIP
  ở màn hình chính bỏ vương miện: khung vàng, chữ "VIP" Nunito giãn rộng, 2
  đốm lấp lánh pixel ở góc (chủ dự án chọn kiểu C trong 3 mockup). Bản
  0.5.1, ghi chú phát hành viết lại. Test: mọi ô cùng bề rộng nguyên pixel
  vật lý ở 2,75x / 3x, căn giữa, không có tỉ lệ thì làm tròn pixel logic;
  huy hiệu VIP có chữ, không có biểu tượng. Cùng PR (chủ dự án góp ý thêm):
  nút quà ở màn hình chính thành nút pixel nổi như nút quay lại (bấm lún
  xuống); tiêu đề Cửa hàng bỏ icon; thẻ Premium bỏ dòng "Mua một lần, dùng
  mãi mãi", đã mua thì bỏ dòng "Đã mua" ở cuối, thay bằng thẻ "Đã kích
  hoạt" cạnh chữ Premium (chuỗi mới `shopActive`, 15 ngôn ngữ). Test thêm:
  Premium đã mua có "Đã kích hoạt", không có nút, không có dòng mô tả.
- ✅ Sửa xu và booster của gói mua bằng tiền không hiện ngay, gom tiền về một ví
  (`fix/shop-pack-coins-now`, chủ dự án báo 2026-12-24, mục 10): trước đây
  chỉ màn chơi cộng gói `booster_pack` vào kho nên mua ở cửa hàng mở từ màn
  hình chính phải bấm "Chơi" mới thấy xu. Nay `ShopRewards` (thay
  `PremiumCoins`) cộng cả gói lẫn 500 xu Premium ngay khi Play giao hàng, ở
  màn hình chính, cửa hàng (số xu góc trên cập nhật) hay màn chơi (đọc lại
  kho, HUD và nút booster cập nhật); các màn gọi cùng lúc chỉ cộng một lần.
  Mở app mà còn gói chưa cộng thì màn hình chính cộng luôn. Test: cộng gói
  và xu Premium một lần, gọi cùng lúc không cộng đôi, gói giao giữa lúc đang
  cộng vẫn được cộng, cửa hàng hiện số xu mới ngay sau khi mua, màn hình
  chính cộng gói còn treo. Cùng PR (chủ dự án yêu cầu): **mọi thay đổi xu
  và booster gom về `Wallet`** (mục 3.3): `PlayCubit`, `CoinShop`,
  `DailyRewards`, `ShopRewards` không tự đọc - sửa - ghi kho nữa; luật
  `check_conventions` chặn `saveInventory` ngoài ví. Test: 20 yêu cầu cùng
  lúc đều được cộng, hai lần tiêu cùng lúc chỉ một lần qua, quyết định thấy
  kết quả của yêu cầu trước, hook chạy trong cùng lượt, yêu cầu lỗi không
  chặn hàng, chạm đúp nhận quà ngày / mua ưu đãi tuần chỉ được một lần, màn
  chơi hiện ngay thay đổi từ nơi khác, luật mới của `check_conventions`.
  Thêm (chủ dự án hỏi ví không biết gói chưa cộng thì sao đảm bảo): bỏ cặp
  ghi hai box "cộng kho rồi xoá cờ" (tắt app giữa chừng thì cộng đôi), thay
  bằng hai bộ đếm chỉ tăng `packsBought` / `premiumCoinGifts` và
  `Inventory.received`, cộng và ghi nhận trong một lần ghi (mục 3.3); save
  cũ chuyển sang bộ đếm khi đọc. Test: JSON và chuyển save cũ của
  `Premium` / `Inventory`, chỉ cộng phần chưa nhận, mở lại app không cộng
  lại, `WalletChange` không cho đếm lùi.
  Thêm (chủ dự án duyệt 2026-12-24): lưu giao dịch kèm mã **trước**, đóng
  đơn với Play **sau** (mục 3.3), mở app thì nhận lại giao dịch còn dở; quà
  ngày và ưu đãi tuần ghi cùng một lần với xu. Test: tắt app trước khi lưu
  và trước khi đóng đơn, báo trùng nhiều lần, `PlayBillingGateway` với Play
  giả. Chưa thử mua thật trên máy.
- 🟡 Thông báo cập nhật của Google Play (`feat/play-in-app-update`, mục
  10): `in_app_update`, `AppUpdateCubit` (linh hoạt, bắt buộc khi độ ưu tiên
  ≥ 4, từ chối thì 3 ngày sau mới hỏi lại bản đó), bảng "Có bản mới!" trên
  màn hình chính, box `busloop_update_v1`, `IN_APP_UPDATE_PRIORITY` cho
  `play_upload.py`. Test: cubit, hạn từ chối, bảng chỉ hiện khi màn hình
  chính ở trên cùng, bố cục 15 ngôn ngữ. Chưa thử qua Play (app chưa lên
  store), cách thử ở [`dev_notes.md`](dev_notes.md) mục 7. Ghi chú phát hành
  không thêm ý (bản store đầu tiên chưa có gì để cập nhật).
- ✅ Nhạc nền và bảng cài đặt (busloop#38, `feat/music-settings-sheet`, mục 5): bản
  nhạc lặp tự tổng hợp (`tools/generate_music.py`, `assets/music/`),
  `BackgroundMusic` (theo cài đặt và vòng đời app), hiệu ứng âm thanh có
  mức âm lượng; bảng Cài đặt dùng chung cho màn hình chính và màn chơi (bỏ
  `SettingsScreen`), nút âm thanh trên HUD thành nút Cài đặt; icon pixel
  nhạc, rung, ngôn ngữ. Test: đọc / lưu cài đặt cũ và mới, chạm icon, kéo
  thanh, nhạc dừng khi vào nền, mức âm lượng hiệu ứng, bố cục 15 ngôn ngữ ở
  360 × 640.
  - ✅ Sửa nhạc vẫn phát khi xem quảng cáo (busloop#44, `fix/music-during-ads`, chủ
    dự án báo trên máy Android): màn quảng cáo AdMob trong suốt nên app
    chỉ chuyển `inactive`, không vào nền. `AdService.showingFullScreen`
    báo khi quảng cáo toàn màn hình (thưởng và xen kẽ) đang hiện,
    `BackgroundMusic` tạm dừng theo đó. Test: `AdManager` bật / tắt cờ
    quanh lúc hiện, nhạc dừng và phát lại.
- ✅ Cân lại âm thanh (busloop#47, `feat/sound-balance`, góp ý 2026-12-22): nhạc nền
  nhỏ đi 6 dB (đỉnh 0,35), hiệu ứng to lên ~5,6 dB (`LOUDER` trong
  `generate_sounds.py`) để ở cùng mức âm lượng hiệu ứng luôn nổi hơn nhạc;
  tiếng chạm xe làm lại (cũ 120 Hz, loa điện thoại không phát được; mới
  330–520 Hz kèm tiếng tách); tiếng "tích" nhẹ `click` khi bấm nút, công
  tắc, hàng chạm được (`PixelClick`, theo mức hiệu ứng). Test: nút và công
  tắc kêu, nút tắt không kêu.
- ✅ Cửa hàng thành màn hình riêng (busloop#41, `feat/shop-screen`, mục 10): thẻ pixel
  cho từng sản phẩm, Premium trên thẻ vàng, gói booster hiện icon Cẩu Xe,
  Xáo Màu, xu; nút "Sắp có" khi chưa có giá; icon pixel mũi tên quay lại.
  `ShopProduct` / `ShopOfferStatus` thay hai mã cố định trong `ShopCubit`.
  Test: trạng thái nút, mua, "Sắp có", không có store, đã mua, mở từ màn
  hình chính và quay lại, bố cục 15 ngôn ngữ ở 360 × 640. Chủ dự án đã thử trên
  máy thật.
- ✅ Font tiêu đề pixel mới (busloop#43, `feat/pixel-title-font`, mục 6.2): Pixel Bus
  Sans thay Handjet (dấu tiếng Việt dính, nét gầy), Fusion Pixel cho tiếng
  Nhật, Hàn, Trung; script dựng font `assets/fonts/source/`. Test:
  `TitleFont` theo ngôn ngữ. Chủ dự án đã thử trên máy thật.
- ✅ Component UI kiểu pixel (busloop#45, `feat/pixel-ui-components`, mục 6.2): thanh
  kéo âm lượng, toggle Rung, nút icon HUD / Cửa hàng, hàng bấm được, danh
  sách ngôn ngữ có ô tick, thông báo nhanh, biểu tượng đang tải, hai nút
  booster (trạng thái vàng + `Huỷ` khi Cẩu Xe chờ chọn xe, bỏ băng chỉ
  dẫn). Test: thanh kéo (chạm, kéo bước 5, hành động trợ năng), toggle, nút
  icon, hàng bấm, thông báo, thanh booster (số lượt, giá, khoá, huỷ, "!").
  Chủ dự án đã thử trên máy thật.
  - ✅ Sửa sau khi thử máy (busloop#46, `fix/booster-info-badge`): ô "!" thành "i";
    thanh âm lượng phản hồi ngay khi chạm (trước chỉ nhảy khi nhấc tay);
    icon và tên âm lượng thẳng cột với các hàng khác. Test: núm nhảy khi
    chạm, lưu khi nhấc tay.
- 🟡 Bỏ rung (`chore/remove-vibration`, chủ dự án 2026-12-23): bỏ nút
  Rung trong bảng Cài đặt, mọi lần rung trong màn chơi, `AppHaptics`,
  trường `haptics` của `Settings` (bản lưu cũ vẫn đọc được, bỏ qua trường
  này), chữ `settingsHaptics`, icon rung. Test: cài đặt cũ có `haptics`
  vẫn đọc được, âm thanh màn chơi như trước.
- 🟡 Xe nhìn ngang ở màn hình chính (`feat/home-side-buses`, chủ dự án
  2026-12-23): xe trên đường màn hình chính vẽ nhìn ngang cho cùng góc
  nhìn với khách và nhà ga (xe trong màn chơi vẫn nhìn từ trên). Sprite
  `busSidePixels` nhìn ngang hơi từ trên (thấy nóc có cục điều hoà, mặt trước
  trong bóng với kính lái xiên, thân sáng dần xuống tối, hốc bánh tối; cửa
  sổ, cửa, khách áo cùng màu xe, hai bánh) cho có hình khối,
  đường cao 64 pixel, mỗi xe chạy giữa làn của mình (không sát vạch giữa hay
  mép đường); đêm cửa sổ sáng, đèn pha
  một luồng ra phía trước. Ghi chú phát hành không thêm ý (đã có "kiểu
  pixel", các file sát 500 ký tự). Test: sprite đúng kích thước, đủ chữ
  cái, khách trong cửa sổ.
- 🟡 Xe chạy tự nhiên ở màn hình chính (`feat/home-bus-motion`, chủ dự án
  2026-12-23): bánh xe vẽ tách thân, quay hai hình (nan `+` / `×`) theo
  quãng đường; mỗi làn 3 vị trí trục Y và 3 tốc độ, xe vào làn ngẫu nhiên
  (vị trí, tốc độ, màu, độ dài) theo nhịp đủ dày để làn luôn có xe, không
  đâm xe trước cùng vị trí, xe nhanh vượt xe chậm, vẽ từ xa tới gần; xe
  làn trên xa nhất che mép vỉa hè; thân nảy một pixel qua khe nối đường.
  Sửa lỗi đèn pha xe chạy sang trái ban đêm lúc ngắn lúc dài (phần đèn bị
  cắt ở mép phải rồi lộ dần): luồng sáng vẽ thẳng trên màn hình, không lật
  canvas, không blur. Bản 0.4.1, ghi chú phát hành viết lại. Test: với mọi độ
  rộng màn hình, lúc nào mỗi làn cũng có xe hiện và xe cùng vị trí không
  chạm nhau; dùng đủ vị trí, tốc độ, màu, độ dài; tất định; hai hình bánh
  xe khác nhau.
- 🟡 Sửa nút màn chơi và trang chủ (`fix/play-back-and-booster-count`, chủ
  dự án 2026-12-24): nút về trang chủ trên HUD màn chơi thành mũi tên quay
  lại như Cửa hàng; số lượt và giá xu trên nút booster vẽ bằng chữ số pixel
  vẽ tay (x2 không còn giống x8); nút Quà hằng ngày ở màn hình chính có
  tiếng bấm. Bản 0.4.2, ghi chú phát hành viết lại. Test: bộ chữ số đủ 0–9 và
  `x`, không hai số trùng hình, đo cỡ; nút quà có tiếng bấm; thanh booster
  hiện số lượt và giá.
- 🟡 Gỡ font pixel (`fix/nunito-titles`, chủ dự án 2026-12-25, mục 6.2):
  tiêu đề màn hình, tiêu đề bảng và số % của thanh âm lượng về Nunito;
  tiêu đề Cửa hàng cùng cỡ với Thử thách và Cúp; bỏ 5 file font và script
  dựng font. Bản 0.6.1, ghi chú phát hành viết lại. Test: ba màn hình cùng
  cỡ tiêu đề, bảng dùng cỡ của bảng, không còn font khác Nunito. Cùng PR:
  ô tick ở danh sách ngôn ngữ vẽ lại nét mảnh, dấu tích có lề (bỏ
  `PixelCheckBoxPainter`). Test: chỉ ngôn ngữ đang chọn có dấu tích.
- 🟡 Lưu màn đang chơi dở (`feat/resume-level`, chủ dự án 2026-12-25, mục
  3.3): thoát giữa màn rồi vào lại thì chơi tiếp, cả thử thách hằng ngày.
  Box `busloop_unfinished_v1`, `BoardCodec`, `UnfinishedLevel`. Bản 0.8.0,
  ghi chú phát hành viết lại. Test: lưu và mở lại sau từng nước đi ngẫu
  nhiên (có booster, xe "?", khoá, barie) vẫn chơi ra y hệt; box Hive; xe
  đang đỗ, barie đã mở, thắng lúc thoát; màn chính và từng ngày thử thách
  lưu riêng; tắt app rồi mở lại màn chơi. Cùng PR: nút chơi lại trên HUD,
  có bảng hỏi lại (`RestartSheetWidget`). Test: huỷ thì giữ ván, đồng ý thì
  về đầu màn và xoá bản lưu, màn chưa làm gì thì nút tắt.
- 🟡 Giai đoạn 12 theo bảng trên. ✅ Workflow `Store build`
  (`.github/workflows/store_build.yml`): chạy tay, build `.aab` đã ký, gắn tag,
  lưu artifact 30 ngày; `track` khác `none` thì đẩy lên kênh đó của Play
  (`production` chặn bản 0.x). ⬜ Kiểm tra nhãn hiệu tên.

## 12. Nhật ký quyết định

| Ngày | Quyết định |
|---|---|
| 2026-12-26 | **F1 trong bãi có nắp máy và khe gió, giữ mũi tên, không có tay đua** (chủ dự án chọn trong 4 kiểu): đủ chi tiết kèm mũi tên thì rối, nhất là xe 2 tile; bỏ mũi tên thì khó đọc hướng |
| 2026-12-26 | **Cửa hàng hiện F1 có tay đua** (chủ dự án hỏi vì sao xem trước vẫn là xe trơn): bản có mũi tên giấu tay đua, nên người chơi không thấy thứ họ mua |
| 2026-12-26 | **Mỗi skin xe vào cua, lùi và quay đầu một kiểu** (chủ dự án đề xuất, chọn mức như GIF): Thành phố lắc thân có xi-nhan và đèn lùi, F1 drift, Tên lửa lơ lửng. Chỉ đổi chỗ vẽ thân xe, không đổi đường chạy; chấp nhận đuôi xe lấn nhẹ hàng rào hoặc xe bên cạnh trong khúc cua |
| 2026-12-25 | **Lối mở của hàng rào rộng gấp đôi** (chủ dự án yêu cầu: tránh cảm giác xe bị chạm khi đi ra): 2 làn thay vì 1, hở đều hai bên làn L. Chỉ đổi hình vẽ hàng rào, đường xe chạy và luật chơi giữ nguyên |
| 2026-12-25 | **Xe quay lên ở cột sát làn L chờ trong bãi thay vì trên T**: điểm chờ trên T nằm bên phải cột đó, nên xe phải nhích sang phải rồi quay ngoắt 180 độ |
| 2026-12-25 | **Thân Tên lửa ghép tấm** (chủ dự án chọn trong 3 mockup): thân cũ quá trơn so với F1. Không chọn cửa sổ có phi hành gia và tên lửa đẩy phụ |
| 2026-12-25 | **F1 hiện tay đua và nắp máy khi hết mũi tên; Tên lửa rẽ và lùi bằng tia khí** (chủ dự án chọn sau các GIF): thân F1 trơn nhìn trống, sọc trắng thẳng thì cứng; lửa đuôi Tên lửa đẩy tới cả khi lùi là vô lý |
| 2026-12-25 | **Đèn pha skin Thành phố là một luồng sáng đều** (chủ dự án chọn sau ảnh so sánh): hai đèn vẽ riêng cộng sáng, tạo mảng hình thoi có cạnh trước mũi xe |
| 2026-12-25 | **Skin F1 có mũi tên, bỏ buồng lái** (chủ dự án chọn sau khi chơi thử ban đêm): dáng xe không đủ để nhận ra hướng. Không thêm đèn pha. Vệt bánh và bụi có màu sáng riêng cho ban đêm |
| 2026-12-25 | **Cửa hàng chia 4 tab ở đáy** (chủ dự án chọn trong 2 mockup): Ưu đãi, Booster, Xe, Khách, vì danh sách một cột đã dài gần 3 màn hình. Ưu đãi tuần xuống sau Gói booster. Skin xem thử chuyển động trên khung lớn rồi mới mua |
| 2026-12-25 | **Gỡ font pixel, mọi chữ dùng Nunito** (chủ dự án quyết định sau thời gian dùng thử): font pixel không có nhiều tác dụng mà làm nội dung khó đọc. Thay các quyết định về font tiêu đề ngày 2026-12-20, 12-21 và 12-22. Tiêu đề chỉ còn hai cỡ: màn hình 22, bảng 28 |
| 2026-12-25 | **Icon bảng Cài đặt vẽ lại** (chủ dự án chọn kiểu A trong 2 mockup): ô màu cùng cỡ, hình trắng, thay các icon viền mảnh mỗi cái một kiểu |
| 2026-12-25 | **Skin xe có hiệu ứng khi chạy** (chủ dự án đề xuất): Thành phố bật đèn pha, Tên lửa phun lửa, F1 có bụi và vệt bánh 3 giây ở khúc cua. Vẽ dưới mọi xe để không lệch màu xe. Có công tắc tắt trong Cài đặt, mặc định bật. Giá tăng theo: Tên lửa 1200 lên **1500 xu**, F1 1500 lên **2000 xu** |
| 2026-12-25 | **Skin khách bán bằng xu** (chủ dự án chọn sau mockup 4 chủ đề): ra mắt trước Phi hành gia và Tay đua (800 xu mỗi skin), đi cặp với skin xe Tên lửa và F1; để sau Áo mèo, Robot. Phi hành gia hạ mũ kính để bộ đồ màu phủ gần nửa người. Giáng sinh vẫn là trang trí mùa cho mọi người, không thành gói skin |
| 2026-12-25 | **Skin xe bán bằng xu** (chủ dự án chốt sau nhiều vòng mockup): chỉ 2 skin Tên lửa (1200 xu) và Xe đua F1 (1500 xu, chủ dự án tự vẽ bản đồ pixel); bỏ các chủ đề trường học, mui trần, xe điện, cổ điển, vịt, Giáng sinh, Tết vì không đủ khác biệt hoặc làm rối luật màu. Chi tiết skin không được dùng 6 màu xe; skin được đổi dáng xe nhưng vừa khung cũ; bỏ mũi tên khi dáng đã cho thấy đầu xe. Skin đã mua lưu trong `received` của kho (cùng lần lưu với xu), bỏ box `busloop_cosmetics_v1` |
| 2026-12-24 | **Xe khoá** (chủ dự án duyệt mockup kiểu A): xích + ổ khoá trên xe giữ màu thật, chìa lơ lửng trên đầu khách; cặp khoá–chìa phân biệt bằng màu vàng / bạc (tối đa 2 xe khoá mỗi màn); mở ở màn 35 (trước là 45), từ đó ít nhất nửa số màn có 1–2 xe khoá rải ngẫu nhiên; giữ seed và màn cũ, `generatorVersion` 3 chỉ thêm khoá |
| 2026-12-24 | **Xe "?" (Xe bí ẩn)** (chủ dự án duyệt mockup): số ghế cũng ẩn; màn 30 có 3 xe "?", sau đó 4–6; không vẽ tay màn 30 mà dùng thẻ "Cơ chế mới" hiện lần đầu gặp (cả trong thử thách hằng ngày); `generatorVersion` 2 chỉ thêm cờ ẩn, giữ seed, golden đổi từ màn 30 |
| 2026-12-24 | **Cơ chế mở rộng làm trước 1.0** (chủ dự án chốt theo đề xuất, trong 14 ngày thử kín): thử thách hằng ngày thay màn khó định kỳ (+20 xu, x2 bằng quảng cáo, không đụng chuỗi màn chính), xe "?" lộ màu khi đường trước mũi trống, khoá + chìa do khách cầm, barie, kẹt = không xe nào chạm được và không ai lên được, Cẩu Xe nhấc được xe khoá. Bỏ ô bê tông / hàng rào cố định (không chắn được ai vì xe chỉ chạy thẳng), khách "?", xe ngủ, xe dài 4, trạm hai phía, booster Lùi Lại. Để sau 1.0: nhà xe, khách đổi cột, đoàn khách. Chưa làm iOS (tài khoản Apple Developer 99 USD/năm). Chỉnh độ khó một lần trước 1.0 theo số liệu thử kín |
| 2026-12-23 | **CI trên `main` không kiểm lại bộ file PR đã kiểm** (chủ dự án yêu cầu): sau khi merge, job `gate` so mã cây file của `main` với các cây đã qua CI của PR; trùng thì bỏ qua, tiết kiệm ~3 phút Actions mỗi lần merge. Vẫn chạy đầy đủ khi hai PR merge sát nhau làm `main` khác bản đã kiểm |
| 2026-12-23 | **`Distribute` chỉ chạy tay** (chủ dự án chọn): tài khoản GitHub đã dùng 90% phút Actions của tháng, mỗi lần build bản thử mất 9–16 phút nên không tự chạy sau mỗi lần merge nữa |
| 2026-12-24 | **Bớt phút Actions thêm** (chủ dự án yêu cầu, tháng 12 hết quota): `Branch name` chỉ chạy khi mở / mở lại pull request (trước chạy cả mỗi lần push và sửa mô tả, 116 lượt, mỗi lượt tính tròn 1 phút); APK của `Distribute` chỉ build arm64 (bớt 2 lần biên dịch Dart AOT); bản store vẫn đủ kiến trúc |
| 2026-12-23 | **Icon app mới vui nhộn hơn** (chủ dự án chọn ảnh): xe buýt vàng nghiêng đang nhảy, ba khách giơ tay, nền tia nắng xanh, thay xe nhìn thẳng tối giản. Dùng thẳng ảnh gốc `assets/branding/icon_source.png`, `tools/generate_icons.py` chỉ thu nhỏ / bo góc, không chép thành sprite (ảnh không có lưới pixel nên chép sẽ nhoè) |
| 2026-12-23 | **Đổi tên game thành Rumbus** (chủ dự án chọn): "Bus Loop" có đơn nhãn hiệu Mỹ đang chờ xét và nhiều game trùng. Tên store "Rumbus: Color Bus Sort", tên dưới icon "Rumbus", logo trang chủ chỉ chữ `RUMBUS` (bỏ bảng `PIXEL`). Package đổi sang `com.chauvb.rumbus` vì app chưa lên Play (cần app mới trên Firebase; app AdMob chưa liên kết store nên giữ ID). Tên package Dart `busloop`, box `busloop_*_v1`, tên repo giữ nguyên |
| 2026-12-22 | **Component UI kiểu pixel** (chủ dự án duyệt bản thiết kế): thanh kéo, toggle, nút icon, hàng bấm, thông báo nhanh, đang tải và nút booster tự vẽ theo lưới 3 dp như nút và bảng, không dùng component Material mặc định. Cẩu Xe chờ chọn xe thì nút chuyển vàng ghi `Huỷ`, bỏ băng chỉ dẫn trên bãi; lời nhắc hiện thành thông báo nhanh |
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
| 2026-12-20 | **Đổi lối chơi sang "bãi xe kẹt"** (chủ dự án chọn sau khi chơi thử bản Distribute đầu tiên): lối chơi vòng xe không hấp dẫn vì người chơi không thấy tác động của quyết định, phần lớn đường vòng chỉ là xe chạy chờ, thắng mà không biết vì sao. Lối chơi mới: chạm xe trong bãi có đường trống ra trạm, khách sát lề cùng màu lên xe, trạm có ít chỗ đỗ. Chọn qua hai bản thử web; thay toàn bộ mục 1, 4–9. Các quyết định cũ về vòng, bến, làn, giãn cách xe, xe 20 chỗ, cụm khách, 60 tick / giây, 1x / 2x, khung nhìn của vòng, solver tìm kiếm, booster Hốt Hàng Đáy / +1 Xe Vòng / Xáo Làn **hết hiệu lực** |
| 2026-12-20 | Góp ý bản thử lần 1 (chủ dự án): xe nhỏ hơn để bãi chứa nhiều xe (bãi tới 11 × 11, 34 xe); **vùng khách là các cột như lối chơi cũ** (chỉ khách sát lề lên xe, cột tụt), thay hàng khách đơn; **trạm đón ở giữa** màn hình; **xe chạy chậm và tự nhiên** theo đường vòng quanh bãi, vào cua mượt, tăng tốc / phanh dần, lùi ra khi đầy |
| 2026-12-20 | **Engine theo lượt, không có thời gian**: một lần chạm xử lý xong mọi hệ quả và trả về sự kiện; hoạt cảnh phát lại sự kiện. Bỏ fixed-point và tick; vẫn giữ cấm `dart:math`, `double`, `/` trong `lib/engine/` |
| 2026-12-20 | **Đón khách**: xe tới trạm sớm nhất được ưu tiên, lấy ở cột cùng màu gần **cột neo** của chỗ đỗ nhất (trái trước khi bằng nhau). Ưu tiên theo thứ tự tới để kết quả không phụ thuộc hoạt cảnh. Kẹt kiểm tra ngay, không chờ |
| 2026-12-20 | **Xe dài 2 hoặc 3 tile, sức chứa 4 hoặc 6** (gấp đôi độ dài, ghế vẽ trên nóc xe). **Số màu tăng dần 2 → 6** theo màn (bỏ luật "mọi màn đủ 6 màu"). **5 chỗ đỗ** (màn 1: 4), tối đa 7 |
| 2026-12-20 | **Bộ sinh mới**: xếp xe ngẫu nhiên, loại bãi không gỡ được, sinh lời giải mẫu với tối đa `conc` xe ở trạm, dựng cột khách theo thứ tự lên xe của lời giải mẫu; kiểm tra bằng cách chơi lại lời giải mẫu trong engine (không cần solver tìm kiếm); **chấm độ khó bằng tỷ lệ thắng khi chạm bừa** (300 lượt). Bộ sinh bắt đầu lại từ phiên bản 1 |
| 2026-12-20 | **Booster mới**: Cẩu Xe (màn 3), +1 Chỗ Đỗ (màn 5, mỗi màn 1 lần), Xáo Màu (màn 7, chỉ đổi màu giữa xe cùng độ dài). **Hồi sinh = thêm 1 chỗ đỗ** (quảng cáo lần đầu, sau đó 150 xu). Kinh tế xu, giá, quà mở khoá giữ nguyên. Chủ dự án duyệt khi merge busloop#12 |
| 2026-12-20 | **Engine cũ chuyển vào `lib/engine/legacy/`** (và `test/engine/legacy/`) để engine bãi xe dùng đúng tên trong roadmap (`Bus`, `Column`, `LevelSpec`…) trong khi app vẫn chạy engine cũ tới giai đoạn 10. Dùng chung `Rng`, `BusColor`, `Passenger`, `PassengerKind`. Xe ở trạm là `ParkedBus` (xe + số khách + thứ tự tới), chỗ đỗ là chỉ số trong `Station` |
| 2026-12-20 | Bỏ nút **1x / 2x** (theo lượt thì không cần). Bảng độ khó và số đo ban đầu lấy từ bản thử (mục 9) |
| 2026-12-20 | Màn chơi mới (giai đoạn 10): **cảnh phát lại sự kiện** của engine theo thời gian (`LotScene`), engine không biết gì về hoạt cảnh; người chơi chạm tiếp được khi xe còn đang chạy. Thẻ thắng / kẹt chỉ hiện khi cảnh đã xong. Zoom làm tròn xuống bội số 16 px vật lý, trừ khi mất từ 1/3 kích thước trở lên (màn hình mật độ thấp) thì giữ kích thước thật; cảnh căn giữa theo chiều dọc. Chỗ đỗ vẽ dàn đều dưới vùng khách nên luôn nằm dưới cột neo. Cẩu Xe: bấm booster, chạm xe trong bãi, rồi mới trừ booster / xu. Booster cũ trong kho của bản thử bị bỏ (chưa phát hành). Phiên bản 0.2.0 |
| 2026-12-20 | Bộ sinh bãi xe phiên bản 1 (giai đoạn 9): **màn 1 cũng sinh tự động** (seed đạt khi mọi thứ tự chạm đều thắng), không vẽ tay. Màn của lối chơi cũ giữ ở `assets/levels/legacy/` tới giai đoạn 10 để bản app hiện tại vẫn chạy. Số xe tăng đều trong từng nhóm của bảng mục 9; từ màn 21 số xe và tỷ lệ xe dài quay vòng. Mã băm tính trên kích thước bãi, số chỗ đỗ, seed, từng xe (id, vị trí, độ dài, hướng, màu) và từng cột khách |
| 2026-12-20 | Theo góp ý chơi thử 0.2.0: **bỏ ký hiệu màu** trên khách và xe, chỉ phân biệt bằng màu (người mù màu khó hơn, chấp nhận); nóc xe ghi `số khách / sức chứa` bằng Nunito ExtraBold viền tối thay ghế (thử chữ số pixel 3 × 5 trước, khó đọc khi nhỏ). **Xe chạy ngay khi chạm**, chờ ở cổng cạnh chỗ đỗ nếu chỗ còn xe cũ; đường ngang rộng 2 tile, xe tới / xe đi mỗi bên một nửa, xe rẽ vào và xe lùi ra không cắt ngang nhau. Xe vẽ lại: đầu tròn, kính lớn, gương; đuôi vuông, tối, đèn đỏ. Xe to hơn: ô khách ≤ ô bãi (trước đây được to hơn 25%), zoom chỉ làm tròn xuống bội số 16 px khi mất ≤ 10% (trước đây mất tới ~1/3). Phiên bản 0.2.1 |
| 2026-12-20 | **ID AdMob thật** cho bản release (app `~3068320226`, đơn vị `revive_double`, `level_complete`); bản debug vẫn dùng ID mẫu. Máy thử phải đăng ký trong AdMob vì bản `Distribute` là bản release |
| 2026-12-20 | Giai đoạn 11 **chia 4 PR nhỏ** (11a 15 ngôn ngữ, 11b màn hình chính + cài đặt, 11c font + icon + splash, 11d trang store), mỗi PR `Distribute` riêng. **Font pixel chỉ cho tiêu đề lớn** (tên game, "Thắng!", "Kẹt!"; phải có dấu tiếng Việt; JA/KO/ZH/TH giữ Nunito / font hệ thống), chữ còn lại Nunito. **Màn hình chính gọn**, vào chơi nhanh. Ngôn ngữ mặc định theo máy, chọn tay ở 11b |
| 2026-12-21 | Màn hình chính và cài đặt (11b): ngôn ngữ chọn tay lưu trong `busloop_settings_v1` (trường `language`, không có thì theo điện thoại); cài đặt do một `SettingsCubit` chung giữ. Gói booster mua ở cửa hàng vẫn được cộng khi vào màn chơi (xu trên màn hình chính cập nhật sau lần chơi kế tiếp) |
| 2026-12-21 | Font tiêu đề lớn là **Handjet** đậm (chỉ font pixel OFL tìm được có đủ dấu tiếng Việt và chữ Nga). **Icon vẽ bằng sprite của game** (khách trên lề, ba xe, xe vàng ra đón) trên nền tối `#2A2F36`; splash cùng nền tối ở cả chế độ sáng / tối |
| 2026-12-21 | **Icon vẽ lại** theo góp ý: icon bằng sprite nhìn từ trên xuống (ba xe, khách) và các phương án kể lối chơi (xe thoát khỏi bãi kẹt) bị loại vì kém bắt mắt; chọn **xe buýt vàng nhìn thẳng mặt đỗ ở trạm, hai khách chờ, nền trời xanh trơn**. Không vẽ người trong xe, không vạch kẻ đường (trông như xe nằm ngang đường) |

| 2026-12-21 | Góp ý giao diện theo game cùng thể loại đang hot: **trạm vẽ đủ 7 chỗ nét đứt, chỗ chưa mở có khoá** (chạm = +1 Chỗ Đỗ), **chỗ VIP vĩnh viễn** cho người mua gói cửa hàng, **mũi tên hướng chạy** trên xe trong bãi (số khách chỉ hiện khi xe rời bãi). Thêm bước 11d, trang store lùi thành 11e. Chưa làm ngay |
| 2026-12-21 | Chốt mockup 11d: **4 chỗ mặc định + 2 khoá + 1 VIP = 7** (bỏ "5 chỗ đỗ"); chỗ khoá mở tối đa 2 lần mỗi màn; khung chỗ đỗ hẹp, cách xa, **bao trọn xe dài**, **xe sát mép trên**. **Xe rộng 15 px, kính tối**, mũi tên kiểu B (đầu tam giác đặc). **Số trên xe = chỗ còn trống**, hiện cả trong bãi, 0 thì ẩn |
| 2026-12-21 | 11d chia hai: **11d-1** phần vẽ (xe, mũi tên, số, 7 khung, 4 chỗ, sinh lại màn); **11d-2** chạm chỗ khoá, VIP, giá, làm sau khi chốt tiền tệ, đồng xu, booster. Cột neo tính theo 7 vị trí cố định (`C × (2i + 1) ~/ 14`), mở chỗ không làm xe trượt. Zoom bãi giảm nếu cần để đủ chỗ cho 7 khung |
| 2026-12-21 | Theo góp ý chơi thử 0.3.0 (10): **đón khách quét từng hàng, từ trái sang phải**, mỗi cột một khách mỗi lượt, xe cùng màu tới trước được ưu tiên; **bỏ cột neo** (vị trí chỗ đỗ không được ảnh hưởng kết quả: khó đoán, tối kị trong game giải đố). Cảnh tự chọn khung trống trên màn hình (hết cảnh xe chờ ở cổng khi còn khung trống). Combo đếm theo thứ tự xe chạy đi trên màn hình. **Đường đi một chiều T → R → B → L → Đ**, khung 1 thẳng hàng với L (11d-4). Khách đổi sang cột trống: ý tưởng, chốt sau |
| 2026-12-21 | Theo góp ý chơi thử 0.3.0 (12): **popup chuẩn hoá thành bảng trượt từ đáy** (dễ bấm một tay), nút **kiểu pixel** chung cho cả app; bảng thắng có thêm link **Trang chủ** dưới hàng "Nhân đôi xu" + "Màn tiếp". Vẽ **hàng rào** giữa đường Đ và vòng quanh bãi, chỉ một lối ra ở làn L, để đường một chiều T → R → B → L dễ hiểu (11d-5) |
| 2026-12-21 | Lỗi hàng chờ (góp ý chơi thử 0.3.0 (12)): chọn liền 3 xe khi trạm đầy thì xe vào chỗ không theo thứ tự và hai xe đè nhau. Nguyên nhân: engine trả chỗ ngay khi xe đầy nên nhiều xe được rời bãi hơn số khung trống trên màn hình, và xe chạy theo lịch thời gian nên xuyên qua nhau. **Chặn chạm khi trạm trên màn hình đầy** (như trạm đầy, kể cả Cẩu Xe), **xe chạy như giao thông** (giữ khoảng cách, nhường xe trên đường, giữ đường xe đang vào / ra), **cổng chung ở đầu làn L**, ngay lối mở hàng rào (11d-5) |
| 2026-12-21 | **Biểu tượng trong app là pixel art 16 × 16 vẽ trong code** (`PixelIcon`), cùng cách với sprite, có viền tối để dùng trên mọi nền; bỏ icon Material ở HUD, booster, xu, Trang chủ, Cài đặt, âm thanh, quảng cáo, Cửa hàng (11d-6) |
| 2026-12-21 | Nâng cấp giao diện (11d-6): **nhà ga trên vùng khách**, mỗi cột một cửa, hàng khách mờ đứng trong cửa; cảnh lấy thêm 0,5 ô khách (bãi nhỏ đi khoảng 2% khi màn hình thấp) và chiều cao dư dồn lên nhà ga trước (trước đây chia đều trên dưới, để lại dải đen dưới bãi). **Nền đen quanh vòng thành bãi cỏ** có cây cỏ động. Không kéo làn L, R sát bãi vì khung 1 phải thẳng hàng với L (11d-4) |
| 2026-12-21 | 11d-2 theo góp ý chủ dự án: **bỏ nút chơi lại trên HUD** (chỉ còn ở bảng kẹt); **bỏ booster +1 Chỗ Đỗ**, chạm chỗ khoá để mở (**100 xu**, không đủ thì **xem quảng cáo**), tối đa 2 chỗ khoá mỗi màn tính cả hồi sinh; **gói `remove_ads` thành Premium** (bỏ quảng cáo xen kẽ + chỗ VIP vĩnh viễn), chỗ VIP chưa mua hiện vương miện, chạm mở bảng Premium kèm link lợi ích; **xe chạy đều 8 tile/giây**, không tăng tốc trên đường dài. Analytics thêm `bay_open` (`paid_with`) và `vip` ở `level_start` |
| 2026-12-22 | Theo góp ý chủ dự án (11d-2): **xe ra khỏi bãi đi đường ngắn nhất tới lối ra** thay đường một chiều T → R → B → L (đi vòng xa, khó hiểu); xe ra T / R không có chỗ chờ ở cổng nên chờ trong bãi và chạy một mạch vào khung; T rộng 1,5 tile. **Tốc độ đều 8 tile/giây** cả khi vào khung. **"Trạm đầy" hiện trên xe vừa chạm** (mắt đang nhìn bãi). **Vùng khách lát gạch, có lan can** ngăn với cỏ. **Thanh booster xếp ngang**, số lượng cuối hàng, nút "!" mở bảng mô tả. **Bỏ thanh tiến độ trên HUD** (đã có chữ `Khách còn`) |
| 2026-12-22 | **Quà hằng ngày** (số là đề xuất, chủ dự án chưa chốt): vòng 7 ngày 20 / 30 xu, Cẩu Xe, 40 xu, Xáo Màu, 60 xu, ngày 7 100 xu + mỗi booster 1; xem quảng cáo nhân đôi; hiện từ khi thắng màn 1. **Lỡ một ngày là mất chuỗi, quay lại ngày 1** (chủ dự án chốt: quà sau càng giá trị, đi tiếp sau khi lỡ thì người chơi nhận quá nhiều). Số đặt trong `EconomyConfig`, chưa qua Remote Config |
| 2026-12-22 | Theo yêu cầu chủ dự án trước khi lên store: **icon vẽ lại tối giản**: **một xe buýt vàng nhìn thẳng mặt trước trên nền xanh sáng** (chủ dự án chọn trong 3 phương án: nhìn thẳng, có mặt cười, nhìn ngang có khách màu), ít chi tiết để sắc nét ở 48 × 48; bối cảnh lối chơi để cho Feature Graphic và ảnh chụp store. Đã thử và bỏ: nhà ga + khách (quá nhiều chi tiết), xe nhìn từ trên có mũi tên (trông như taxi), xe nhìn chéo ba phần tư (kém đẹp). **Màn hình chính là một cảnh pixel động** (trời, nhà ga, khách chờ, xe chạy trên đường, bãi cỏ) với **logo chữ pixel** `PIXEL` / `BUS LOOP` vẽ trong code thay chữ Handjet; tên game trên logo giữ tiếng Anh ở mọi ngôn ngữ |
| 2026-12-22 | **Bỏ chữ "Khách còn x / y" trên HUD** (chủ dự án, trước bản store đầu tiên): HUD chỉ còn nút về màn hình chính, số màn, xu, âm thanh; cột khách đã cho thấy còn bao nhiêu khách |
| 2026-12-22 | Theo yêu cầu chủ dự án: **nhạc nền êm, tự tổng hợp bằng numpy** (như hiệu ứng âm thanh, không mẫu bên thứ ba vì sắp lên store), tách khỏi hiệu ứng, mỗi thứ một mức âm lượng; **nút âm thanh trên HUD thành nút Cài đặt** mở cùng một bảng với màn hình chính (bỏ màn `SettingsScreen` riêng): hai thanh chỉnh, chạm icon tắt / mở hẳn, rung, ngôn ngữ. Nhạc trộn với nhạc của người chơi (không giành audio focus), dừng khi app vào nền |
| 2026-12-22 | Theo góp ý chủ dự án: **hiệu ứng luôn to hơn nhạc nền ở cùng mức** (nhạc -6 dB, hiệu ứng +5,6 dB); **tiếng chạm xe trên 300 Hz** để loa điện thoại phát được; **tiếng "tích" nhẹ khi bấm nút** pixel, công tắc và hàng chạm được (không kêu khi kéo thanh âm lượng) |
| 2026-12-23 | **Bỏ rung** (chủ dự án: game thường không cần rung; rung qua `HapticFeedback` của Flutter lại phụ thuộc công tắc rung khi chạm của máy nên nhiều máy không rung). Không tự điều khiển mô-tơ rung |
| 2026-12-21 | Bật lint **`unawaited_futures`** như Tents: lưu dữ liệu, quảng cáo, mua hàng, Firebase đều trả `Future`, quên `await` thì sai thứ tự và nuốt lỗi; gọi chạy nền có chủ ý thì bọc `unawaited(...)` |
| 2026-12-22 | **Hiệu ứng chạm xe và thắng màn** (chủ dự án chọn từ gợi ý): xe nhún khi chạm, lắc khi bị chặn, khách lên xe có vòng pop, tiếng pop và rung nhẹ; thắng màn có pháo giấy pixel và xu bay về ví. Chỉ là hình, không đổi luật; ví trên HUD tăng theo xu đáp dù xu đã lưu ngay |
| 2026-12-22 | **Thông báo cập nhật bằng Play In-App Updates** (chủ dự án yêu cầu trước khi lên store): mặc định linh hoạt (tải ngầm, màn hình chính mời khởi động lại, không chen giữa màn chơi); bắt buộc chỉ khi bản phát hành có độ ưu tiên ≥ 4, đặt bằng `IN_APP_UPDATE_PRIORITY` lúc tải lên (Play Console không có ô này); từ chối thì 3 ngày sau mới hỏi lại bản đó. Dùng `in_app_update` 4.2.x vì 5.x cần Flutter 3.44. Lưu lần từ chối ở box riêng `busloop_update_v1` thay vì thêm vào `GameStore` |
| 2026-12-22 | **Ngày đêm và thời tiết theo giờ trên máy** (chủ dự án yêu cầu): ngày / chạng vạng / đêm theo giờ địa phương, mưa / tuyết gieo mỗi 3 giờ từ ngày giờ (không ngẫu nhiên thật, để không nhảy kiểu trời khi đổi màn hình), tuyết chỉ tháng 12–2. Ánh sáng chỉ làm tối nền, vẽ trước xe và khách, nên 6 màu xe không đổi và vẫn tách rõ; khung chỗ đỗ vẽ sau ánh sáng để giữ màu cảnh báo |
| 2026-12-22 | **Cửa hàng thành màn hình riêng** (chủ dự án yêu cầu, để sau này bán thêm booster hay sản phẩm khác): một thẻ mỗi sản phẩm, sản phẩm khai báo trong enum `ShopProduct`. Chưa có giá trên Play thì nút ghi **"Sắp có"** (thay `…` khó hiểu). Bảng Premium giữ cho chỗ VIP; quyền riêng tư quảng cáo chỉ còn ở Cài đặt |
| 2026-12-22 | **Font tiêu đề pixel đổi sang Pixel Bus Sans** (chủ dự án chọn trong 4 mẫu: Handjet hiện tại, Handjet Black, Pixel Bus Sans, Galmuri11): Handjet nét gầy, dấu tiếng Việt dính vào chữ. Pixel Bus Sans là Pixelify Sans tự thêm chữ tiếng Việt; tiếng Nhật, Hàn, Trung dùng Fusion Pixel (cắt theo chuỗi trong app), tiếng Thái giữ Nunito. Mọi font OFL |
| 2026-12-22 | **Xe chạy sau bám theo xe đang rẽ vào khung** (chủ dự án chọn, sau góp ý "chạm lần lượt 2 xe, xe sau đứng im chờ xe đầu vào ô"): trước là xe đang rẽ vào giữ trọn đường còn lại với mọi xe, nên xe sau chỉ chạy khi xe đầu gần vào khung. Nay xe sau đi cùng chiều trên cùng đường thì bám theo như giao thông; chỗ cắt ngang vẫn giữ như cũ (mục 4.8) |
| 2026-12-23 | **Bản phát hành công khai phải có tên phiên bản `1.x.x`** (chủ dự án yêu cầu): `0.x.x` chỉ dùng cho thử nội bộ / thử kín; trước bản production đầu tiên trên Play nâng lên `1.0.0` |
| 2026-12-23 | **Trạm trên màn hình tách khỏi engine, xe vào khung đúng thứ tự chạm** (chủ dự án chốt): engine vẫn quyết định ngay lúc chạm (chắn, trạm đầy, khách lên xe nào). Trên màn hình khung chỉ trống khi xe cũ lùi ra hẳn; xe chạm không giữ khung sẵn mà xếp hàng theo thứ tự chạm, xe đầu hàng vào khung trống trước. Tối đa số xe chờ bằng số khung đang mở, quá thì báo "Đường đầy". Xe ra R chờ ở đầu làn R; xe ra T vẫn chờ trong bãi (T bị quét đuôi). Thay luật "trạm trên màn hình cũng tính" (11d-5) |
| 2026-12-23 | **Người chơi tự chọn cảnh vật** (chủ dự án yêu cầu): giữ bảng Cài đặt, thêm một dòng "Cảnh vật" mở bảng nhỏ chọn giờ (tự động / ngày / hoàng hôn / đêm) và thời tiết (tự động / nắng / mưa / tuyết) riêng; tuyết chọn tay được mọi tháng. Không tách màn hình cài đặt riêng vì mới có ít mục |
| 2026-12-23 | **Xe ở màn hình chính nhìn ngang** (chủ dự án): người và nhà ga vẽ nhìn thẳng nên xe nhìn từ trên trông lạc; xe trong màn chơi giữ nhìn từ trên vì lối chơi cần thấy hướng xe |
| 2026-12-23 | **Xe ở màn hình chính vào làn ngẫu nhiên, luôn có xe** (chủ dự án đề xuất): mỗi làn 3 vị trí trục Y cố định, 3 tốc độ chậm / vừa / nhanh; xe vào làn theo nhịp, vị trí, tốc độ, màu, độ dài ngẫu nhiên nhưng tất định theo số thứ tự xe; nhịp đủ dày để làn không bao giờ trống. Xe cùng vị trí không đâm nhau (xe mới đổi vị trí hoặc chạy chậm), vượt nhau ở vị trí khác, xe gần vẽ đè xe xa; xe làn trên được che khách trên vỉa hè. Thay cách cũ xe cách đều, cùng tốc độ (như băng chuyền) |
| 2026-12-23 | **Bỏ thời tiết mưa, thêm cảnh mùa đông và Giáng sinh** (chủ dự án yêu cầu): mưa khó vẽ đẹp nên bỏ; tuyết là cảnh mùa đông (tuyết đọng, người tuyết, áo khoác, mũ len hồng / nâu, khăn), không bắt buộc tuyết rơi nên màn chơi không có bông tuyết. Trang trí Giáng sinh khi có tuyết và từ 1/12 tới 6/1. Đồ của khách không trắng (lẫn nền ô khách) và không trùng màu xe |
| 2026-12-23 | Chủ dự án chốt (`feat/up-bus-wait-lane`): **xe ra T / R chạy ra ngay và nối đuôi trên T** (góp ý: chạm xe hướng lên mà xe đứng im vài giây), thay cho chờ trong bãi (xe ra T) và chờ ở đầu làn R (xe ra R); mũi xe đầu hàng cách làn L nửa tile. Chủ dự án chốt: **đuôi xe quẹt qua xe khác khi vào cua là bình thường**, không đào sâu T (bản thử T sâu 2,5 tile bị loại vì bố cục mất cân bằng). Thanh booster bỏ ô "i" (nhấn giữ nút để xem giải thích, bảng mở khoá booster nhắc cách này) và bớt đệm (trên 14 → 6, dưới 8 → 4 dp) |
| 2026-12-24 | **Số trên thẻ booster vẽ bằng chữ số pixel tay** thay cho font Pixel Bus Sans (chủ dự án góp ý x2 trông như x8); nút về trang chủ trong màn chơi thành mũi tên quay lại như Cửa hàng |
| 2026-12-24 | **Giảm quà hằng ngày** (chủ dự án chốt, chống lạm phát xu): vòng 7 ngày chỉ có xu: 10 / 10 / 20 / 20 / 30 / 35 / 50 (175 xu, trước 250 xu + 4 booster). "Nhận x2" vẫn nhân đôi. Bảng quà vẫn đóng gói trong app, không qua Remote Config |
| 2026-12-24 | **Cửa hàng xu** (chủ dự án chốt, duyệt mockup): mỗi món một hàng, tên ghi rõ món, nút giá bên phải, thẻ `-N%` góc trên phải. x1 mỗi loại 100 xu làm "chim mồi", combo x3 mỗi loại 270 xu, ưu đãi tuần 1 Cẩu Xe + 1 Xáo Màu 100 xu (giảm 50%, một lần mỗi tuần lịch, thứ Hai đến Chủ nhật). Game offline nên chống chỉnh giờ bằng tuần của lần mua gần nhất: lùi giờ không mua thêm, chỉnh tới chỉ mượn ưu đãi tuần sau. Số xu ở thanh trên cửa hàng. Chấm đỏ ở nút Cửa hàng khi ưu đãi tuần chưa mua, từ khi Cẩu Xe mở. Giá qua Remote Config |
| 2026-12-24 | **Huy hiệu VIP ở màn hình chính** (chủ dự án chọn phương án C trong 3 mockup): huy hiệu pixel vàng vương miện + "VIP" cạnh nút quà điểm danh, chạm mở bảng Premium. **Premium tặng ngay 500 xu** (chủ dự án hỏi 1000 có nhiều không, chọn 500 để không lệch kinh tế xu: bằng 5 booster lẻ); chỉ tặng lúc mua, khôi phục không tặng |
| 2026-12-24 | **Số dùng Nunito ở mọi chỗ** (chủ dự án: chữ số pixel vẽ tay xấu, chỗ Nunito chỗ pixel mất đồng bộ), bỏ `PixelDigitsWidget`; tiêu đề pixel giữ nguyên. Biểu tượng pixel vẽ theo ô nguyên pixel vật lý để không vỡ ở cỡ nhỏ. **Huy hiệu VIP bỏ vương miện** (vỡ ở cỡ huy hiệu): chữ "VIP" Nunito giãn rộng trên khung vàng, 2 đốm lấp lánh pixel (chủ dự án chọn kiểu C trong 3 mockup). Nút quà ở màn hình chính thành nút pixel nổi; Cửa hàng bỏ icon ở tiêu đề, thẻ Premium bỏ mô tả, đã mua thì thẻ "Đã kích hoạt" cạnh tên thay dòng "Đã mua" |
| 2026-12-24 | **Gói mua bằng tiền cộng vào kho ngay khi Play giao hàng**, ở bất kỳ màn nào đang mở (màn hình chính, cửa hàng, màn chơi), thay vì chỉ màn chơi cộng (chủ dự án báo xu không hiện ngay sau khi mua). Thay quyết định 2026-12-21 "xu trên màn hình chính cập nhật sau lần chơi kế tiếp" |
| 2026-12-24 | **Xu và booster chỉ đổi qua một `Wallet`** (chủ dự án yêu cầu: một khối xử lý tiền trong game, chỉ công khai vài API, hai yêu cầu cùng lúc không được gây lỗi): mọi thay đổi xếp hàng chạy lần lượt, quyết định dựa trên kho tại lượt của mình, phần ghi đi kèm chạy trong cùng lượt; `check_conventions` chặn ghi kho ngoài ví (mục 3.3). Chống sửa save trên máy root / giả giao dịch Play cần server, chưa làm |
| 2026-12-24 | **Hàng Play giao được cộng đúng một lần nhờ hai bộ đếm chỉ tăng** (đã giao ở `busloop_premium_v1`, đã cộng ở `Inventory.received`), cộng và ghi nhận trong một lần ghi; bỏ cờ "chưa cộng" (`unclaimedPacks`, `coinsDue`) vì phải ghi hai box, tắt app giữa chừng thì cộng đôi. Save cũ đọc thành bộ đếm |
| 2026-12-24 | **Lưu giao dịch Play kèm mã trước, rồi mới đóng đơn** (chủ dự án duyệt): bỏ `autoConsume` của plugin vì app tắt giữa chừng thì mất gói đã trả tiền; giao dịch còn dở được nhận lại khi mở app. Quà ngày, ưu đãi tuần ghi cùng một lần với xu |
| 2026-12-24 | **Thử thách hằng ngày thành lịch tháng** (chủ dự án duyệt mockup): nút lịch vuông cạnh nút Chơi, màn lịch có sao / bỏ lỡ / khoá / hôm nay, tự lùi về ngày bỏ lỡ gần nhất trong tháng sau khi giải hôm nay, mọi ngày +20 xu (cả chơi bù), cúp đồng 10 / bạc 20 / vàng đủ tháng và bộ sưu tập cúp. Sao dùng icon Flutter thay pixel. Ngày đã giải lưu trong `Inventory.received` cùng lần ghi với xu (mục 9) |
| 2026-12-24 | **Barie mở bằng thẻ từ, chìa chỉ mở xe khoá** (chủ dự án chốt sau mockup màn 48): thay "barie dùng chung chìa" để một màn có đủ 2 xe khoá và 2 barie; thẻ vàng / bạc hình chữ nhật. Barie cỡ cũ trong bãi (không đặt ngoài bãi vì vướng xe chạy vòng), mở từ màn 40 (đề xuất), 1–2 mỗi màn. **Ô bãi rộng tới 18 px sprite, xe giữ 16** (bỏ dải trời, đất hai bên) để barie không sát xe; không bớt hàng khách; màn hình thấp giữ ô 16. **Xe khoá phủ tối + viền hồng vuông góc**, ổ khoá cỡ cũ (ổ to gấp đôi trông như xe vàng / xe "?") |
| 2026-12-24 | **Barie từ màn 40, mỗi màn 1–2 cái** (chủ dự án chốt): màn 40 có 1 barie, từ màn 41 mọi màn có 1 hoặc 2 barie ngẫu nhiên (không có màn nào từ 40 thiếu barie); `generatorVersion` 4 chỉ thêm barie và thẻ, bãi và lời giải mẫu giữ nguyên |
| 2026-12-25 | **Nút thử thách hiện sẵn, khoá tới màn 10** (chủ dự án báo cập nhật app xong không thấy tính năng, chơi tới màn 10 mới thấy): trước màn 10 nút lịch xám có ổ khoá, chạm thì báo màn mở; mốc mở giữ màn 10 |
| 2026-12-25 | **Lưu màn đang chơi dở** (chủ dự án yêu cầu): thoát giữa màn rồi vào lại thì chơi tiếp, cả thử thách hằng ngày; thay cách cũ vào lại là chơi từ đầu. Lưu trạng thái bãi sau mỗi thay đổi, không lưu chuỗi nước đi, để bản cập nhật app không làm hỏng ván cũ (mục 3.3) |
| 2026-12-25 | **Duyệt mockup cổng không gian** (mục 4.13): kiểu A hố xoáy màu ngọc, một cặp cố định mỗi màn, hai chiều, hai cổng không cùng hàng / cột để xe không chạy vòng mãi. Vẫn để sau 1.0, chưa sửa code |
| 2026-12-25 | **Nút chơi lại trở lại HUD, cạnh nút Cài đặt** (chủ dự án): thay quyết định 11d-2 chỉ có ở bảng kẹt, vì thoát ra vào lại không còn là cách chơi lại. Hỏi lại trước khi xoá ván vì booster và xu đã dùng không hoàn lại |
| 2026-12-26 | **Khoá và barie không được tự khoá mình** (chủ dự án báo thử thách 24/12 kẹt khi còn 3 chỗ trống): bộ sinh loại cách đặt khiến khách cầm chìa / thẻ chỉ lên được xe nằm sau chính khoá / barie đó (mục 8.4). `generatorVersion` 5, màn 35+ và thử thách hằng ngày đổi chỗ khoá, barie; làm được vì chưa tới 1.0 |

## 13. Còn cần chốt

| Mục | Cần trước giai đoạn | Ghi chú |
|---|---|---|
| Giá gói Premium trên Play (mã `remove_ads` giữ nguyên, nay gồm chỗ VIP) | 12 | Đã chốt gói (2026-12-21); giá đặt trên Play Console |
| Tốc độ hoạt cảnh xe, nhịp khách lên xe | 10 | Giá trị mục 4.8 lấy từ bản thử; chốt khi chơi trên máy thật |
| Kiểm tra nhãn hiệu "Rumbus" (Google Play, USPTO, WIPO) | 12 | Tên đã chọn 2026-12-23; chủ dự án tự tra trước khi lên store |
