// lib/services/invitation_service.dart
import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class InvitationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Generate a random invitation code (8 characters alphanumeric by default)
  String _generateCode({int length = 8}) {
    const chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
    final rand = Random.secure();
    return List.generate(length, (_) => chars[rand.nextInt(chars.length)]).join();
  }

  /// Moderator creates and saves a new invitation code in Firestore
  Future<String> createInvitationCode({
    required String createdBy,
    DateTime? expiryDate,
  }) async {
    final code = _generateCode();

    await _firestore.collection("invitation_codes").add({
      "code": code.toUpperCase(),
      "createdBy": createdBy,
      "createdAt": DateTime.now(),
      "used": false,
      "expiryDate": expiryDate ?? DateTime.now().add(const Duration(minutes: 15)),
    });

    return code;
  }

  /// Validate invitation code before admin registers
  Future<bool> validateInvitationCode(String code) async {
    final snapshot = await _firestore
        .collection("invitation_codes")
        .where("code", isEqualTo: code)
        .where("used", isEqualTo: false)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return false;

    final data = snapshot.docs.first.data();
    final expiry = (data["expiryDate"] as Timestamp).toDate();

    return expiry.isAfter(DateTime.now());
  }

  /// Mark invitation code as used (atomic transaction to avoid race conditions)
  Future<void> markCodeAsUsed(String code) async {
    final query = await _firestore
        .collection("invitation_codes")
        .where("code", isEqualTo: code.trim().toUpperCase())
        .limit(1)
        .get();

    if (query.docs.isNotEmpty) {
      final docRef = query.docs.first.reference;
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(docRef);
        if (!snapshot.exists) return;

        final data = snapshot.data() as Map<String, dynamic>;
        if (data["used"] == true) return; // already used

        transaction.update(docRef, {"used": true});
      });
    }
  }
}

/// Widget to display countdown until expiry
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

class _CodeExpiryCounterState extends State<CodeExpiryCounter> {
  late Timer _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _calculateRemaining();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _calculateRemaining());
  }

  void _calculateRemaining() {
    final now = DateTime.now();
    final expiry = widget.expiryDate.toDate();
    setState(() {
      _remaining = expiry.difference(now);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.used) {
      return Text("Used",
          style: TextStyle(color: Colors.red[600], fontWeight: FontWeight.w600));
    }
    if (_remaining.isNegative) {
      return Text("Expired",
          style: TextStyle(color: Colors.red[600], fontWeight: FontWeight.w600));
    }

    final hours = _remaining.inHours;
    final minutes = _remaining.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = _remaining.inSeconds.remainder(60).toString().padLeft(2, '0');

    final formatted = hours > 0 ? "$hours:$minutes:$seconds" : "$minutes:$seconds";

    return Text(
      "Expires in $formatted",
      style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.w500),
    );
  }
}
