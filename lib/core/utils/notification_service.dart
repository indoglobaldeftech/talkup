import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

const AndroidNotificationChannel channel = AndroidNotificationChannel(
  'high_importance_channel', // id
  'High Importance Notifications', // title
  description: 'This channel is used for important notifications.', // description
  importance: Importance.high,
);

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

class NotificationService {
  static final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  static const String _fcmTokenKey = 'fcm_token';

  // Request permission for notifications
  static Future<void> requestNotificationPermission() async {
    try {
      await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
        announcement: false,
      );
      print('Notification permission granted!');
    } catch (e) {
      print('Error requesting notification permission: $e');
    }
  }

  // Get FCM token and save it to local preferences
  static Future<String?> getAndSaveFcmToken() async {
    try {
      String? token = await _firebaseMessaging.getToken();
      
      // Print the token to console
      print('FCM Token: $token');
      
      if (token != null) {
        // Save token to local preferences
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString(_fcmTokenKey, token);
        print('FCM Token saved to local preferences');
      } else {
        print('FCM Token is null');
      }
      return token;
    } catch (e) {
      print('Error getting FCM token: $e');
      return null;
    }
  }

  // Get FCM token from local preferences
  static Future<String?> getFcmTokenFromPreferences() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString(_fcmTokenKey);
      print('FCM Token from preferences: $token');
      return token;
    } catch (e) {
      print('Error getting FCM token from preferences: $e');
      return null;
    }
  }

  // Listen for token refresh
  static void onTokenRefresh() {
    _firebaseMessaging.onTokenRefresh.listen((token) {
      print('FCM Token refreshed: $token');
      
      // Save the new token to local preferences
      SharedPreferences.getInstance().then((prefs) {
        prefs.setString(_fcmTokenKey, token);
        print('New FCM Token saved to local preferences');
      });
    }).onError((error) {
      print('Error listening for token refresh: $error');
    });
  }

  // Initialize the notification service
  static Future<void> initialize() async {
    // Request notification permission
    await requestNotificationPermission();
    
    // Initialize local notifications plugin
    await flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
    
    // Listen for foreground notifications
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Foreground notification received: ' + (message.notification?.title ?? ''));
      _showNotification(message);
    });
    
    // Listen for background notifications when app is resumed
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('Notification clicked when app was in background: ' + (message.notification?.title ?? ''));
      // You can navigate to a specific screen based on the notification
    });
    
    // Get and save the initial FCM token
    await getAndSaveFcmToken();
    
    // Listen for token refresh
    onTokenRefresh();
  }
  
  // Show local notification when in foreground
  static Future<void> _showNotification(RemoteMessage message) async {
    if (message.notification != null) {
      try {
        AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          importance: Importance.max,
          priority: Priority.high,
          ticker: 'ticker',
          playSound: true,
          enableVibration: true,
          // Use the default system icon if app icon is not available
          icon: 'mipmap/ic_launcher',
        );
        
        await flutterLocalNotificationsPlugin.show(
          0, 
          message.notification!.title, 
          message.notification!.body,
          NotificationDetails(android: androidPlatformChannelSpecifics),
        );
      } catch (e) {
        print('Error showing notification: $e');
        // Fallback: try to show without specifying icon
        try {
          AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
            importance: Importance.max,
            priority: Priority.high,
            ticker: 'ticker',
            playSound: true,
            enableVibration: true,
          );
          
          await flutterLocalNotificationsPlugin.show(
            0, 
            message.notification!.title, 
            message.notification!.body,
            NotificationDetails(android: androidPlatformChannelSpecifics),
          );
        } catch (fallbackError) {
          print('Fallback notification also failed: $fallbackError');
        }
      }
    }
  }
  
  // Get the initial notification when app is launched from terminated state
  static Future<RemoteMessage?> getInitialMessage() async {
    return await FirebaseMessaging.instance.getInitialMessage();
  }
  
  // Check if app was launched from a notification
  static Future<void> checkForInitialNotification() async {
    RemoteMessage? initialMessage = await getInitialMessage();
    if (initialMessage != null) {
      print('App launched from notification: ' + (initialMessage.notification?.title ?? ''));
      // Handle the notification
    }
  }
}