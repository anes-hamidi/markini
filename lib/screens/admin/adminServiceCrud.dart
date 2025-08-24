import 'package:apointement/providers/service_provider.dart';
import 'package:apointement/screens/admin/adminServiceDetaileScreen.dart';
// import 'package:apointement/services/notificationService.dart'; // No longer needed here
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart'; // Import Provider

class AdminServicesScreen extends StatelessWidget {
  AdminServicesScreen({super.key});
  final currentAdminId = FirebaseAuth.instance.currentUser!.uid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Services"),
        backgroundColor: Colors.deepPurple,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ServiceFormScreen()),
          );
        },
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("services")
            .where("createdBy", isEqualTo: currentAdminId) // ✅ filter by admin

            .orderBy("createdAt", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text("No services created yet."),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(7),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final service = docs[i].data() as Map<String, dynamic>;

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ServiceDetailScreen(
                        docId: docs[i].id,
                        service: service,
                      ),
                    ),
                  );
                },
                child: buildServiceCard(
                  context,
                  service,
                  docs[i].id,
                  service["adminName"] ?? "Unknown", // ✅ createdBy
                  (service["appointmentsCount"]
                      as Map<String, dynamic>?), // ✅ appointmentsCount
                  service["createdBy"], // Pass creatorId
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// Service Card Builder

Future<void> _updateStatus(BuildContext context, String docId, String newStatus,
    String creatorId) async {
  try {
    // Use ServiceProvider to handle validation and notification
    final serviceProvider =
        Provider.of<ServiceProvider>(context, listen: false);
    await serviceProvider.validateService(
      serviceId: docId,
      creatorId: creatorId,
      isApproved: newStatus == "validated",
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text("Service status updated to $newStatus"),
          backgroundColor: Colors.green),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text("Failed to update status: $e"),
          backgroundColor: Colors.red),
    );
  }
}

Future<void> _editSchedule(
    BuildContext context, String docId, List<dynamic> currentSchedule) async {
  final schedule = List<Map<String, dynamic>>.from(currentSchedule);

  await showDialog(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setState) {
          return AlertDialog(
            title: const Text("Edit Schedule"),
            content: SingleChildScrollView(
              child: Column(
                children: List.generate(schedule.length, (index) {
                  final day = schedule[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  day["day"] ?? "Unknown",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              Switch(
                                value: day["enabled"] ?? false,
                                onChanged: (val) {
                                  setState(() {
                                    schedule[index]["enabled"] = val;
                                  });
                                },
                              ),
                            ],
                          ),
                          if (day["enabled"] == true)
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    initialValue:
                                        day["start"]?.toString() ?? "",
                                    decoration: const InputDecoration(
                                        labelText: "Start Hour"),
                                    keyboardType: TextInputType.number,
                                    onChanged: (val) {
                                      setState(() {
                                        schedule[index]["start"] =
                                            int.tryParse(val);
                                      });
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextFormField(
                                    initialValue: day["end"]?.toString() ?? "",
                                    decoration: const InputDecoration(
                                        labelText: "End Hour"),
                                    keyboardType: TextInputType.number,
                                    onChanged: (val) {
                                      setState(() {
                                        schedule[index]["end"] =
                                            int.tryParse(val);
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () async {
                  try {
                    await FirebaseFirestore.instance
                        .collection("services")
                        .doc(docId)
                        .update({
                      "availableSchedule": schedule,
                      "updatedAt": FieldValue.serverTimestamp(),
                    });
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text("Schedule updated successfully"),
                          backgroundColor: Colors.green),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text("Failed to update schedule: $e"),
                          backgroundColor: Colors.red),
                    );
                  }
                },
                child: const Text("Save"),
              ),
            ],
          );
        },
      );
    },
  );
}

Widget buildServiceCard(
  BuildContext context,
  Map<String, dynamic> data,
  String id,
  String createdBy,
  Map<String, dynamic>? appointmentsCount,
  String creatorId, // Receive creatorId
) {
  final status = data["status"] ?? "pending";
  final int dailyMax = data["dailyMaxAppointments"] ?? 0;

  // Today’s date string (yyyy-MM-dd)
  final today = DateTime.now();
  final todayKey =
      "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";

  // Remaining slots
  final int bookedToday = appointmentsCount?[todayKey] ?? 0;
  final int remainingSlots = dailyMax > 0 ? (dailyMax - bookedToday) : 0;

  Color statusColor;
  switch (status) {
    case "validated":
      statusColor = Colors.green;
      break;
    case "rejected":
      statusColor = Colors.red;
      break;
    case "pending":
      statusColor = Colors.orange;
      break;
    default:
      statusColor = Colors.blueGrey;
  }

  final List<dynamic> schedule = data["availableSchedule"] ?? [];

  return Card(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    elevation: 4,
    margin: const EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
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
                  data["name"] ?? "No Title",
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              Chip(
                label: Text(status.toUpperCase()),
                backgroundColor: statusColor.withOpacity(0.2),
                labelStyle:
                    TextStyle(color: statusColor, fontWeight: FontWeight.bold),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Description
          Text(
            data["description"] ?? "No description",
            style: const TextStyle(fontSize: 14, color: Colors.black87),
          ),

          const SizedBox(height: 8),

          // Details row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Price: DZD ${data["price"] ?? "--"}",
                  style: const TextStyle(fontWeight: FontWeight.w500)),
              Text("Duration: ${data["duration"]} min",
                  style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),

          const SizedBox(height: 6),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Max per day: $dailyMax",
                  style: const TextStyle(fontWeight: FontWeight.w500)),
              Text("Remaining today: $remainingSlots",
                  style: const TextStyle(
                      color: Colors.deepPurple, fontWeight: FontWeight.bold)),
            ],
          ),

          const Divider(height: 20),

          // Schedule preview grid
          if (schedule.isNotEmpty) ...[
            const Text("Weekly Schedule:",
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: schedule.map((day) {
                final bool enabled = day["enabled"] ?? false;
                final String dayName = day["day"] ?? "";
                final String timeRange = enabled
                    ? "${day["start"] ?? "--"}h - ${day["end"] ?? "--"}h"
                    : "Closed";

                return Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                  decoration: BoxDecoration(
                    color: enabled
                        ? Colors.green.withOpacity(0.1)
                        : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: enabled ? Colors.green : Colors.red,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        dayName,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: enabled ? Colors.green : Colors.red,
                        ),
                      ),
                      Text(
                        timeRange,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
            const Divider(height: 20),
          ],

          // Footer (created by + popup menu)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Created by: $createdBy",
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == "validate") {
                    _updateStatus(context, id, "validated", creatorId);
                  } else if (value == "reject") {
                    _updateStatus(context, id, "rejected", creatorId);
                  } else if (value == "edit") {
                    _editSchedule(context, id, data["availableSchedule"] ?? []);
                  }
                },
                itemBuilder: (ctx) => const [
                  PopupMenuItem(value: "validate", child: Text("✅ Validate")),
                  PopupMenuItem(value: "reject", child: Text("❌ Reject")),
                  PopupMenuItem(value: "edit", child: Text("✏️ Edit Schedule")),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class WorkDay {
  String day;
  TimeOfDay? start;
  TimeOfDay? end;
  bool enabled;

  WorkDay({
    required this.day,
    this.start,
    this.end,
    this.enabled = false,
  });

  Map<String, dynamic> toMap() {
    return {
      "day": day,
      "enabled": enabled,
      "start": start != null ? "${start!.hour}:${start!.minute}" : null,
      "end": end != null ? "${end!.hour}:${end!.minute}" : null,
    };
  }
}

class ServiceFormScreen extends StatefulWidget {
  final String? docId; // null => new, not null => edit
  final Map<String, dynamic>? existingData;

  const ServiceFormScreen({super.key, this.docId, this.existingData});

  @override
  State<ServiceFormScreen> createState() => _ServiceFormScreenState();
}

class _ServiceFormScreenState extends State<ServiceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();
  final TextEditingController _durationCtrl = TextEditingController();
  final TextEditingController _priceCtrl = TextEditingController();
  final _dailyMaxCtrl = TextEditingController();

  bool _isSaving = false; // To prevent multiple submissions

  List<WorkDay> _weekSchedule = [
    WorkDay(day: "Monday"),
    WorkDay(day: "Tuesday"),
    WorkDay(day: "Wednesday"),
    WorkDay(day: "Thursday"),
    WorkDay(day: "Friday"),
    WorkDay(day: "Saturday"),
    WorkDay(day: "Sunday"),
  ];

  @override
  void initState() {
    super.initState();

    if (widget.existingData != null) {
      final data = widget.existingData!;
      _nameCtrl.text = data["name"] ?? "";
      _descCtrl.text = data["description"] ?? "";
      _durationCtrl.text = (data["duration"] ?? "").toString();
      _priceCtrl.text = (data["price"] ?? "").toString();

      // Prefill schedule
      if (data["availableSchedule"] != null) {
        final List<dynamic> schedule = data["availableSchedule"];
        for (var d in schedule) {
          final match = _weekSchedule.firstWhere((w) => w.day == d["day"],
              orElse: () => WorkDay(day: d["day"]));
          match.enabled = d["enabled"] ?? false;
          if (d["start"] != null) {
            final parts = (d["start"] as String).split(":");
            match.start = TimeOfDay(
                hour: int.parse(parts[0]), minute: int.parse(parts[1]));
          }
          if (d["end"] != null) {
            final parts = (d["end"] as String).split(":");
            match.end = TimeOfDay(
                hour: int.parse(parts[0]), minute: int.parse(parts[1]));
          }
        }
      }
    }
  }

  Future<void> _saveService() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() {
      _isSaving = true;
    });

    // Use the ServiceProvider to handle logic
    final serviceProvider =
        Provider.of<ServiceProvider>(context, listen: false);

    if (widget.docId == null) {
      // ✅ Create new service using the provider
      try {
        await serviceProvider.createService(
          name: _nameCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          price: double.parse(_priceCtrl.text),
          duration: int.parse(_durationCtrl.text),
          dailyMaxAppointments: int.tryParse(_dailyMaxCtrl.text) ?? 0,
          availableSchedule: _weekSchedule.map((d) => d.toMap()).toList(),
          
          // Note: You can extend the provider method to accept all these fields
        );
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Service created and sent for moderation."),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Failed to create service: $e"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } else {
      // ✅ Update existing service (using direct Firestore call as before)
      final data = {
        "name": _nameCtrl.text.trim(),
        "description": _descCtrl.text.trim(),
        "duration": int.parse(_durationCtrl.text),
        "price": double.parse(_priceCtrl.text),
        "availableSchedule": _weekSchedule.map((d) => d.toMap()).toList(),
        "dailyMaxAppointments": int.tryParse(_dailyMaxCtrl.text) ?? 0,
        "updatedAt": FieldValue.serverTimestamp(),
      };
      await FirebaseFirestore.instance
          .collection("services")
          .doc(widget.docId)
          .update(data);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Service updated successfully."),
          ),
        );
      }
    }

    if (mounted) {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.docId == null ? "Create Service" : "Edit Service"),
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(8),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: "Service Name"),
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(labelText: "Description"),
                maxLines: 2,
              ),
              TextFormField(
                controller: _durationCtrl,
                decoration:
                    const InputDecoration(labelText: "Duration (minutes)"),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: _priceCtrl,
                decoration: const InputDecoration(labelText: "Price (\$)"),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),

              const SizedBox(height: 20),

              // Schedule picker
              const Text("Weekly Schedule",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Column(
                  children: _weekSchedule.map((day) {
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        Checkbox(
                          value: day.enabled,
                          onChanged: (val) {
                            setState(() => day.enabled = val ?? false);
                          },
                        ),
                        Text(day.day,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        const Spacer(),
                        if (day.enabled)
                          TextButton(
                            onPressed: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: day.start ??
                                    const TimeOfDay(hour: 9, minute: 0),
                              );
                              if (picked != null) {
                                setState(() => day.start = picked);
                              }
                            },
                            child: Text(day.start == null
                                ? "Start"
                                : day.start!.format(context)),
                          ),
                        if (day.enabled)
                          TextButton(
                            onPressed: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: day.end ??
                                    const TimeOfDay(hour: 17, minute: 0),
                              );
                              if (picked != null) {
                                setState(() => day.end = picked);
                              }
                            },
                            child: Text(day.end == null
                                ? "End"
                                : day.end!.format(context)),
                          ),
                      ],
                    ),
                  ),
                );
              }).toList()),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: _isSaving ? null : _saveService, // Disable button when saving
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                ),
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(widget.docId == null ? "Create" : "Update"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
