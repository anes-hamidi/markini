import 'package:flutter/material.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import '../services/firebase_services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseServices _firebaseService = FirebaseServices();

  Map<String, dynamic>? _userData;
  bool _isLoading = false;
  String? _oneSignalPlayerId;
  bool _oneSignalInitialized = false;

  Map<String, dynamic>? get userData => _userData;
  bool get isLoading => _isLoading;
  String get role => _userData?['role'] ?? 'guest';
  bool get isLoggedIn => _userData != null;
  String? get oneSignalPlayerId => _oneSignalPlayerId;
  bool get oneSignalInitialized => _oneSignalInitialized;

  /// =========================
  /// AUTH FUNCTIONS
  /// =========================
  
  /// Initialize OneSignal globally
  Future<void> initializeOneSignal() async {
    if (_oneSignalInitialized) return;
    
    try {
      // Set log level for debugging
    OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
      
      // Initialize OneSignal
    OneSignal.initialize("f8f4fe8e-37bc-4532-9976-3ba726a66a73");
      
      // Request notification permission
      OneSignal.Notifications.requestPermission(true);
      
      // Set up notification handlers
      _setupNotificationHandlers();
      
      // Get the player ID
      _oneSignalPlayerId = OneSignal.User.pushSubscription.id;
      
      _oneSignalInitialized = true;
      notifyListeners();
      
      print("OneSignal initialized successfully. Player ID: $_oneSignalPlayerId");
    } catch (e) {
      print("Error initializing OneSignal: $e");
    }
  }

  /// Set up notification handlers
  void _setupNotificationHandlers() {
    // Handle notification received while app is in foreground
    OneSignal.Notifications.addForegroundWillDisplayListener((event) {
      print("Notification received in foreground: ${event.notification.title}");
      // You can customize how notifications are displayed when app is in foreground
      event.notification.display();
    });

    // Handle notification opened
    OneSignal.Notifications.addClickListener((event) {
      print("Notification clicked: ${event.notification.title}");
      _handleNotificationClick(event.notification);
    });

    // Handle permission changes
    OneSignal.Notifications.addPermissionObserver((state) {
      print("Notification permission changed: ${state.toString()}");
      notifyListeners();
    });
  }

  /// Handle notification click
  void _handleNotificationClick(OSNotification notification) {
    // Handle different types of notifications based on additional data
    final additionalData = notification.additionalData;
    if (additionalData != null) {
      final type = additionalData['type'];
      final id = additionalData['id'];
      
      switch (type) {
        case 'appointment':
          // Navigate to appointment details
          print("Navigate to appointment: $id");
          break;
        case 'service':
          // Navigate to service details
          print("Navigate to service: $id");
          break;
        case 'admin':
          // Navigate to admin panel
          print("Navigate to admin panel");
          break;
        default:
          print("Unknown notification type: $type");
      }
    }
  }

  /// Set up OneSignal for user and save player ID to Firestore
  Future<void> oneSignalSetup(String? playerId) async {
    try {
      // Use provided playerId or get current one
      final currentPlayerId =  OneSignal.User.pushSubscription.id;
      
      if (currentPlayerId == null || currentPlayerId.isEmpty) {
        print("No valid OneSignal Player ID available");
        return;
      }

      // Update local player ID
      _oneSignalPlayerId = currentPlayerId;
      
      // Save player ID to Firestore if user is logged in
      if (_userData != null && _userData!['uid'] != null && _userData!['uid']!.isNotEmpty) {
        await _firebaseService.savePlayerId(_userData!['uid']!, currentPlayerId);
        print("Player ID saved to Firestore: $currentPlayerId");
      }
      
      notifyListeners();
    } catch (e) {
      print("Error setting up OneSignal: $e");
    }
  }

  /// Send notification to specific user
  Future<void> sendNotificationToUser({
    required String userId,
    required String title,
    required String body,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      await _firebaseService.sendNotificationToUser(
        userId: userId,
        title: title,
        body: body,
        additionalData: additionalData,
      );
    } catch (e) {
      print("Error sending notification: $e");
    }
  }

  /// Send notification to all users with specific role
  Future<void> sendNotificationToRole({
    required String role,
    required String title,
    required String body,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      await _firebaseService.sendNotificationToRole(
        role: role,
        title: title,
        body: body,
        additionalData: additionalData,
      );
    } catch (e) {
      print("Error sending notification to role: $e");
    }
  }

  Future<void> login(String email, String password) async {
    _setLoading(true);
    try {
      final data = await _firebaseService.login(email, password);
      _userData = data;
      
      // Set up OneSignal for the logged-in user
      if (data != null) {
        await oneSignalSetup(data['oneSignalPlayerId']);
      }
      
      notifyListeners();
    } catch (e) {
      print("Login error: $e");
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> registerCustomer({
    required String name,
    required String phone,
    required String address,
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      final data = await _firebaseService.registerCustomer(
        name: name,
        phone: phone,
        address: address,
        email: email,
        password: password,
      );
      _userData = data;
      
      // Set up OneSignal for the newly registered user
      await oneSignalSetup(null);
      notifyListeners();
    } catch (e) {
      print("Registration error: $e");
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> registerAdmin({
    required String invitationCode,
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      final data = await _firebaseService.registerAdmin(
        invitationCode: invitationCode,
        name: name,
        phone: phone,
        email: email,
        password: password,
      );
      _userData = data;
      
      // Set up OneSignal for the newly registered admin
      await oneSignalSetup(null);
      notifyListeners();
    } catch (e) {
      print("Admin registration error: $e");
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// =========================
  /// HELPERS
  /// =========================
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Enhanced logout with OneSignal cleanup
  Future<void> logout() async {
    try {
      // Clear OneSignal player ID
      _oneSignalPlayerId = null;
    
      // Logout from Firebase
    await _firebaseService.logout();
      
      // Clear user data
    _userData = null;
      
    notifyListeners();
    } catch (e) {
      print("Logout error: $e");
      rethrow;
    }
  }

  /// Get notification settings
  bool getNotificationPermission() {
    return OneSignal.Notifications.permission == OSNotificationPermission.authorized;
  }

  /// Check if notifications are enabled
  bool get notificationsEnabled {
    return OneSignal.Notifications.permission == OSNotificationPermission.authorized;
  }

  /// Disable notifications
  Future<void> disableNotifications() async {
    try {
      await OneSignal.Notifications.clearAll();
      _oneSignalPlayerId = null;
      notifyListeners();
    } catch (e) {
      print("Error disabling notifications: $e");
    }
  }
}
