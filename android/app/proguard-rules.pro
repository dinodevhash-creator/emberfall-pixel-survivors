# Flutter Engine & Play Store R8 optimization rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# Audioplayers & SharedPreferences reflection safety
-keep class xyz.luan.audioplayers.** { *; }
-keep class androidx.datastore.** { *; }
-dontwarn androidx.datastore.**
