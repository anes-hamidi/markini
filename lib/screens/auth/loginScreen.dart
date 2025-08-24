import 'package:apointement/screens/MODERATOR/ModeratorDashboard.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../admin/adminDashboard.dart';
import '../customer/customerHome.dart';
import 'registreScreen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  void _login(AuthProvider auth) async {
    try {
       if (!mounted) return;
      await auth.login(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );

      // Navigate based on role
      if (auth.role == "admin") {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) =>  AdminDashboard()));
      } else if (auth.role == "moderator") {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) =>  moderatorDashboard()));
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) =>  CustomerHome()));
      }
    } catch (e) {
               if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SingleChildScrollView (
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
              Text("Welcome Back 👋",
                  style: GoogleFonts.poppins(
                      fontSize: 28, fontWeight: FontWeight.bold)),

              const SizedBox(height: 10),
              Text("Login to continue",
                  style: GoogleFonts.poppins(
                      fontSize: 16, color: Colors.grey[600])),

              const SizedBox(height: 40),

              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.email_outlined),
                  labelText: "Email",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock_outline),
                  labelText: "Password",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: auth.isLoading ? null : () => _login(auth),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    backgroundColor: Colors.blueAccent,
                  ),
                  child: auth.isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text("Login",
                          style: GoogleFonts.poppins(
                              fontSize: 18, color: Colors.white)),
                ),
              ),

              const SizedBox(height: 20),

              TextButton(
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const RegisterScreen()));
                },
                child: Text("Don’t have an account? Register",
                    style: GoogleFonts.poppins(color: Colors.blueAccent)),
              ),
            ],
            ),
          ),
        ),
      ),
    );
  }
}
