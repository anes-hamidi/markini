import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseServices {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// ================
  /// LOGIN
  /// ================
  Future<Map<String, dynamic>?> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final doc =
        await _firestore.collection("users").doc(cred.user!.uid).get();
    return doc.data() as Map<String, dynamic>?;
  }

  /// ================
  /// LOGOUT
  /// ================
  Future<void> logout() async {
    await _auth.signOut();
  }

  /// ================
  /// CUSTOMER REGISTRATION
  /// ================
  Future<Map<String, dynamic>> registerCustomer({
    required String name,
    required String phone,
    required String address,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final userDoc = {
      "uid": cred.user!.uid,
      "name": name,
      "phone": phone,
      "address": address,
      "email": email,
      "role": "customer",
      "createdAt": DateTime.now(),
      "updatedAt": DateTime.now(),
    };

    await _firestore.collection("users").doc(cred.user!.uid).set(userDoc);

    return userDoc;
  }

  /// ================
  /// ADMIN REGISTRATION (with invitation code)
  /// ================
  Future<Map<String, dynamic>> registerAdmin({
    required String invitationCode,
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    late String uid;

    await _firestore.runTransaction((transaction) async {
      // Step 1: validate invitation code
      final query = await _firestore
          .collection("invitation_codes")
          .where("code", isEqualTo: invitationCode)
          .where("used", isEqualTo: false)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        throw Exception("Invalid or expired invitation code.");
      }

      final doc = query.docs.first;
      final data = doc.data();
      final expiry = (data["expiryDate"] as Timestamp).toDate();

      if (expiry.isBefore(DateTime.now())) {
        throw Exception("Invitation code expired.");
      }

      // Step 2: create Firebase user
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      uid = cred.user!.uid;

      // Step 3: save user in Firestore
      final userRef = _firestore.collection("users").doc(uid);
      transaction.set(userRef, {
        "uid": uid,
        "name": name,
        "phone": phone,
        "email": email,
        "role": "admin",
        "createdAt": DateTime.now(),
        "updatedAt": DateTime.now(),
      });

      // Step 4: mark code as used
      final codeRef = _firestore.collection("invitation_codes").doc(doc.id);
      transaction.update(codeRef, {"used": true});
    });

    // 🔹 Fetch back the user document after transaction
    final newUserDoc = await _firestore.collection("users").doc(uid).get();
    return newUserDoc.data() as Map<String, dynamic>;
  }

  /// ================
  /// SAVE PLAYER ID
  /// ================
  Future<void> savePlayerId(String uid, String playerId) async {
    await _firestore.collection("users").doc(uid).update({"oneSignalPlayerId": playerId});
  }

  /// ================
  /// NOTIFICATION METHODS
  /// ================
  
  /// Send notification to specific user
  Future<void> sendNotificationToUser({
    required String userId,
    required String title,
    required String body,
    Map<String, dynamic>? additionalData,
  }) async {
    // Get user's OneSignal player ID
    final userDoc = await _firestore.collection("users").doc(userId).get();
    final userData = userDoc.data();
    final playerId = userData?['oneSignalPlayerId'];
    
    if (playerId == null || playerId.isEmpty) {
      throw Exception("User does not have a valid OneSignal player ID");
    }
    
    // Store notification in Firestore for tracking
    await _firestore.collection("notifications").add({
      "userId": userId,
      "playerId": playerId,
      "title": title,
      "body": body,
      "additionalData": additionalData,
      "sentAt": DateTime.now(),
      "status": "pending",
    });
    
    // Note: Actual OneSignal API call would be made from your backend
    // This is just storing the notification data in Firestore
    print("Notification queued for user $userId: $title");
  }

  /// Send notification to all users with specific role
  Future<void> sendNotificationToRole({
    required String role,
    required String title,
    required String body,
    Map<String, dynamic>? additionalData,
  }) async {
    // Get all users with the specified role
    final usersQuery = await _firestore
        .collection("users")
        .where("role", isEqualTo: role)
        .get();
    
    final users = usersQuery.docs;
    
    if (users.isEmpty) {
      print("No users found with role: $role");
      return;
    }
    
    // Send notification to each user
    for (final userDoc in users) {
      final userData = userDoc.data();
      final playerId = userData['oneSignalPlayerId'];
      
      if (playerId != null && playerId.isNotEmpty) {
        await sendNotificationToUser(
          userId: userDoc.id,
          title: title,
          body: body,
          additionalData: additionalData,
        );
      }
    }
    
    print("Notifications sent to ${users.length} users with role: $role");
  }

  /// Get user's notification history
  Future<List<Map<String, dynamic>>> getUserNotifications(String userId) async {
    final query = await _firestore
        .collection("notifications")
        .where("userId", isEqualTo: userId)
        .orderBy("sentAt", descending: true)
        .limit(50)
        .get();
    
    return query.docs.map((doc) => doc.data()).toList();
  }

  /// Mark notification as read
  Future<void> markNotificationAsRead(String notificationId) async {
    await _firestore
        .collection("notifications")
        .doc(notificationId)
        .update({"readAt": DateTime.now()});
  }

}
