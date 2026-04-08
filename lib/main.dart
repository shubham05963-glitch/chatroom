import 'package:chartroom/services/auth/auth_gate.dart';
import 'package:chartroom/themes/theme_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

import 'firebase_options.dart';

void main() async {
  // 1. MUST BE FIRST: Required for Firebase and OneSignal
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // 2. Initialize Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // 3. Initialize OneSignal (Do NOT await this, it runs in background)
    OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
    OneSignal.initialize("c7fdb9f9-8775-4b67-9f2f-eef18695e962");
    OneSignal.Notifications.requestPermission(true);

  } catch (e) {
    debugPrint("Initialization error: $e");
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();

    // Auth listener to link OneSignal
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user != null) {
        // Correct 5.x syntax for External ID
        OneSignal.login(user.uid);
      } else {
        OneSignal.logout();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const AuthGate(),
      theme: Provider.of<ThemeProvider>(context).themeData,
    );
  }
}