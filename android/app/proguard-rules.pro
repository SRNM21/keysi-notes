-keep class com.greg.keysi_notes.MainActivity { *; }
-keep class com.greg.keysi_notes.AppUpdateHandler { *; }
-keep class com.greg.keysi_notes.AppUpdateReplacedReceiver { *; }

-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.plugins.** { *; }

-keep class com.dexterous.** { *; }
-keep class com.it_nomads.fluttersecurestorage.** { *; }
-keep class com.github.dart_lang.jni.** { *; }
-keep class com.mr.flutter.plugin.filepicker.** { *; }

-keepattributes Signature
-keepattributes *Annotation*

-dontwarn com.google.errorprone.annotations.**
-dontwarn com.google.android.play.core.**
