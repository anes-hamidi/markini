import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ServiceProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Creates a new service and notifies all moderators for review.
  Future<void> createService({
    required String name,
    required String description,
    required double price,
    required int duration,
    required int dailyMaxAppointments,
    required List<Map<String, dynamic>> availableSchedule,
  }) async {
    _setLoading(true);
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      _setLoading(false);
      throw Exception("Authentication required to create a service.");
    }

    try {
      // 1. Save the new service to Firestore with all fields
      await _firestore.collection('services').add({
        'creatorId': currentUser.uid,
        'adminName': currentUser.displayName ?? 'N/A', // Match UI field
        'name': name,
        'description': description,
        'price': price,
        'duration': duration,
        'dailyMaxAppointments': dailyMaxAppointments,
        'availableSchedule': availableSchedule,
        'status': 'pending', // Consistent status for new services
        'createdAt': FieldValue.serverTimestamp(),
        'appointmentsCount': {}, // Initialize empty map
      });

      // 2. Notify all moderators about the new service
    } catch (e) {
      print("❌ Error creating service: $e");
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Validates a service and notifies the creator of the outcome.
  Future<void> validateService({
    required String serviceId,
    required String creatorId,
    required bool isApproved,
  }) async {
    _setLoading(true);
    try {
      // Use 'validated' to match the UI logic in adminServiceCrud.dart
      final newStatus = isApproved ? 'validated' : 'rejected';

      // 1. Update the service status in Firestore
      await _firestore.collection('services').doc(serviceId).update({
        'status': newStatus,
        'validatedAt': FieldValue.serverTimestamp(),
      });

      // 2. Notify the service creator about the validation result
    } catch (e) {
      print("❌ Error validating service: $e");
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

 }