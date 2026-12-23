# Checklist cấu hình Firebase, AdMob, Play cho Rumbus

Làm theo thứ tự. Mỗi bước có ô `[ ]` để đánh dấu. Lệnh viết cho macOS / Linux
(Terminal); chỗ nào Windows khác thì có ghi riêng.

Các giá trị mẫu dưới đây (`pixel-bus-loop`, `upload`, `internal-testers`) có thể đổi,
nhưng nếu đổi thì dùng đúng giá trị đó ở các bước sau.

---

## 0. Chuẩn bị trên máy

- [ ] **JDK** (có lệnh `keytool`). Kiểm tra:

  ```bash
  keytool -help
  ```

  Không có thì cài Android Studio (đã kèm JDK) hoặc `brew install openjdk@17`.
- [ ] **GitHub CLI**, đã đăng nhập:

  ```bash
  gh auth login
  ```

- [ ] (Tuỳ chọn, cho bước 3 bằng lệnh) **Google Cloud CLI**:

  ```bash
  gcloud auth login
  ```

---

## 1. Tạo project Firebase

1. [ ] Mở <https://console.firebase.google.com> → **Create a project**.
   - Tên: `Pixel Bus Loop`.
   - **Project ID**: bấm biểu tượng bút để sửa thành `pixel-bus-loop` (hoặc
     tên khác còn trống). **Ghi lại**, không đổi được sau này.
   - **Google Analytics: bật**, chọn tài khoản Analytics (tạo mới cũng được),
     vùng **Vietnam**.
2. [ ] Trong project: **Add app → Android**.
   - Android package name: `com.chauvb.rumbus` (phải đúng từng chữ; app cũ `com.chauvb.busloop` từ trước khi đổi tên).
   - App nickname: `Rumbus Android`.
   - SHA-1: bỏ trống (thêm ở bước 2 nếu muốn).
   - Bấm **Register app** → **Download google-services.json** → các bước còn
     lại của trình hướng dẫn bấm **Next** / **Continue to console** (code đã
     làm sẵn).
3. [ ] Lấy **App ID**: ⚙️ **Project settings → General → Your apps** → dòng
   `App ID`, dạng `1:123456789:android:abcdef123456`. **Ghi lại**.
4. [ ] **Crashlytics**: menu **Run → Crashlytics → Enable Crashlytics**. Màn
   hình sẽ chờ "first crash", để đó là được.
5. [ ] **Remote Config**: menu **Run → Remote Config → Create configuration**.
   Không cần thêm khoá nào: giá trị mặc định nằm sẵn trong app. Khi muốn đổi,
   thêm đúng tên khoá (kiểu Number):

   | Khoá | Mặc định |
   |---|---|
   | `win_coins` | 10 |
   | `win_ad_multiplier` | 2 |
   | `booster_price` | 100 |
   | `revive_price` | 150 |
   | `unlock_gift` | 2 |
   | `pack_boosters` | 3 |
   | `pack_coins` | 300 |
   | `interstitial_first_level` | 4 |
   | `interstitial_every_wins` | 2 |
   | `interstitial_min_seconds` | 60 |

6. [ ] **App Distribution**: menu **Release & Monitor → App Distribution →
   Get started**.
   - Tab **Testers & Groups → Add group**, tên `internal-testers` (alias tự
     sinh giống tên; **ghi lại alias**). Thêm email các tester (cả email của bạn).

---

## 2. Tạo upload key (keystore) riêng cho Bus Loop

Không dùng lại key của Akari / Tents. File `.jks` và mật khẩu **không bao giờ
commit**, cất ở chỗ an toàn (mất là không cập nhật app trên Play được nữa,
phải nhờ Google đặt lại).

- [ ] Tạo key (hỏi mật khẩu và vài thông tin, nhập tuỳ ý):

  ```bash
  keytool -genkey -v -keystore busloop-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
  ```

  Ghi lại: **mật khẩu keystore**, **alias** (`upload`), **mật khẩu key**
  (Enter để dùng chung mật khẩu keystore).
- [ ] (Tuỳ chọn) Xem SHA-1 / SHA-256 để dán vào Firebase (**Project settings
  → Your apps → Add fingerprint**):

  ```bash
  keytool -list -v -keystore busloop-upload.jks -alias upload
  ```

- [ ] Mã hoá base64 thành một dòng để đưa lên GitHub:

  macOS:

  ```bash
  base64 -i busloop-upload.jks | tr -d '\n' > busloop-upload.b64
  ```

  Linux:

  ```bash
  base64 -w0 busloop-upload.jks > busloop-upload.b64
  ```

  Windows (PowerShell):

  ```powershell
  [Convert]::ToBase64String([IO.File]::ReadAllBytes("busloop-upload.jks")) | Out-File busloop-upload.b64 -NoNewline -Encoding ascii
  ```

---

## 3. Service account cho GitHub Actions

Workflow `Distribute` dùng nó để tải APK lên App Distribution, đọc số build đã
có và tải symbols lên Crashlytics. Cần 2 quyền: **Firebase App Distribution
Admin** và **Firebase Crashlytics Admin**.

### Cách A: bằng lệnh (gcloud)

```bash
PROJECT_ID=pixel-bus-loop
```

```bash
gcloud config set project $PROJECT_ID
```

```bash
gcloud services enable firebaseappdistribution.googleapis.com firebasecrashlytics.googleapis.com
```

```bash
gcloud iam service-accounts create github-distribute --display-name="GitHub Distribute"
```

```bash
gcloud projects add-iam-policy-binding $PROJECT_ID --member="serviceAccount:github-distribute@$PROJECT_ID.iam.gserviceaccount.com" --role="roles/firebaseappdistro.admin"
```

```bash
gcloud projects add-iam-policy-binding $PROJECT_ID --member="serviceAccount:github-distribute@$PROJECT_ID.iam.gserviceaccount.com" --role="roles/firebasecrashlytics.admin"
```

```bash
gcloud iam service-accounts keys create firebase-sa.json --iam-account="github-distribute@$PROJECT_ID.iam.gserviceaccount.com"
```

### Cách B: bằng giao diện

1. [ ] Mở <https://console.cloud.google.com/iam-admin/serviceaccounts>, chọn
   đúng project `pixel-bus-loop` ở thanh trên cùng.
2. [ ] **Create service account**, tên `github-distribute` → **Create and
   continue**.
3. [ ] Thêm 2 role: `Firebase App Distribution Admin` và
   `Firebase Crashlytics Admin` → **Done**.
4. [ ] Bấm vào service account vừa tạo → tab **Keys → Add key → Create new
   key → JSON** → tải về, đổi tên thành `firebase-sa.json`.

File `firebase-sa.json` là **bí mật**: không commit, không gửi vào chat. Đưa
lên GitHub ở bước 4 xong thì xoá khỏi máy.

---

## 4. Đặt secret và biến trên GitHub

Chạy trong thư mục có các file vừa tạo. Lệnh `gh secret set` không có `--body`
sẽ hỏi giá trị (gõ không hiện ra màn hình), an toàn hơn để mật khẩu trong lịch
sử terminal.

**Secret:**

```bash
gh secret set FIREBASE_SERVICE_ACCOUNT_JSON -R vubaochau-coder/busloop < firebase-sa.json
```

```bash
gh secret set ANDROID_KEYSTORE_BASE64 -R vubaochau-coder/busloop < busloop-upload.b64
```

```bash
gh secret set ANDROID_KEYSTORE_PASSWORD -R vubaochau-coder/busloop
```

```bash
gh secret set ANDROID_KEY_ALIAS -R vubaochau-coder/busloop --body upload
```

```bash
gh secret set ANDROID_KEY_PASSWORD -R vubaochau-coder/busloop
```

**Biến** (không bí mật). Thay giá trị bằng của bạn:

```bash
gh variable set FIREBASE_PROJECT_ID -R vubaochau-coder/busloop --body pixel-bus-loop
```

```bash
gh variable set FIREBASE_TESTER_GROUPS -R vubaochau-coder/busloop --body internal-testers
```

Kiểm tra:

```bash
gh secret list -R vubaochau-coder/busloop
```

```bash
gh variable list -R vubaochau-coder/busloop
```

- [ ] Xoá file bí mật khỏi máy (giữ lại `busloop-upload.jks` ở chỗ an toàn):

  ```bash
  rm firebase-sa.json busloop-upload.b64
  ```

> **Chưa đặt `FIREBASE_APP_ID` vội.** Đặt biến này là bật workflow
> `Distribute`; làm ở bước 6, sau khi `google-services.json` đã vào `main`.

---

## 5. Đưa `google-services.json` vào repo

File này không phải bí mật (Akari / Tents cũng commit). Chọn một trong hai:

- [ ] Gửi file cho Claude để commit trong PR giai đoạn tiếp theo, **hoặc**
- [ ] Tự đặt vào `android/app/google-services.json` rồi mở PR vào `main`.

---

## 6. Bật Distribute và chạy thử

- [ ] Sau khi PR có `google-services.json` đã merge:

  ```bash
  gh variable set FIREBASE_APP_ID -R vubaochau-coder/busloop --body "1:123456789:android:abcdef123456"
  ```

- [ ] Chạy tay lần đầu:

  ```bash
  gh workflow run distribute.yml -R vubaochau-coder/busloop
  ```

  Theo dõi:

  ```bash
  gh run watch -R vubaochau-coder/busloop
  ```

- [ ] Tester nhận email mời → cài **Firebase App Tester** → tải bản thử. Từ
  đó mỗi lần merge vào `main` (CI xanh) là có bản mới.
- [ ] Mở app vài màn, rồi xem Firebase: **Analytics → DebugView / Events**
  (sự kiện `level_start`, `level_win`... có thể trễ vài giờ ở màn Events) và
  **Crashlytics** (hết chờ "first crash" sau lần mở đầu của bản release).

---

## 7. AdMob

1. [x] <https://apps.admob.com> → **Apps → Add app → Android** → "Is the app
   listed on a supported app store?" chọn **No** → tên `Rumbus`.
2. [x] Ghi **App ID** dạng `ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY`.
3. [x] **Ad units → Add ad unit**:
   - **Rewarded**, tên `revive_double` (dùng cho hồi sinh và nhân đôi xu).
   - **Interstitial**, tên `level_complete`.
   Ghi 2 ID dạng `ca-app-pub-XXXXXXXXXXXXXXXX/ZZZZZZZZZZ`.
4. [ ] **App settings → Link to Firebase** → chọn project `pixel-bus-loop`
   (doanh thu quảng cáo hiện trong Analytics).
5. [x] Gửi Claude **App ID + 2 ID đơn vị** (không bí mật) để thay ID mẫu
   trong `lib/ads/app_admob_ids.dart` và `android/app/build.gradle.kts`.
   Bắt buộc trước bản store đầu tiên. Máy thử (Poco X7 Pro) đã nằm trong
   danh sách thiết bị test nên vẫn thấy quảng cáo mẫu.

---

## 8. Google Play Console (khi tới giai đoạn 9)

1. [ ] **Create app**: tên `Rumbus: Color Bus Sort`, package `com.chauvb.rumbus`, Game, Free.
2. [ ] Tải bản AAB đầu tiên lên **Testing → Internal testing** (Play chỉ cho
   tạo sản phẩm IAP sau khi có một bản chứa quyền billing). Chọn **Google
   quản lý khoá ký app** (Play App Signing); key ở bước 2 là upload key.
3. [ ] **Monetize → Products → One-time products**, tạo 2 sản phẩm (ID phải
   đúng từng chữ):
   - `remove_ads`: Bỏ quảng cáo.
   - `booster_pack`: Gói booster (3 mỗi loại booster + 300 xu). Việc mua
     được nhiều lần do app xử lý, trên Play vẫn là sản phẩm một lần.
4. [ ] **Setup → License testing**: thêm Gmail của bạn để mua thử không mất
   tiền.
5. [ ] Service account riêng cho Play (secret `PLAY_SERVICE_ACCOUNT_JSON`,
   dùng cho `Store build`): làm khi tới giai đoạn 9, Claude sẽ ghi hướng dẫn
   riêng.

---

## Gửi lại cho Claude

- [ ] `google-services.json` (hoặc PR đã có file này)
- [ ] Project ID và App ID Firebase
- [x] AdMob: App ID + ID đơn vị `revive_double` và `level_complete`

Không gửi: `firebase-sa.json`, file `.jks`, mật khẩu keystore.
