# Flutter Local Notifications
-keep class com.dexterous.** { *; }
-keep class androidx.work.** { *; }

# Gson (используется плагином для сериализации)
-keep class com.google.gson.** { *; }
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer
-keepclassmembers,allowobfuscation class * {
  @com.google.gson.annotations.SerializedName <fields>;
}