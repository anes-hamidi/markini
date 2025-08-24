import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import 'loginScreen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Customer
  final _cName = TextEditingController();
  final _cPhone = TextEditingController();
  final _cAddress = TextEditingController();
  final _cEmail = TextEditingController();
  final _cPassword = TextEditingController();

  // Admin
  final _aCode = TextEditingController();
  final _aName = TextEditingController();
  final _aPhone = TextEditingController();
  final _aEmail = TextEditingController();
  final _aPassword = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  void _showSuccess() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Registration successful! Please login.")),
    );
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  Widget _buildTextField(
      {required TextEditingController controller,
      required String label,
      IconData? icon,
      bool obscure = false}) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        prefixIcon: icon != null ? Icon(icon) : null,
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text("Register", style: GoogleFonts.poppins()),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Customer"),
            Tab(text: "Admin"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // CUSTOMER FORM
          Padding(
            padding: const EdgeInsets.all(20),
            child: ListView(
              children: [
                _buildTextField(
                    controller: _cName, label: "Name", icon: Icons.person),
                const SizedBox(height: 15),
                _buildTextField(
                    controller: _cPhone, label: "Phone", icon: Icons.phone),
                const SizedBox(height: 15),
                _buildTextField(
                    controller: _cAddress, label: "Address", icon: Icons.home),
                const SizedBox(height: 15),
                _buildTextField(
                    controller: _cEmail, label: "Email", icon: Icons.email),
                const SizedBox(height: 15),
                _buildTextField(
                    controller: _cPassword,
                    label: "Password",
                    icon: Icons.lock,
                    obscure: true),
                const SizedBox(height: 25),
                ElevatedButton(
                  onPressed: auth.isLoading
                      ? null
                      : () async {
                          try {
                            await auth.registerCustomer(
                              name: _cName.text.trim(),
                              phone: _cPhone.text.trim(),
                              address: _cAddress.text.trim(),
                              email: _cEmail.text.trim(),
                              password: _cPassword.text.trim(),
                            );
                            _showSuccess();
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(e.toString())),
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    backgroundColor: Colors.blueAccent,
                  ),
                  child: auth.isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text("Register as Customer",
                          style: GoogleFonts.poppins(fontSize: 16)),
                )
              ],
            ),
          ),

          // ADMIN FORM
          Padding(
            padding: const EdgeInsets.all(20),
            child: ListView(
              children: [
                _buildTextField(
                    controller: _aCode,
                    label: "Invitation Code",
                    icon: Icons.vpn_key),
                const SizedBox(height: 15),
                _buildTextField(
                    controller: _aName, label: "Name", icon: Icons.person),
                const SizedBox(height: 15),
                _buildTextField(
                    controller: _aPhone, label: "Phone", icon: Icons.phone),
                const SizedBox(height: 15),
                _buildTextField(
                    controller: _aEmail, label: "Email", icon: Icons.email),
                const SizedBox(height: 15),
                _buildTextField(
                    controller: _aPassword,
                    label: "Password",
                    icon: Icons.lock,
                    obscure: true),
                const SizedBox(height: 25),
                // inside ElevatedButton for Admin
                ElevatedButton(
                  onPressed: auth.isLoading
                      ? null
                      : () async {
                          try {
                            await auth.registerAdmin(
                              invitationCode: _aCode.text.trim(),
                              name: _aName.text.trim(),
                              phone: _aPhone.text.trim(),
                              email: _aEmail.text.trim(),
                              password: _aPassword.text.trim(),
                            );
                            _showSuccess();
                          } catch (e) {
                            String message = "Something went wrong.";

                            if (e.toString().contains(
                                "Invalid or expired invitation code")) {
                              message =
                                  "❌ This invitation code is invalid or expired.";
                            } else if (e
                                .toString()
                                .contains("email-already-in-use")) {
                              message = "❌ This email is already registered.";
                            } else if (e.toString().contains("weak-password")) {
                              message =
                                  "⚠️ Password should be at least 6 characters.";
                            }

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(message),
                                backgroundColor: Colors.redAccent,
                              ),
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    backgroundColor: Colors.deepPurple,
                  ),
                  child: auth.isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text("Register as Admin",
                          style: GoogleFonts.poppins(fontSize: 16)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
