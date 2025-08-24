// lib/wrappers/auth_wrapper.dart
import 'package:apointement/screens/MODERATOR/ModeratorDashboard.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../auth/loginScreen.dart';
import '../admin/adminDashboard.dart';
import '../customer/customerHome.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    if (auth.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!auth.isLoggedIn) {
       
      return const LoginScreen();
    }

    switch (auth.role) {
      case "admin":
        return const AdminDashboard();
      case "moderator":
        return  moderatorDashboard();
      case "customer":
        return const CustomerHome();
      default:
        return const LoginScreen();
    }
  }
}
