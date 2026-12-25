# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep flutter_local_notifications receivers & Gson models
-keep class com.dexterous.** { *; }

# Keep Google Sign-In / Play Services / API client classes
-keep class com.google.android.gms.** { *; }
-keep class com.google.api.client.** { *; }
-dontwarn com.google.api.client.**

# Keep Biometric / AndroidX Security
-keep class androidx.biometric.** { *; }
-keep class androidx.security.** { *; }

# Keep FileProvider & OpenFilex
-keep class androidx.core.content.FileProvider { *; }
-keep class com.crazecoder.openfile.** { *; }
