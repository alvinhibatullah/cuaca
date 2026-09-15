# Firebase menemukan komponennya lewat refleksi (ComponentRegistrar), sehingga
# R8 menganggapnya tidak terpakai dan membuangnya. Akibatnya di build release
# Firebase.initializeApp() gagal dengan "FirebaseCrashlytics component is not
# present", lalu semua layar yang menyentuh Firebase jadi kosong.
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-keep interface com.google.firebase.** { *; }
-dontwarn com.google.firebase.**
-dontwarn com.google.android.gms.**

# Registrar Crashlytics khususnya, plus atribut yang dibutuhkan agar
# stack trace tetap terbaca.
-keep class com.google.firebase.crashlytics.** { *; }
-keepattributes *Annotation*
-keepattributes SourceFile,LineNumberTable
-keepattributes Signature

# Model yang dibaca/ditulis Firestore lewat refleksi.
-keepclassmembers class * {
  @com.google.firebase.firestore.PropertyName <methods>;
}
