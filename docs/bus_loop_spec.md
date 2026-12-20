# Game Design & Technical Specification — Bus Loop 2D

> [!WARNING]
> Bản spec gốc của **lối chơi cũ** (xe chạy vòng), chỉ còn giá trị lịch sử: ngày 2026-12-20 dự án đổi sang lối chơi "bãi xe kẹt". **Nguồn sự thật là [`roadmap.md`](roadmap.md).**

> [!IMPORTANT]
> Tài liệu này khóa toàn bộ thiết kế sản phẩm (GDD), bố cục UI/UX, cơ chế giao thông chống đè xe, quy tắc toán học cho xe 30 khách, và kiến trúc kỹ thuật để sẵn sàng bước vào giai đoạn **thiết kế UI (Figma)** hoặc **lập trình bản sản phẩm (MVP)**.

---

## 1. Tổng quan sản phẩm (Product Overview)

- **Thể loại:** 2D Hybrid-Casual Puzzle (*Gravity Columns + Bus Loop Conveyor*).
- **Nền tảng mục tiêu:** Mobile dọc (9:16 — iOS / Android) & Web/Mini-game.
- **Triết lý thiết kế (Core Pillars):**
  1. **1 chạm = nhiều giây thỏa mãn (Low Tap, High Flow):** Xe chở nhiều khách (**30 khách/xe**), map lớn có chiều sâu (180–600+ khách), giảm tối đa thao tác lặp gây mỏi tay.
  2. **Đọc bàn trong 1 giây:** Chỉ đón khách ở **hàng đáy**, các cột tự thụt xuống theo trọng lực — mắt người chơi chỉ cần quét đúng 1 đường ngang duy nhất.
  3. **100% Đồ họa 2D gọn nhẹ:** Không cần 3D art hay animation đi lại phức tạp; dùng hình học bo góc 2D + bóng/highlight + animation vật lý mượt (squash & stretch, gravity bounce, traffic merge).

---

## 2. Bố cục màn hình & Tối ưu không gian (UI/UX Layout — 9:16)

Thay vì đặt vòng đường nằm riêng bên dưới (gây lãng phí khoảng trống ở giữa đảo đường), **vòng đường xe bus sẽ bao quanh trực tiếp khu vực khách đứng**:

```mermaid
flowchart TD
    HUD["TOP HUD (~10%)<br/>Level • Progress Bar 0-100% • Badge 3/5 🚌 • 1x/2x • Cài đặt"]
    ARENA["MAIN ARENA (~62%)<br/>Vòng đường 1 chiều ngược kim đồng hồ bao quanh Quảng trường khách<br/>- Trong lòng vòng: 10-12 cột khách (hiển thị 10-12 hàng đáy, mép trên fade mờ)<br/>- Cạnh đáy đường: chạy Trái -> Phải sát hàng khách đáy<br/>- Góc Dưới-Trái: Lối nhập làn từ bến chờ<br/>- Góc Dưới-Phải: Lối thoát thẳng ra ngoài màn hình"]
    DEPOT["BUS DEPOT (~20%)<br/>3-4 làn xe xếp hàng nối đuôi chờ xuất bến<br/>Chỉ xe đầu mỗi làn bấm được; xe sau tự tiến lên"]
    FOOTER["BOOSTER BAR (~8%)<br/>🚐 Hốt Hàng Đáy  |  🛣️ +1 Xe Vòng  |  🔀 Xáo Làn Chờ"]

    HUD --> ARENA --> DEPOT --> FOOTER
```

### Chi tiết từng vùng hiển thị
1. **Top HUD (~10% chiều cao):**
   - **Thanh Progress Bar:** Chạy mượt từ `0% → 100%` theo tỷ lệ khách đã đón (kèm nhãn nhỏ kiểu `142 / 360`).
   - **Badge vòng xe tối giản:** Hiển thị gọn dạng `3/5 🚌` (chuyển màu đỏ + rung nhẹ khi đầy `5/5`).
   - **Nút tốc độ:** Toggle `1x` ↔ `2x` (nhân đôi tốc độ xe chạy, tốc độ rơi trọng lực và tốc độ lên xe).
   - **Nút phụ:** Âm thanh 🔊/🔇, Chơi lại ↻.
2. **Main Arena (~62% chiều cao):**
   - **Quảng trường khách (Inner Clipped Viewport):**
     - Dùng **clip mask** theo chiều cao cố định (chỉ hiển thị khoảng **10–12 hàng gần đáy nhất**), dù tổng số khách mỗi cột có thể sâu 30–60 hàng.
     - **Mép trên có lớp gradient mờ (fade-out)** để người chơi cảm nhận rõ phía trên vẫn còn rất nhiều khách đang chờ tụt xuống.
     - **Hàng đáy (Boarding Curb):** Có vạch vàng nét đứt + nền sáng nhẹ để làm nổi bật các khách đang sẵn sàng lên xe.
   - **Vòng đường bao quanh (Surrounding Loop):**
     - Hình chữ nhật bo tròn 4 góc ôm sát Quảng trường khách.
     - **Chiều chạy:** Ngược chiều kim đồng hồ (Cạnh đáy: **Trái → Phải**, Cạnh phải: **Dưới → Trên**, Cạnh trên: **Phải → Trái**, Cạnh trái: **Trên → Dưới**).
     - **Lối nhập làn (Entry Ramp — Góc dưới-trái):** Đường cong nối từ bến xe phía dưới nhập trực tiếp vào đầu cạnh đáy để xe vừa vào vòng là **đón khách ngay lập tức**.
     - **Lối thoát (Exit Road — Góc dưới-phải):** Nhánh đường tách thẳng sang mép phải màn hình.
3. **Bus Depot (~20% chiều cao):**
   - 3–4 làn dọc, mỗi làn là một hàng xe xếp nối đuôi nhau (hiển thị 2–3 xe đầu làn, mép dưới fade mờ tương tự hàng khách nếu còn nhiều xe phía sau).
   - Có thể hiển thị thêm tổng số xe còn lại ở bến (VD: `Còn 9 🚌`) nếu cần.
4. **Footer Booster Bar (~8% chiều cao):**
   - `🚐 Hốt Hàng Đáy`: Quét sạch 1 hàng đáy hiện tại giúp toàn bộ cột tụt xuống mở màu mới.
   - `🛣️ +1 Xe Vòng`: Tăng giới hạn xe tối đa trên vòng từ `5 → 6` (dùng trong màn đó).
   - `🔀 Đổi Bến` *(tùy chọn mở rộng)*: Đẩy xe đầu mỗi làn xuống cuối hoặc tráo màu đầu làn.

---

## 3. Vòng đời xe Bus & Cơ chế giao thông (Core Mechanics)

```mermaid
stateDiagram-v2
    [*] --> WaitingInDepot: Sinh màn chơi
    WaitingInDepot --> MovingToEntry: Người chơi chạm xe đầu làn
    MovingToEntry --> MergingToLoop: Tới điểm nhập làn (góc Dưới-Trái)
    MergingToLoop --> Looping: Khi khe hở trên vòng >= minGap
    Looping --> FullSeekingExit: Đủ 30/30 khách
    FullSeekingExit --> ExitingOffscreen: Tới ngã rẽ góc Dưới-Phải
    ExitingOffscreen --> [*]: Ra khỏi mép phải màn hình
```

### 3.1. Cơ chế đón khách ở hàng đáy & Trọng lực
- **Điều kiện đón:** Xe đang ở trạng thái `Looping`, di chuyển trên **cạnh đáy (Trái → Phải)**, còn chỗ (`passengers < 30`), và đi ngang qua cột `c` có khách ở hàng đáy (`columns[c][0]`) trùng màu với xe.
- **Nhịp đón (Boarding Cadence):** Khoảng `70–85ms` giữa 2 lần đón liên tiếp của cùng 1 xe (ở tốc độ `1x`) để mắt người chơi kịp nhìn từng khách nhảy lên xe theo chuỗi nhịp điệu.
- **Trọng lực cột (Column Gravity):**
  - Ngay khi khách `columns[c][0]` bắt đầu nhảy lên xe, toàn bộ khách phía trên trong cột `c` rơi xuống 1 bậc với gia tốc trọng lực (`g ≈ 40 rows/s²`) kèm độ nảy nhẹ khi chạm đáy.
  - Khách mới tụt xuống chạm hàng đáy có thể **được đón ngay lập tức** bởi chính xe đó (nếu chưa đi qua khỏi vùng đón của cột) hoặc bởi xe chạy ngay phía sau!

### 3.2. Cơ chế chống đè xe & Nhập làn tự nhiên (Anti-Overlap Traffic)
Để khắc phục hoàn toàn hiện tượng xe nhảy vào vòng hoặc đè lên nhau:
1. **Khoảng cách an toàn trên vòng (`minGap`):**
   - Mọi xe trên vòng chạy theo tham số tọa độ đường cong `s ∈ [0, perimeter)`.
   - Giữ `minGap = 1.35 × busLength`.
   - Trước khi cập nhật vị trí xe `i`, tính khoảng cách tới xe đi ngay phía trước `aheadDist`. Nếu `aheadDist < minGap`, xe `i` **tự động giảm tốc** bằng tốc độ xe trước (hoặc phanh nhẹ giữ đúng `minGap`).
2. **Nhập làn mượt từ bến chờ (`MovingToEntry` → `MergingToLoop`):**
   - Khi user bấm chọn xe đầu làn, xe không teleport mà **chạy theo đường cong Bézier** từ vị trí bến lên điểm chờ nhập làn ở **góc dưới-trái**.
   - Các xe xếp nối đuôi phía sau trong làn đó **tự động chạy nối đuôi tiến lên** thế chỗ đầu làn.
   - Tại điểm nhập làn, nếu có xe trên vòng đang nằm trong vùng `[-minGap, +minGap]` quanh điểm nhập, xe mới **dừng chờ nhịp ~0.15–0.3s** rồi nhập làn mượt ngay sau khi khe trống mở ra.
3. **Thoát vòng tự nhiên (`FullSeekingExit` → `ExitingOffscreen`):**
   - Khi xe đạt `30/30` khách, xe **ngừng đón thêm**, bật hiệu ứng "Đầy xe" (nháy đèn, viền sáng xanh/vàng, nhả 1 đợt pháo giấy nhỏ) và tăng nhẹ tốc độ (`1.25x`).
   - Ngay khi tới **ngã rẽ góc dưới-phải**, xe không rẽ lên cạnh phải mà **chạy thẳng theo nhánh lối ra sang mép phải màn hình** rồi biến mất, đồng thời **trả lại 1 slot trên vòng** ngay lúc rẽ khỏi vòng chính.

### 3.3. Điều kiện Thắng / Thua (Win / Traffic Jam)
- **Thắng màn:** `remainingPassengers === 0` và không còn khách nào đang nhảy lên xe.
- **Thua (Kẹt vòng xe — Traffic Jam):**
  - Số xe đang chiếm dụng vòng (`Looping + MergingToLoop`, không tính xe đang `ExitingOffscreen`) đạt mức tối đa (`maxLoopBuses`, mặc định `5`).
  - Không có khách nào đang trong trạng thái nhảy lên xe.
  - **Không có bất kỳ xe nào trên vòng** trùng màu với bất kỳ khách nào đang đứng ở **hàng đáy**.
  - Trạng thái này duy trì liên tục **1.5 giây** → kích hoạt thông báo Kẹt Xe (cho phép xem quảng cáo thưởng dùng Booster cứu hoặc Chơi lại).

---

## 4. Quy tắc Toán học & Sinh màn chơi (Level Generation)

### 4.1. Luật chia hết cho 30 (Strict 30-Multiple Rule)
> [!NOTE]
> Vì mọi xe bus đều có sức chứa cố định **30 khách**, tổng số khách của **mỗi màu `C`** trong một màn chơi bắt buộc phải là **bội số của 30** (`30, 60, 90, 120...`).

- Tổng số khách màn chơi: `TotalPassengers = Σ (k_c × 30)`.
- Tổng số xe bus của màn: `TotalBuses = TotalPassengers / 30`.
- **Ví dụ thực tế:**
  - Màn dễ (4 màu, mỗi màu 60 khách): **240 khách** = **8 xe bus** (chỉ cần đúng 8 cú chạm để phá đảo!).
  - Màn trung bình (5 màu, mỗi màu 90 khách): **450 khách** = **15 xe bus**.
  - Màn khó (6 màu, mỗi màu 90–120 khách): **600 khách** = **20 xe bus**.

### 4.2. Thuật toán sinh màn đảm bảo 100% giải được (Solvable Generator)
1. **Bước 1 — Phân bổ khách vào các cột (Board Synthesis):**
   - Tạo túi khách chứa đúng `k_c × 30` khách cho mỗi màu `C`.
   - Rải khách vào `N` cột (8–12 cột) theo **mẫu phân cụm có kiểm soát** (dải màu / cụm 2–4 khách cùng màu liền kề) thay vì random trắng hoàn toàn, giúp người chơi nhìn thấy các "mạch màu" thỏa mãn khi cột tụt xuống.
2. **Bước 2 — Mô phỏng chọn xe & Kiểm tra không kẹt (Simulation Solver):**
   - Chạy mô phỏng đón khách ở hàng đáy với sức chứa `30 khách/xe` và tối đa `maxLoopBuses` xe trên vòng:
     - Ưu tiên chọn màu đang xuất hiện nhiều ở hàng đáy (hoặc 1–2 lớp sát đáy).
     - Ghi nhận thứ tự mảng xe `[Bus_1, Bus_2, ..., Bus_M]` giải được toàn bộ bàn mà không bao giờ bị kẹt vòng.
3. **Bước 3 — Chia vào 3–4 làn bến chờ (Depot Distribution):**
   - Phân bổ `[Bus_1 ... Bus_M]` lần lượt vào 3–4 làn chờ, có thể hoán đổi nhẹ trong cửa sổ nhỏ (window = 2–3) để tạo chiều sâu chiến thuật mà vẫn giữ nguyên lời giải hợp lệ.

### 4.3. Bảng cân bằng tiến trình (Progression Curve)

| Giai đoạn | Số màu | Số cột | Tổng khách | Tổng số xe (30/xe) | Làn chờ | Max xe trên vòng |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Màn 1 (Onboarding)** | 3 | 8 | 180 | 6 xe | 3 làn | 5 xe |
| **Màn 2–5 (Early)** | 4 | 10 | 240–300 | 8–10 xe | 3 làn | 5 xe |
| **Màn 6–15 (Mid)** | 5 | 10 | 360–450 | 12–15 xe | 3–4 làn | 5 xe |
| **Màn 16+ (Hard / Boss)** | 6 | 12 | 540–720 | 18–24 xe | 4 làn | 5 xe |

---

## 5. Animation, VFX & Audio (2D Juice)

- **Xe Bus:**
  - Thân xe nhún nảy nhẹ (`squash & stretch`) mỗi lần có khách nhảy lên.
  - Thanh tiến độ trên nóc xe đầy dần từ `0 → 30` kèm số ghế trống đếm ngược rõ nét (`30 → 0`).
  - Đèn pha phía trước sáng rực + nhả khói trắng mini khi rẽ ra lối thoát.
- **Hành khách:**
  - Nhảy vòng cung từ vỉa hè vào cửa xe đang chạy.
  - Khách hàng đáy nhún nhẹ theo nhịp chờ xe; cả cột phía trên rơi xuống có độ nảy mềm khi chạm đáy.
- **Âm thanh (Audio Feedback):**
  - Tiếng *pop* khi khách lên xe **tăng cao độ (pitch) dần** theo chuỗi combo liên hoàn.
  - Tiếng còi *bíp bíp* vui tai + hợp âm chuông khi xe đủ 30 khách rẽ ra lối thoát.
  - Tiếng còi trầm cảnh báo khi vòng đầy `5/5` mà người chơi bấm thêm xe.

---

## 6. Cấu trúc dữ liệu & Kiến trúc kỹ thuật (Technical Spec)

### 6.1. Data Schema (JSON Level Config)
```json
{
  "levelId": 1,
  "name": "Bến Xe Trung Tâm",
  "cols": 10,
  "visibleRows": 11,
  "busCapacity": 30,
  "maxLoopBuses": 5,
  "depotLanes": 3,
  "colors": ["R", "B", "Y", "G"],
  "colorCounts": { "R": 60, "B": 60, "Y": 60, "G": 60 },
  "pattern": "clusters"
}
```

### 6.2. Gợi ý Công nghệ triển khai (Tech Stack)
- **Dựng bản thử nghiệm nhanh / Web / Telegram Mini-App:** HTML5 Canvas / PixiJS + TypeScript.
- **Phát hành App Store & Google Play:**
  - **Unity 2D (URP 2D):** Mạnh nhất nếu định gắn đầy đủ SDK quảng cáo (AdMob / AppLovin MAX / IronSource), Firebase Analytics và tối ưu hiệu năng 60fps trên máy Android yếu.
  - **Godot 4 (2D):** Rất nhẹ, gọn, mã nguồn mở, build nhanh cho solo dev.
  - **Flutter + Flame Engine:** Rất hợp nếu bạn đã quen sẵn hệ sinh thái Flutter/Dart.

### 6.3. Điểm gắn Monetization tự nhiên (cho bản thương mại)
- **Rewarded Ads (Quảng cáo thưởng):**
  - Cứu thua khi kẹt vòng (`Revive`: tự động hốt 1 hàng đáy + cộng thêm 1 slot vòng).
  - Nhận thêm Booster (`🚐 Hốt Hàng Đáy`, `🛣️ +1 Xe Vòng`).
- **Interstitial Ads:** Hiển thị nhẹ nhàng sau mỗi 2–3 màn thắng (không hiện ở 3 màn đầu để giữ retention).
- **IAP:** Gói **No Ads**, gói Booster Bundle.

---

## 7. Câu hỏi mở cần bạn chốt trước khi code / design
1. **Màn 1 (Tutorial):** Bạn muốn màn 1 vẫn giữ chuẩn **30 khách/xe** (180 khách = 6 xe) hay cho nhỏ hơn (15 khách/xe) để người chơi thắng màn đầu trong 20 giây?
2. **Engine mục tiêu:** Bạn dự định làm app thật bằng **Unity, Godot, Flutter hay Web/React Native**?
3. **Bước tiếp theo:** Bạn muốn mình dựng luôn **Prototype v3** chạy đúng 100% theo bản Spec này để test thực tế cảm giác vòng bao quanh + lối ra góc dưới-phải + chống đè xe không?
