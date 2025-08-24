# Enhanced OneSignal Integration

This document describes the enhanced OneSignal integration for the Markini appointment booking app.

## Overview

The enhanced OneSignal integration provides:
- Robust notification handling
- User-specific notification management
- Notification history and read status tracking
- Role-based notification targeting
- Comprehensive error handling
- Notification UI components

## Architecture

### 1. NotificationService
A singleton service that handles OneSignal initialization and provides a clean API for notification operations.

**Key Features:**
- OneSignal initialization and configuration
- Notification permission management
- User tagging and properties
- Notification click handling with navigation
- External user ID management

### 2. AuthProvider Integration
Enhanced authentication provider that integrates with OneSignal for user-specific notifications.

**Key Features:**
- Automatic OneSignal setup on login/registration
- Player ID management and storage
- Notification sending capabilities
- User role-based notification targeting

### 3. Firebase Services
Extended Firebase services to support notification storage and management.

**Key Features:**
- Notification history storage in Firestore
- User notification tracking
- Read status management
- Role-based notification queries

### 4. UI Components
Reusable notification components for the app.

**Key Features:**
- NotificationBadge widget with unread count
- NotificationsDialog for viewing notification history
- Automatic notification status updates

## Setup Instructions

### 1. Initialize OneSignal
The service is automatically initialized in `main.dart`:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  // Initialize Notification Service
  try {
    await NotificationService().initialize();
    print("Notification service initialized successfully");
  } catch (e) {
    print("Failed to initialize notification service: $e");
  }
  
  runApp(const MyApp());
}
```

### 2. Using NotificationBadge Widget
Add notification badges to your app bars or navigation:

```dart
NotificationBadge(
  child: IconButton(
    icon: Icon(Icons.notifications),
    onPressed: () {
      // Custom action if needed
    },
  ),
  badgeColor: Colors.red,
  textColor: Colors.white,
  badgeSize: 20,
)
```

### 3. Sending Notifications
Use the AuthProvider to send notifications:

```dart
// Send to specific user
await authProvider.sendNotificationToUser(
  userId: 'user_id',
  title: 'Appointment Reminder',
  body: 'Your appointment is in 1 hour',
  additionalData: {
    'type': 'appointment',
    'id': 'appointment_id',
  },
);

// Send to all users with specific role
await authProvider.sendNotificationToRole(
  role: 'admin',
  title: 'New Booking',
  body: 'A new appointment has been booked',
  additionalData: {
    'type': 'booking',
    'id': 'booking_id',
  },
);
```

## Notification Types

The system supports different notification types with automatic navigation:

### 1. Appointment Notifications
```dart
{
  'type': 'appointment',
  'id': 'appointment_id'
}
```
- Navigates to appointment details screen

### 2. Service Notifications
```dart
{
  'type': 'service',
  'id': 'service_id'
}
```
- Navigates to service details screen

### 3. Admin Notifications
```dart
{
  'type': 'admin',
  'id': null
}
```
- Navigates to admin dashboard

### 4. Booking Notifications
```dart
{
  'type': 'booking',
  'id': 'booking_id'
}
```
- Navigates to booking details screen

## Database Schema

### Users Collection
```json
{
  "uid": "user_id",
  "name": "User Name",
  "email": "user@example.com",
  "role": "customer|admin",
  "oneSignalPlayerId": "player_id",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

### Notifications Collection
```json
{
  "userId": "user_id",
  "playerId": "one_signal_player_id",
  "title": "Notification Title",
  "body": "Notification Body",
  "additionalData": {
    "type": "appointment",
    "id": "appointment_id"
  },
  "sentAt": "timestamp",
  "readAt": "timestamp|null",
  "status": "pending|sent|failed"
}
```

## API Reference

### NotificationService

#### Methods
- `initialize()` - Initialize OneSignal
- `getPermission()` - Get current notification permission
- `requestPermission()` - Request notification permission
- `setExternalUserId(String userId)` - Set external user ID
- `setUserTags(Map<String, String> tags)` - Set user tags
- `getUserTags()` - Get user tags
- `clearAllNotifications()` - Clear all notifications

#### Properties
- `playerId` - Current OneSignal player ID
- `initialized` - Whether the service is initialized
- `notificationsEnabled` - Whether notifications are enabled

### AuthProvider

#### Methods
- `initializeOneSignal()` - Initialize OneSignal for the app
- `oneSignalSetup(String? playerId)` - Set up OneSignal for user
- `sendNotificationToUser(...)` - Send notification to specific user
- `sendNotificationToRole(...)` - Send notification to role
- `getNotificationPermission()` - Get notification permission
- `disableNotifications()` - Disable notifications

### FirebaseServices

#### Methods
- `savePlayerId(String uid, String playerId)` - Save player ID to user
- `sendNotificationToUser(...)` - Send notification to user
- `sendNotificationToRole(...)` - Send notification to role
- `getUserNotifications(String userId)` - Get user's notifications
- `markNotificationAsRead(String notificationId)` - Mark notification as read

## Error Handling

The integration includes comprehensive error handling:

1. **Initialization Errors**: Logged and handled gracefully
2. **Permission Errors**: User is prompted to enable notifications
3. **Network Errors**: Retry mechanisms for failed operations
4. **Database Errors**: Proper error messages and fallbacks

## Best Practices

### 1. Notification Content
- Keep titles under 50 characters
- Keep body text under 200 characters
- Use clear, actionable language
- Include relevant data in additionalData

### 2. Timing
- Send notifications at appropriate times
- Avoid spam (max 1 notification per hour per user)
- Use timezone-aware scheduling

### 3. User Experience
- Always provide navigation context in additionalData
- Mark notifications as read when user interacts
- Show notification count badges
- Provide notification history

### 4. Performance
- Batch notifications when possible
- Use role-based targeting instead of individual sends
- Cache notification data locally
- Implement pagination for notification history

## Testing

### 1. Local Testing
```dart
// Test notification sending
await authProvider.sendNotificationToUser(
  userId: 'test_user_id',
  title: 'Test Notification',
  body: 'This is a test notification',
  additionalData: {'type': 'test'},
);
```

### 2. Permission Testing
```dart
// Check notification permission
final permission = authProvider.getNotificationPermission();
print('Notification permission: $permission');
```

### 3. UI Testing
```dart
// Test notification badge
NotificationBadge(
  child: Icon(Icons.notifications),
  onTap: () => print('Notification tapped'),
)
```

## Troubleshooting

### Common Issues

1. **Notifications not received**
   - Check OneSignal initialization
   - Verify player ID is saved
   - Check notification permissions
   - Ensure backend is sending notifications

2. **Player ID not saved**
   - Check Firebase connection
   - Verify user authentication
   - Check Firestore rules

3. **Navigation not working**
   - Verify additionalData structure
   - Check route definitions
   - Ensure context is available

### Debug Information
Enable verbose logging:
```dart
OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
```

## Future Enhancements

1. **Scheduled Notifications**: Support for delayed notifications
2. **Rich Notifications**: Support for images and actions
3. **Notification Templates**: Predefined notification templates
4. **Analytics**: Notification engagement tracking
5. **A/B Testing**: Test different notification content
6. **Geolocation**: Location-based notifications
7. **In-App Messages**: Rich in-app messaging
8. **Email Integration**: Email notifications as fallback

## Support

For issues or questions about the OneSignal integration:
1. Check the OneSignal documentation
2. Review Firebase Firestore rules
3. Check app permissions
4. Verify OneSignal dashboard configuration
