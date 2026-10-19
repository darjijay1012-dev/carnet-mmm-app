# Release builds are shrunk and obfuscated by R8 (Flutter enables it by
# default and picks this file up automatically). These keep rules stop R8 from
# stripping or renaming classes that are only reached by reflection.

# ── Razorpay checkout ──
# The SDK calls back into the app through a JavaScript bridge and reflection.
# Without these rules a release APK opens the payment sheet but never delivers
# the success/failure callback (or crashes), while debug builds work fine.
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}
-keepattributes JavascriptInterface
-keepattributes *Annotation*
-dontwarn com.razorpay.**
-keep class com.razorpay.** { *; }
-optimizations !method/inlining/*
-keepclasseswithmembers class * {
    public void onPayment*(...);
}

# Google Pay / UPI intent classes the Razorpay SDK references optionally.
-dontwarn com.google.android.apps.nbu.paisa.inapp.client.api.**
-keep class com.google.android.apps.nbu.paisa.inapp.client.api.** { *; }
