# Keep Flutter wrapper classes
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep AndroidX FragmentActivity / Biometric prompt callbacks (local_auth)
-keep class androidx.biometric.** { *; }
-keep class ph.saripos.app.MainActivity { *; }

# Keep ML Kit / CameraX classes used by mobile_scanner
-keep class com.google.mlkit.** { *; }
-keep class androidx.camera.** { *; }

# Flutter optionally references Play Core deferred components (unused here)
-dontwarn com.google.android.play.core.**
