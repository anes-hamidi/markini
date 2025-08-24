// lib/screens/adminDashboard.dart
import 'package:apointement/screens/admin/adminServiceCrud.dart';
import 'package:apointement/screens/auth/loginScreen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart' hide AuthProvider;

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const Center(child: Text("📊 Admin Dashboard Overview")),
     AdminServicesScreen(),
     // display test notification screen
    const Center(child: Text("📊 Admin Dashboard Overview")),

  ];

  final List<String> _titles = [
    "Dashboard",
    "Services",
    "Appointments",
  ];

  void _onSelect(int index) {
    setState(() {
      _selectedIndex = index;
    });
    Navigator.pop(context); // close drawer
  }
Future<void> _confirmLogout(BuildContext context) async {
  final shouldLogout = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text("Confirm Logout"),
      content: const Text("Are you sure you want to log out?"),
      actions: [
        TextButton(
          child: const Text("Cancel"),
          onPressed: () => Navigator.pop(ctx, false),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text("Logout"),
          onPressed: () async {
            Navigator.pop(ctx); // close dialog first
            try {
              await FirebaseAuth.instance.signOut();

              // Navigate to login screen
              Navigator.pushReplacementNamed(context, "/login");

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Logged out successfully"),
                  backgroundColor: Colors.green,
                ),
              );
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Logout failed: $e"),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        backgroundColor: Colors.deepPurple,
      ),
      drawer: Drawer(
        child: Column(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.deepPurple),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  "Admin Panel",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // Drawer menu items
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text("Dashboard"),
              selected: _selectedIndex == 0,
              onTap: () => _onSelect(0),
            ),
            ListTile(
              leading: const Icon(Icons.build),
              title: const Text("Services"),
              selected: _selectedIndex == 1,
              onTap: () => _onSelect(1),
            ),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text("Appointments"),
              selected: _selectedIndex == 2,
              onTap: () => _onSelect(2),
            ),

            const Spacer(), // Push logout to bottom

            const Divider(),

            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout", style: TextStyle(color: Colors.red)),
              onTap: () => _confirmLogout(context), // ✅ Validation added
            ),
          ],
        ),
      ),
      body: _screens[_selectedIndex],
    );
  }
}
