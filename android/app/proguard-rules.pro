# ProGuard / R8 keep rules cho bản release (isMinifyEnabled = true).
#
# Flutter Gradle plugin đã tự thêm keep rules cơ bản cho io.flutter.**; file này
# chỉ bổ sung những gì còn thiếu. Không giữ nguyên cả thư viện (`-keep class
# x.** { *; }`): Google Mobile Ads, Play Billing, Play Core đã kèm luật riêng,
# giữ nguyên làm tỷ lệ làm rối thấp và app nặng hơn (góp ý R8 của Play Console).

# --- Flutter deferred components / Play Core (thường bị R8 cảnh báo thiếu lớp) ---
-dontwarn com.google.android.play.core.**

# --- Giữ thuộc tính cần cho reflection / generic (Parcelable, enum, @Keep đã có
# sẵn trong proguard-android-optimize.txt và luật của AndroidX) ---
-keepattributes *Annotation*, Signature, InnerClasses, EnclosingMethod

# --- Google Mobile Ads (AdMob, giai đoạn 7) ---
-dontwarn com.google.android.gms.ads.**

# --- audioplayers (ExoPlayer/Media3) ---
-dontwarn com.google.android.exoplayer2.**
-dontwarn androidx.media3.**

# --- Giữ tên exception để stack trace còn đọc được (kết hợp mapping.txt) ---
-keepattributes SourceFile,LineNumberTable
