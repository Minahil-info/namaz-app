import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

// ─────────────────────────────────────────────────────────────────────────────
// IMPORTANT: Yeh file .gitignore mein add karo!
//
// Agar yeh file GitHub pe push ho gayi to API keys public ho jaati hain.
// .gitignore mein yeh line add karo:
//   lib/firebase_options.dart
//
// Dusre developers apni machine pe "flutterfire configure" run karke
// yeh file regenerate kar sakte hain — koi manually share karne ki
// zaroorat nahi.
//
// AGAR KEYS ALREADY EXPOSE HO GAYI HAIN:
//   Firebase Console → Project Settings → General →
//   Scroll to "Your apps" → aapki app → "Regenerate key"
//   Purani key immediately revoke ho jaayegi.
// ─────────────────────────────────────────────────────────────────────────────

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;

      // iOS support baad mein add kar sakte hain:
      // case TargetPlatform.iOS:
      //   return ios;

      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform: '
          '$defaultTargetPlatform',
        );
    }
  }

  // ── Web Configuration ───────────────────────────────────────────────────
  // Web pe app run karne ke liye yeh values use hoti hain.
  // index.html mein firebase scripts bhi add karne padte hain.
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyBZ9F1h6_aZBw8GFHlQdhOpv3Teupp9Etc",
    authDomain: "deen-connect-4c8c9.firebaseapp.com",
    projectId: "deen-connect-4c8c9",
    storageBucket: "deen-connect-4c8c9.firebasestorage.app",
    messagingSenderId: "1009884771642",
    appId: "1:1009884771642:web:bae0f6b0c4e0f8f06d4c03",
    measurementId: "G-2H3CR33HQ4",
  );

  // ── Android Configuration ───────────────────────────────────────────────
  //
  // ⚠️  ACTION REQUIRED: Neeche wala appId PLACEHOLDER hai.
  //     Aapki real Android appId yahan nahi hai — isliye Android pe
  //     Firebase.initializeApp() fail ho rahi hai aur splash nahi dikh rahi.
  //
  // Real appId kaise milegi — DO OPTIONS:
  //
  // OPTION 1 (Recommended — Automatic):
  //   Terminal mein run karo:
  //     flutterfire configure
  //   Yeh automatically sahi appId fetch karke yeh file update kar dega.
  //
  // OPTION 2 (Manual):
  //   1. Firebase Console → deen-connect-4c8c9 project
  //   2. Project Settings (gear icon, top-left)
  //   3. "Your apps" section → Android app select karo
  //   4. "google-services.json" download karo
  //   5. Us file mein "mobilesdk_app_id" field ki value yahan paste karo
  //   6. google-services.json ko android/app/ folder mein rakh do
  //
  // Sahi appId ka format aisa hota hai:
  //   "1:1009884771642:android:a1b2c3d4e5f6a7b8"  ← real hex characters
  //
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyBZ9F1h6_aZBw8GFHlQdhOpv3Teupp9Etc",

    // ↓↓↓ YAHAN APNI REAL appId PASTE KARO ↓↓↓
    appId: "1:1009884771642:android:REPLACE_WITH_REAL_ID",
    // ↑↑↑ ↑↑↑ ↑↑↑ ↑↑↑ ↑↑↑ ↑↑↑ ↑↑↑ ↑↑↑ ↑↑↑

    messagingSenderId: "1009884771642",
    projectId: "deen-connect-4c8c9",
    storageBucket: "deen-connect-4c8c9.firebasestorage.app",
  );
}
