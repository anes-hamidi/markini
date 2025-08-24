// lib/screens/admin/serviceDetailScreen.dart

import 'package:apointement/screens/admin/adminServiceCrud.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceDetailScreen extends StatelessWidget {
  final String docId;
  final Map<String, dynamic> service;

  const ServiceDetailScreen({
    super.key,
    required this.docId,
    required this.service,
  });
  Widget _buildDetailTile(String label, String value, {IconData? icon}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: Colors.deepPurple),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = service["status"] ?? "pending";
    final schedule = (service["availableSchedule"] as List?) ?? [];

    Color statusColor;
    switch (status) {
      case "available":
        statusColor = Colors.green;
        break;
      case "not available":
        statusColor = Colors.red;
        break;
      case "completed":
        statusColor = Colors.blue;
        break;
      default:
        statusColor = Colors.orange;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          service["name"] ?? "Service Details",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.deepPurple,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("services")
            .doc(docId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Service not found"));
          }

          final service = snapshot.data!.data() as Map<String, dynamic>;
          final status = service["status"] ?? "pending";
          final schedule = (service["availableSchedule"] as List?) ?? [];

          Color statusColor;
          switch (status) {
            case "available":
              statusColor = Colors.green;
              break;
            case "not available":
              statusColor = Colors.red;
              break;
            case "completed":
              statusColor = Colors.blue;
              break;
            default:
              statusColor = Colors.orange;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Service card header
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: statusColor,
                              child: const Icon(Icons.miscellaneous_services,
                                  color: Colors.white),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                service["name"] ?? "Unnamed",
                                style: GoogleFonts.poppins(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Chip(
                              label: Text(status.toUpperCase()),
                              backgroundColor: statusColor.withOpacity(0.2),
                              labelStyle: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          service["description"] ?? "No description provided.",
                          style: GoogleFonts.poppins(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Service details
                _buildDetailTile("Duration",
                    "${service["duration"]?.toString() ?? "--"} minutes",
                    icon: Icons.timer),
                _buildDetailTile("Price", "DZD ${service["price"] ?? "--"}",
                    icon: Icons.attach_money),
                _buildDetailTile(
                    "Created By", service["createdBy"] ?? "Unknown",
                    icon: Icons.person),
                _buildDetailTile(
                  "Created At",
                  (service["createdAt"] as Timestamp?)?.toDate().toString() ??
                      "--",
                  icon: Icons.calendar_today,
                ),
                const SizedBox(height: 16),

                // Schedule
                // Schedule timeline view
                if (schedule.isNotEmpty) ...[
                  Text(
                    "Work Schedule",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...schedule.map((day) {
                    final bool enabled = day["enabled"] ?? false;
                    final String dayName = day["day"] ?? "--";
                    final start = day["start"];
                    final end = day["end"];

                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: enabled
                            ? Colors.green.withOpacity(0.1)
                            : Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: enabled ? Colors.green : Colors.grey,
                          width: 1.2,
                        ),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: enabled ? Colors.green : Colors.grey,
                          child: Icon(
                            enabled ? Icons.check : Icons.close,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          dayName,
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color:
                                enabled ? Colors.green[900] : Colors.grey[600],
                          ),
                        ),
                        subtitle: enabled
                            ? Text(
                                "$start → $end",
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black87,
                                ),
                              )
                            : const Text("Not available"),
                        trailing: enabled
                            ? const Icon(Icons.schedule, color: Colors.green)
                            : const Icon(Icons.block, color: Colors.redAccent),
                      ),
                    );
                  }),
                ]
              ],
            ),
          );
        },
      ),
    );
  }
}
