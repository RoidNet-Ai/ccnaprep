-keep class io.flutter.** { *; }
-dontwarn io.flutter.**
-keepattributes *Annotation*, Signature, InnerClasses, EnclosingMethod
-dontwarn com.google.android.play.core.**
-keepclassmembers enum * { *; }

# WorkManager builds its database class by reflection at startup; without this the
# release build dies in InitializationProvider before any Flutter code runs.
-keep class androidx.work.impl.WorkDatabase_Impl { <init>(); }
