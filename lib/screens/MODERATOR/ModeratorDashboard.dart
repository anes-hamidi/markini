import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:apointement/services/generate_Inv_code.dart';

class moderatorDashboard extends StatefulWidget {
  const moderatorDashboard({super.key});

  @override
  State<moderatorDashboard> createState() => _ModeratorDashboardState();
}

class _ModeratorDashboardState extends State<moderatorDashboard> {
  bool _isDrawerOpen = false;
  int _selectedIndex = 0;

  final List<String> _menuItems = [
    "Dashboard",
    "Services",
    "Appointments",
    "Invitation Codes"
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Drawer
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: _isDrawerOpen ? 220 : 70, // 👈 Collapsible width
            decoration: BoxDecoration(
              color: Colors.deepPurple.shade700,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 5,
                  offset: const Offset(2, 0),
                ),
              ],
            ),
            child: Column(
              children: [
                DrawerHeader(
                  child: _isDrawerOpen
                      ? Text("Moderator",
                          style: GoogleFonts.poppins(
                              fontSize: 20, color: Colors.white))
                      : const Icon(Icons.person, color: Colors.white, size: 30),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: _menuItems.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        leading: Icon(
                          _getIcon(index),
                          color: Colors.white,
                        ),
                        title: _isDrawerOpen
                            ? Text(
                                _menuItems[index],
                                style: const TextStyle(color: Colors.white),
                              )
                            : null,
                        onTap: () {
                          setState(() => _selectedIndex = index);
                        },
                      );
                    },
                  ),
                ),
                const Divider(color: Colors.white54),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.white),
                  title: _isDrawerOpen
                      ? const Text("Logout",
                          style: TextStyle(color: Colors.white))
                      : null,
                  onTap: () {
                    _showLogoutDialog(context);
                  },
                ),
                IconButton(
                  icon: Icon(
                    _isDrawerOpen
                        ? Icons.arrow_back_ios
                        : Icons.arrow_forward_ios,
                    color: Colors.white,
                  ),
                  onPressed: () {
                    setState(() => _isDrawerOpen = !_isDrawerOpen);
                  },
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),

          // Content area
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: [
                _buildPlaceholder("Dashboard"),
                ModeratorServicesScreen(),

                _buildPlaceholder("Appointments"),
                const InvitationCodeScreen(), // 👈 Your responsive screen
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder(String title) {
    return Center(
      child: Text(title,
          style: GoogleFonts.poppins(
              fontSize: 24, fontWeight: FontWeight.bold, color: Colors.grey)),
    );
  }

  IconData _getIcon(int index) {
    switch (index) {
      case 0:
        return Icons.dashboard;
      case 1:
        return Icons.design_services;
      case 2:
        return Icons.calendar_today;
      case 3:
        return Icons.vpn_key;
      default:
        return Icons.help;
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirm Logout"),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(ctx),
          ),
          TextButton(
            child: const Text("Logout"),
            onPressed: () async {
              Navigator.pop(ctx); // close dialog first
              try {
                await FirebaseAuth.instance.signOut();

                // Navigate to login screen (replace with your route)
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
}

class ModeratorServicesScreen extends StatelessWidget {
  const ModeratorServicesScreen({super.key});
Future<void> _updateStatus(
    BuildContext context, String serviceId, String status) async {
  try {
    final serviceDoc = FirebaseFirestore.instance.collection("services").doc(serviceId);

    // ✅ Fetch service details (to get owner)
    final serviceSnapshot = await serviceDoc.get();
    if (!serviceSnapshot.exists) {
      throw Exception("Service not found");
    }
    final serviceData = serviceSnapshot.data()!;
    final String createdBy = serviceData["createdBy"] ?? "";

    // ✅ Update Firestore
    await serviceDoc.update({
      "status": status,
      "updatedAt": FieldValue.serverTimestamp(),
    });

    // ✅ Notify the service owner (admin who submitted it)
    if (createdBy.isNotEmpty) {
      final ownerDoc = await FirebaseFirestore.instance
          .collection("users")
          .doc(createdBy)
          .get();

     
    }

    // ✅ If validated, notify all clients
    if (status == "validated") {
      final clientsSnapshot = await FirebaseFirestore.instance
          .collection("users")
          .where("role", isEqualTo: "client")
          .where("oneSignalPlayerId", isGreaterThan: "") // ensures not null/empty
          .get();

      final playerIds = clientsSnapshot.docs
          .map((d) => d.data()["oneSignalPlayerId"] as String?)
          .whereType<String>()
          .toList();

      
    }

    // ✅ Feedback to moderator
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Service $status successfully.")),
      );
    }
  } catch (e, st) {
    print("❌ Error updating service status: $e");
    print(st);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error updating service status.")),
      );
    }
  }
}

  Future<void> _editSchedule(
      BuildContext context, String id, String currentSchedule) async {
    final controller = TextEditingController(text: currentSchedule);

    final newSchedule = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Edit Schedule"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: "Schedule"),
        ),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(ctx),
          ),
          ElevatedButton(
            child: const Text("Save"),
            onPressed: () => Navigator.pop(ctx, controller.text),
          ),
        ],
      ),
    );

    if (newSchedule != null && newSchedule.isNotEmpty) {
      await FirebaseFirestore.instance.collection("services").doc(id).update({
        "schedule": newSchedule,
      });
    }
  }

  Future<String> _getUserName(String userId) async {
    final snap =
        await FirebaseFirestore.instance.collection("users").doc(userId).get();
    if (snap.exists) {
      return snap["name"] ?? "Unknown";
    }
    return "Unknown";
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection("services").snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("No services found"));
        }

        final services = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: services.length,
          itemBuilder: (context, i) {
            final data = services[i].data() as Map<String, dynamic>;
            final id = services[i].id;

            return FutureBuilder<String>(
              future: _getUserName(data["createdBy"] ?? ""),
              builder: (context, userSnap) {
                final createdBy = userSnap.data ?? "Loading...";

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header: Service Name + Status
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              data["name"] ?? "No Title",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: (data["status"] == "validated")
                                    ? Colors.green.withOpacity(0.1)
                                    : (data["status"] == "rejected")
                                        ? Colors.red.withOpacity(0.1)
                                        : Colors.orange.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                data["status"]?.toUpperCase() ?? "PENDING",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: (data["status"] == "validated")
                                      ? Colors.green
                                      : (data["status"] == "rejected")
                                          ? Colors.red
                                          : Colors.orange,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Description
                        Text(
                          data["description"] ?? "",
                          style: const TextStyle(color: Colors.black87),
                        ),
                        const SizedBox(height: 8),

                        // Created By
                        Row(
                          children: [
                            const Icon(Icons.person,
                                size: 16, color: Colors.grey),
                            const SizedBox(width: 6),
                            Text(
                              "Created By: $createdBy",
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Schedule
                        if (data["availableSchedule"] != null &&
                            data["availableSchedule"].isNotEmpty)
                          ExpansionTile(
                            tilePadding: EdgeInsets.zero,
                            title: const Text(
                              "Available Schedule",
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            children:
                                (data["availableSchedule"] as List<dynamic>)
                                    .map((schedule) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 4, horizontal: 8),
                                child: Row(
                                  children: [
                                    Icon(Icons.calendar_today,
                                        size: 16, color: Colors.deepPurple),
                                    const SizedBox(width: 6),
                                    Text(
                                      "${schedule["day"]}: ${schedule["start"]} - ${schedule["end"]}",
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          )
                        else
                          const Text(
                            "No schedule available",
                            style: TextStyle(color: Colors.grey),
                          ),

                        const SizedBox(height: 12),

                        // Actions
                        Align(
                            alignment: Alignment.centerRight,
                            child: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == "validate") {
                                  _updateStatus(context, id, "validated");
                                } else if (value == "reject") {
                                  _updateStatus(context, id, "rejected");
                                } else if (value == "edit") {
                                  _editSchedule(context, id,
                                      data["availableSchedule"] ?? []);
                                }
                              },
                              itemBuilder: (ctx) => [
                                const PopupMenuItem(
                                    value: "validate",
                                    child: Text("✅ Validate")),
                                const PopupMenuItem(
                                    value: "reject", child: Text("❌ Reject")),
                                const PopupMenuItem(
                                    value: "edit",
                                    child: Text("✏️ Edit Schedule")),
                              ],
                              icon: const Icon(Icons.more_vert,
                                  color: Colors.grey),
                            )),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _MenuItem {
  final String title;
  final IconData icon;
  final IconData selectedIcon;

  _MenuItem(this.title, this.icon, this.selectedIcon);
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: 180,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 16),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Enhanced Invitation Code Screen
class InvitationCodeScreen extends StatefulWidget {
  const InvitationCodeScreen({super.key});

  @override
  State<InvitationCodeScreen> createState() => _InvitationCodeScreenState();
}

class _InvitationCodeScreenState extends State<InvitationCodeScreen> {
  final InvitationService _invitationService = InvitationService();
  bool _isGenerating = false;
  String? _lastCode;
  Timestamp? _lastExpiry;

  void _generateCode() async {
    setState(() => _isGenerating = true);
    try {
      final code = await _invitationService.createInvitationCode(
        createdBy: "moderator-id",
      );
      setState(() {
        _lastCode = code;
        _lastExpiry =
            Timestamp.fromDate(DateTime.now().add(const Duration(minutes: 15)));
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error generating code: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
    setState(() => _isGenerating = false);
  }

  void _copyCode() {
    if (_lastCode != null) {
      Clipboard.setData(ClipboardData(text: _lastCode!));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Code copied to clipboard!"),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 20,
          ),
          Text(
            "Invitation Management",
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
          ),

          const SizedBox(height: 24),

          // Generate New Code Card
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 80,
                    child: ElevatedButton(
                      onPressed: _isGenerating ? null : _generateCode,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isGenerating
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.vpn_key_rounded, size: 20),
                    ),
                  ),
                  if (_lastCode != null) ...[
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _lastCode!,
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[800],
                                      ),
                                    ),
                                    if (_lastExpiry != null)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 8),
                                        child: CodeExpiryCounter(
                                          expiryDate: _lastExpiry!,
                                          used: false,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.copy_rounded,
                                    color: Colors.deepPurple),
                                onPressed: _copyCode,
                                tooltip: "Copy to clipboard",
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Active Codes Section

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("invitation_codes")
                  .where("used", isEqualTo: false)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No active codes"));
                }

                final now = Timestamp.fromDate(DateTime.now());

                // ✅ Filter out expired docs inside Dart
                final docs = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final expiry = data["expiryDate"] as Timestamp?;
                  return expiry != null &&
                      expiry.compareTo(now) > 0; // still valid
                }).toList();

                if (docs.isEmpty) {
                  return const Center(child: Text("No active codes"));
                }

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final data = docs[i].data() as Map<String, dynamic>;
                    return ListTile(
                      leading:
                          const Icon(Icons.vpn_key, color: Colors.deepPurple),
                      title: Text(data["code"]),
                      subtitle: CodeExpiryCounter(
                        expiryDate: data["expiryDate"] as Timestamp,
                        used: data["used"] ?? false,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Updated CodeExpiryCounter to match new design

class CodeExpiryCounter extends StatefulWidget {
  final Timestamp expiryDate;
  final bool used;

  const CodeExpiryCounter({
    super.key,
    required this.expiryDate,
    required this.used,
  });

  @override
  State<CodeExpiryCounter> createState() => _CodeExpiryCounterState();
}

class _CodeExpiryCounterState extends State<CodeExpiryCounter>
    with SingleTickerProviderStateMixin {
  late Timer _timer;
  late Duration _remaining;

  @override
  void initState() {
    super.initState();
    _updateRemaining();

    // Update every second
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _updateRemaining());
      }
    });
  }

  void _updateRemaining() {
    final expiry = widget.expiryDate.toDate();
    _remaining = expiry.difference(DateTime.now());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String statusText;
    Color statusColor;

    if (widget.used) {
      statusText = "Used";
      statusColor = Colors.grey;
    } else if (_remaining.inSeconds <= 0) {
      statusText = "Expired";
      statusColor = Colors.red;
    } else {
      final int minutesm = _remaining.inMinutes.remainder(60);
      final int seconds = _remaining.inSeconds.remainder(60);

      statusText = "$minutesm:$seconds";
      statusColor = _remaining.inSeconds < 10 ? Colors.orange : Colors.green;
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (child, animation) =>
          FadeTransition(opacity: animation, child: child),
      child: Row(
        key: ValueKey(statusText), // 🔑 animate on text change
        children: [
          Icon(
            Icons.access_time_rounded,
            size: 14,
            color: statusColor,
          ),
          const SizedBox(width: 4),
          Text(
            statusText,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: statusColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
