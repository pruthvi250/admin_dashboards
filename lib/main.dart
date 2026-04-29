import 'package:e_commers_admin/authentication_pages.dart/admin_splash_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  if (!kIsWeb) {
    try {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    } catch (e) {
      print('SQLite init error: $e');
    }
  }
  
  runApp(const MainApp());
}

Future<void> _initializeFirebase() async {
  if (kIsWeb) {
    try {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: "AIzaSyB9AXK5Fp08TpEgfhr0LRTR6uPOTjcjUJo", 
          appId: "1:399060714751:web:860be97ae1131e9955f8ca", 
          messagingSenderId: "399060714751", 
          projectId: "baymax-63cc4",
          storageBucket: "baymax-63cc4.firebasestorage.app"
        )
      );
    } catch (e) {
      print('Firebase init: $e');
    }
  }
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F1230),
        primaryColor: const Color(0xFF0F1230),
        canvasColor: const Color(0xFF17193D),
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme)
            .apply(bodyColor: const Color.fromARGB(255, 65, 72, 217), displayColor: Colors.white),
      ),
      home: FutureBuilder(
        future: _initializeFirebase(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              backgroundColor: Colors.white,
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return const AdminSplashScreen();
        },
      ),
    );
  }
}
