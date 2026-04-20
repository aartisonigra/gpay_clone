import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:workmanager/workmanager.dart'; 
import 'firebase_options.dart';

// Services Imports
import 'services/notification_service.dart';

// Screens Imports
import 'screens/splash_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/bill_splitter_screen.dart';

// --- Background Task Dispatcher ---
@pragma('vm:entry-point') 
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      // Background task mate pan Firebase initialize karvu pade
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      
      await NotificationService.showRecurringNotification(
        "Monthly Recharge Reminder",
        "₹499.00 payment is due soon!",
      );
      return Future.value(true);
    } catch (e) {
      debugPrint("Workmanager Task Failed: $e");
      return Future.value(false);
    }
  });
}

void main() async {
  // 1. Ensure Flutter bindings are ready
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // 2. Initialize Firebase ONLY ONCE
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint("🔥 Firebase Initialized");

    // 3. Web mate reCAPTCHA configuration (Phone Auth fix)
    // Jo tame Web par test karo cho to aa error handle karshe
    if (FirebaseAuth.instance.currentUser == null) {
       // Optional: Set app settings for verification if needed
    }

    // 4. Notification Service
    await NotificationService.initialize();
    debugPrint("🔔 Notification Service Ready");

    // 5. Workmanager for Background Tasks
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: true, 
    );
    
  } catch (e) {
    debugPrint("❌ Initialization Error: $e");
  }

  runApp(const GPayClone());
}

class GPayClone extends StatefulWidget {
  const GPayClone({super.key});

  @override
  State<GPayClone> createState() => GPayCloneState();

  static GPayCloneState of(BuildContext context) {
    return context.findAncestorStateOfType<GPayCloneState>()!;
  }
}

class GPayCloneState extends State<GPayClone> {
  ThemeMode _themeMode = ThemeMode.dark; 

  void changeTheme(ThemeMode mode) {
    setState(() {
      _themeMode = mode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // Aarti, tamaru name title ma bau saras lage che!
      title: ' GPay Clone', 
      
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF8F9FB),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A73E8),
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
          iconTheme: IconThemeData(color: Colors.black),
        ),
      ),

      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.purpleAccent,
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          iconTheme: IconThemeData(color: Colors.white),
        ),
      ),

      themeMode: _themeMode,
      
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SplashScreen();
          }
          if (snapshot.hasData && snapshot.data != null) {
            return const HomeScreen(); 
          }
          return const LoginScreen(); 
        },
      ),

      routes: {
        '/signup': (context) => const SignupScreen(),
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
        '/split': (context) => const BillSplitterScreen(),
      },
    );
  }
}