# Google ML Kit Text Recognition
-keep class com.google.mlkit.vision.text.** { *; }
-keep class com.google.mlkit.vision.text.chinese.** { *; }
-keep class com.google.mlkit.vision.text.devanagari.** { *; }
-keep class com.google.mlkit.vision.text.japanese.** { *; }
-keep class com.google.mlkit.vision.text.korean.** { *; }

# Razorpay ProGuard annotations
-keep class proguard.annotation.** { *; }
-keep class com.razorpay.** { *; }
-keep class com.razorpay.AnalyticsEvent { *; }

# Google ML Kit common
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.** { *; }

# Flutter Google ML Kit plugin
-keep class com.google_mlkit_text_recognition.** { *; }
-keep class io.flutter.plugins.** { *; }

# General Flutter keeps
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }
