import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:workmanager/workmanager.dart';

import 'core/theme/app_theme.dart';
import 'features/splash/splash_screen.dart';
import 'firebase_options.dart'; // ← flutterfire configure ke baad yeh file banti hai
import 'data/models/tasbeeh_model.dart';
import 'data/local/sqflite_helper.dart';
import 'services/sync_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// BACKGROUND TASK DISPATCHER
// @pragma zaroori hai taake release build mein tree-shaking se yeh remove na ho
// ─────────────────────────────────────────────────────────────────────────────
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        await SyncService().syncLocalDataToCloud(currentUser.uid);
      }
      return Future.value(true);
    } catch (e) {
      debugPrint('[BackgroundTask] Error: $e');
      return Future.value(false);
    }
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// MAIN — Initialization chain
//
// SPLASH SCREEN KYUN NAHI DIKH RAHI THI?
//
// Sochein aise: main() ek assembly line ki tarah hai. Har step ek station
// hai. Agar beech mein koi station fail ho jaye aur hum handle na karein,
// poori line ruk jaati hai — runApp() kabhi nahi chalta — screen black.
//
// Hum is problem ko do tarike se solve kar rahe hain:
//
//   1. TRY-CATCH har step ke liye alag alag — taake ek failure poori
//      app ko na rok de. Firebase fail ho? Log karo, aage badho.
//
//   2. runApp() ALWAYS chalega — chahe Firebase ho ya na ho.
//      Splash screen ke andar bhi Firebase check hai — woh wahan
//      handle kar legi. main() ka kaam sirf app launch karna hai.
// ─────────────────────────────────────────────────────────────────────────────
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Screen orientation aur status bar — yeh kabhi fail nahi hote
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.black,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // ── Step 1: Hive ─────────────────────────────────────────────────────────
  // Hive fail karna practically impossible hai — sirf disk full hone par
  // fail hoga. Lekin try-catch rakho professional code ki habit ke liye.
  try {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TasbeehAdapter());
    }

    // ⚠️ CRITICAL: 'settings' box — splash_screen.dart mein yahi check hota hai:
    //   Hive.openBox('settings') → get('onboarding_complete')
    // Agar 'app_preferences' ya koi aur naam likhein to splash ko flag
    // nahi milta aur onboarding infinite loop mein phans jaati hai.
    await Hive.openBox('settings');
    await Hive.openBox<Tasbeeh>('tasbeehBox');

    debugPrint('[Main] ✅ Hive ready');
  } catch (e) {
    // Hive fail ho toh bhi app chalti rahe — splash handle kar legi
    debugPrint('[Main] ❌ Hive error: $e');
  }

  // ── Step 2: Firebase ──────────────────────────────────────────────────────
  // YEH WAJAH THI SPLASH NAHI DIKH RAHI THI.
  //
  // Pehle: koi try-catch nahi tha. Firebase exception → runApp() skip.
  // Ab: exception catch hoti hai, log hoti hai, aage badhtay hain.
  //
  // Firebase fail kyun hota hai? Teen common reasons:
  //   a) firebase_options.dart exist nahi (flutterfire configure nahi kiya)
  //   b) google-services.json android/app/ mein nahi
  //   c) Emulator mein Google Play Services nahi
  //
  // Fix: terminal mein run karo:
  //   dart pub global activate flutterfire_cli
  //   flutterfire configure
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('[Main] ✅ Firebase ready');
  } catch (e) {
    // Firebase fail ho toh splash ko pata chal jaayega (currentUser = null)
    // aur LoginScreen dikhayegi — app crash nahi hogi
    debugPrint('[Main] ❌ Firebase error: $e');
    debugPrint('[Main] ⚠️  Run: flutterfire configure');
  }

  // ── Step 3: SQLite ────────────────────────────────────────────────────────
  try {
    await SqfliteService().database;
    debugPrint('[Main] ✅ SQLite ready');
  } catch (e) {
    debugPrint('[Main] ❌ SQLite error: $e');
  }

  // ── Step 4: WorkManager ───────────────────────────────────────────────────
  try {
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: false, // true sirf testing ke waqt karo
    );
    await Workmanager().registerPeriodicTask(
      'deen-connect-sync-v1',
      'syncDataTask',
      frequency: const Duration(minutes: 15),
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingWorkPolicy.keep,
    );
    debugPrint('[Main] ✅ WorkManager ready');
  } catch (e) {
    debugPrint('[Main] ❌ WorkManager error: $e');
  }

  // ── Step 5: APP LAUNCH ────────────────────────────────────────────────────
  // Yeh line AB HAMESHA CHALEGI — chahe upar koi bhi step fail ho.
  // Splash screen khud Firebase/Hive state check karti hai aur
  // accordingly navigate karti hai.
  runApp(const DeenConnectApp());
}

class DeenConnectApp extends StatelessWidget {
  const DeenConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Deen Connect',
      debugShowCheckedModeBanner: false,

      // AppTheme — Midnight Blue + Gold system consistent rahega
      // google_fonts wala brown ThemeData nahi — woh AppColors tod deta tha
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,

      home: const SplashScreen(),
    );
  }
}
