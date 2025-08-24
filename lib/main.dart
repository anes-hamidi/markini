import 'package:apointement/providers/service_provider.dart';
import 'package:apointement/screens/MODERATOR/ModeratorDashboard.dart';
import 'package:apointement/screens/auth/auth_wraper.dart';
import 'package:apointement/screens/auth/loginScreen.dart';
import 'package:apointement/services/notification_service.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:provider/provider.dart';
import 'package:apointement/providers/auth_provider.dart' as MyAuth;

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  // Initialize Notification Service
  try {
    await NotificationService().initialize();
    print("Notification service initialized successfully");
  } catch (e) {
    print("Failed to initialize notification service: $e");
  }
  
  runApp(const MyApp());
 
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MyAuth.AuthProvider()),
        ChangeNotifierProvider(create: (_) => ServiceProvider()),
      ],
      child: MaterialApp(
        title: 'Appointment Booking',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.blue,
        ),
        home: const AuthWrapper(),
        routes: {
          "/login": (context) => const LoginScreen(),
          "/dashboard": (context) => moderatorDashboard(),
        },
      ),
    );
  }
}
