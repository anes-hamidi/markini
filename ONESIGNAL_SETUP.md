# OneSignal Integration Setup Guide

This guide will help you set up OneSignal push notifications for your Flutter appointment booking app.

## Prerequisites

1. OneSignal account (free at [onesignal.com](https://onesignal.com))
2. Flutter project with the OneSignal Flutter SDK already added to `pubspec.yaml`

## Step 1: Create OneSignal App

1. Go to [OneSignal Dashboard](https://app.onesignal.com/)
2. Click "New App/Website"
3. Choose "Mobile App" as the platform
4. Enter your app name (e.g., "Markini Appointment App")
5. Select "Flutter" as the platform
6. Click "Create App"

## Step 2: Configure OneSignal App Settings

### Android Configuration

1. In your OneSignal dashboard, go to **Settings > Message & Grouping**
2. Copy your **OneSignal App ID**
3. Update the `_oneSignalAppId` in `lib/services/onesignal_service.dart`:

```dart
static const String _oneSignalAppId = 'YOUR_ACTUAL_ONESIGNAL_APP_ID';
```

4. For Android, you'll also need to configure Firebase Cloud Messaging (FCM):
   - Go to [Firebase Console](https://console.firebase.google.com/)
   - Select your project
   - Go to Project Settings > Cloud Messaging
   - Copy the **Server Key**
   - In OneSignal dashboard, go to **Settings > Message & Grouping > Android Configuration**
   - Paste the FCM Server Key

### iOS Configuration

1. For iOS, you'll need an Apple Developer account and APNs certificate:
   - Go to [Apple Developer Portal](https://developer.apple.com/)
   - Create an APNs certificate
   - Download and upload it to OneSignal dashboard
   - Or use APNs Auth Key (recommended for production)

## Step 3: Update App Configuration

### Android Manifest (Already Updated)

The following permissions have been added to `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.WAKE_LOCK" />
<uses-permission android:name="android.permission.VIBRATE" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
<uses-permission android:name="android.permission.SYSTEM_ALERT_WINDOW" />
```

### iOS Info.plist (Already Updated)

The following configurations have been added to `ios/Runner/Info.plist`:

```xml
<key>UIBackgroundModes</key>
<array>
    <string>remote-notification</string>
</array>

<key>NSUserNotificationUsageDescription</key>
<string>We need to send you notifications about your appointments and important updates.</string>
```

## Step 4: Test the Integration

1. Run your app on a physical device (not simulator)
2. Check the console logs for OneSignal initialization messages
3. Look for the OneSignal Player ID in the logs
4. Go to OneSignal dashboard > Audience > All Users to see your device

## Step 5: Send Test Notifications

### From OneSignal Dashboard

1. Go to **Messages > New Push**
2. Enter a title and message
3. Select your app
4. Choose "All Users" or target specific users
5. Send the notification

### From Your Backend (Recommended for Production)

Use OneSignal REST API to send notifications programmatically:

```bash
curl --request POST \
  --url https://onesignal.com/api/v1/notifications \
  --header 'Authorization: Basic YOUR_REST_API_KEY' \
  --header 'Content-Type: application/json' \
  --data '{
    "app_id": "YOUR_ONESIGNAL_APP_ID",
    "include_player_ids": ["PLAYER_ID_1", "PLAYER_ID_2"],
    "contents": {"en": "Your appointment reminder"},
    "headings": {"en": "Appointment Reminder"},
    "data": {"type": "appointment_reminder", "appointment_id": "123"}
  }'
```

## Step 6: Implement Notification Handling

The app already includes notification handling in `OneSignalService`. You can customize the `_handleNotificationClick` method to navigate to specific screens based on notification data.

## Step 7: User Management

### Setting User Tags

Use the `NotificationProvider` to set user tags for targeting:

```dart
// Set user role
await notificationProvider.setUserRole('client');

// Set user type
await notificationProvider.setUserType('customer');

// Set custom tags
await notificationProvider.setUserTags({
  'subscription_type': 'premium',
  'location': 'New York'
});
```

### User Login/Logout

```dart
// When user logs in
await notificationProvider.setUserEmail('user@example.com');

// When user logs out
await notificationProvider.logout();
```

## Step 8: Notification Types

The app supports the following notification types:

1. **Appointment Reminders** - Sent before appointments
2. **New Appointments** - When new appointments are booked
3. **Appointment Cancellations** - When appointments are cancelled
4. **General Updates** - App updates and announcements

## Troubleshooting

### Common Issues

1. **Notifications not showing**: Check if notifications are enabled in device settings
2. **Player ID not generated**: Ensure the app is running on a physical device
3. **iOS notifications not working**: Verify APNs certificate configuration
4. **Android notifications not working**: Check FCM configuration

### Debug Mode

OneSignal debug mode is enabled by default. You can disable it by removing this line from `OneSignalService.initialize()`:

```dart
OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
```

## Security Considerations

1. Never expose your OneSignal REST API key in client-side code
2. Always send notifications from your backend server
3. Validate notification data on the server side
4. Use HTTPS for all API communications

## Production Checklist

- [ ] Replace `YOUR_ONESIGNAL_APP_ID` with actual App ID
- [ ] Configure FCM for Android
- [ ] Configure APNs for iOS
- [ ] Set up backend notification sending
- [ ] Test notifications on both platforms
- [ ] Disable debug mode for production
- [ ] Set up notification analytics
- [ ] Configure notification templates

## Support

For additional help:
- [OneSignal Documentation](https://documentation.onesignal.com/)
- [OneSignal Flutter SDK](https://github.com/OneSignal/OneSignal-Flutter-SDK)
- [OneSignal Community](https://community.onesignal.com/)
