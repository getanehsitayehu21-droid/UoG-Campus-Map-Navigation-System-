/**
 * Developed by DinkAdink Team in collaboration with Innovation Center
 * 
 * DinkAdink Members:
 * 1. Getaneh Sintayehu
 * 2. Getaneh Desie
 * 3. Gedu Silamlak
 * 4. Gebre Maryam Difabaw
 * 5. Habtamu Belete
 */

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'main.dart';
import 'providers/settings_provider.dart';
import 'screens/map_screen.dart';
import 'screens/admin_panel.dart';
import 'screens/chatbot_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/admin_login_screen.dart';
import 'screens/admin_welcome_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (Firebase.apps.isEmpty) {
      if (kIsWeb) {
        await Firebase.initializeApp(
          options: const FirebaseOptions(
            apiKey: "AIzaSyCg5fao7WcWLYRqSccn89pOQglAUsb6eUk",
            authDomain: "uog-map-app.firebaseapp.com",
            projectId: "uog-map-app",
            storageBucket: "uog-map-app.appspot.com",
            messagingSenderId: "910428448056",
            appId: "1:910428448056:web:757e9f8936f74e7ad4dcd",
          ),
        );
      } else {
        await Firebase.initializeApp();
      }
    }
  } catch (e) {
    debugPrint("Firebase initialization failed: $e");
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => SettingsProvider(),
      child: const AdminApp(),
    ),
  );
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    
    return MaterialApp(
      title: 'UoG Admin Console',
      debugShowCheckedModeBanner: false,
      themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF003366),
          brightness: Brightness.light,
        ),
      ),
      initialRoute: '/admin_welcome', // መነሻው አዲሱ ገፅ ነው
      routes: {
        '/': (context) => const MapScreen(),
        '/admin_welcome': (context) => const AdminWelcomeScreen(),
        '/admin_login': (context) => const AdminLoginScreen(),
        '/admin_console': (context) => const AdminPanel(),
        '/chatbot': (context) => const ChatbotScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}
