import 'dart:convert';
import 'dart:io';
import 'package:Digibells/firebase_notification/call_notification.dart';
import 'package:Digibells/firebase_notification/local_notification_service.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:ios_utsname_ext/extension.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../app_screens/app_screens.dart';
import '../constants/app_constants.dart';
import '../main.dart';
import '../soketIO/model/incoming_call_model.dart';
import '../utils/logger.dart';

String callId1 = '';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  logger.i("IT'S HERE At BACKGROUND **${message.data['title']}");
  logger.w("ccc ${message.toMap()}");

  // Handle visitor ending/cutting the call while phone is ringing in background/killed
  final String? topAction = message.data['actionType']?.toString();
  final String? title = message.data['title']?.toString();
  if (topAction == 'callCut' ||
      topAction == 'reject' ||
      topAction == 'callEnded' ||
      title == 'Call Ended' ||
      title == 'Call Missed' ||
      title == 'Missed Call') {
    logger.w("Visitor ended call (background FCM) — stopping CallKit ringing immediately");
    await FlutterCallkitIncoming.endAllCalls();
    return;
  }

  if (title == 'Incoming Voice Call...' || title == 'Incoming Video Call...') {
    logger.w("REDIRECT FROM background..");
    final data = json.decode(message.data['data']);

    if (data is Map && data.containsKey('actionType')) {
      logger.i("IT'S HERE At BACKGROUND 1414${data['actionType']}");
      if (data['actionType'] == 'reject' || data['actionType'] == 'callCut' || data['actionType'] == 'noResponse') {
        await FlutterCallkitIncoming.endAllCalls();
      } else {
        await showIncomingCallNotification(message.data);
      }
    } else {
      logger.i("IT'S HERE At BACKGROUND 3${message.data}");
      await showIncomingCallNotification(message.data);
    }
  } else {
    logger.i("IT'S HERE At BACKGROUND 1${message.data['title']}");
    return;
  }
}

@pragma('vm:entry-point')
class NotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  static bool _listenersInitialized = false; // Make this static to share across instances

  NotificationService() {
    _initializeFirebaseMessaging();
  }

  void _initializeFirebaseMessaging() async {
    if (_listenersInitialized) return;

    // Handle background messages with top-level entry point immediately
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // On iOS, request APNs notification permission here.
    // On Android, all runtime permissions (including notifications, camera, mic,
    // phone, bluetooth, full-screen intent) are requested sequentially in main.dart
    // to prevent Android's "Can request only one set of permissions at a time" collision.
    if (Platform.isIOS) {
      NotificationSettings settings = await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        logger.i('User granted iOS notification permission');
      } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
        logger.i('User granted provisional iOS notification permission');
      } else {
        logger.w('User declined or has not accepted iOS notification permission');
      }
    }


    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async{
     logger.i("IT'S HERE At BACKGROUND 12${message.data['title']}");
      logger.w("Local Notification = ${message.toMap()}");
      logger.w("Local Notification 11= ${message.data['title']}");
      //AlertUtils.showToast(message.data['title']);
      handleNotification(message, fromTap: false);
     // _checkForInitialMessage();
    });

    // Handle notification taps (background -> foreground)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      logger.w("Notification opened = ${message.toMap()}");
      handleNotification(message, fromTap: true);
     // _handleMessage(message);
    });

    // Handle notification tap when app was terminated (cold start)
    _firebaseMessaging.getInitialMessage().then((RemoteMessage? message) {
      if (message != null && message.data['type'] == 'callback_request') {
        Future.delayed(const Duration(milliseconds: 600), () {
          navigatorKey.currentState?.pushNamed(
            AppScreens.callHistoryScreen,
            arguments: 1,
          );
        });
      }
    });


     _listenersInitialized = true; // Mark as initialized
  }

    Future<String?> getToken() async {
    return await _firebaseMessaging.getToken();
  }
  
  Future<void> handleNotification(dynamic message, {bool fromTap = false}) async {
    final String? msgType = message.data['type']?.toString();
    if (msgType == 'callback_request') {
      if (fromTap) {
        await navigatorKey.currentState?.pushNamed(
          AppScreens.callHistoryScreen,
          arguments: 1,
        );
      } else {
        await LocalNotificationService().showNotification(
          title: message.data['title']?.toString() ?? 'Callback Request',
          body: message.data['body']?.toString() ?? 'Someone requested a callback',
          payload: jsonEncode(message.data),
        );
      }
      return;
    }

    final String? topAction = message.data['actionType']?.toString();
    final String? title = message.data['title']?.toString();
    if (topAction == 'callCut' ||
        topAction == 'reject' ||
        topAction == 'callEnded' ||
        title == 'Call Ended' ||
        title == 'Call Missed' ||
        title == 'Missed Call') {
      logger.w("Visitor ended call (foreground FCM) — stopping CallKit ringing immediately");
      await FlutterCallkitIncoming.endAllCalls();
      return;
    }

    if (title == 'Incoming Voice Call...' || title == 'Incoming Video Call...') {
      logger.w("REDIRECT FROM NOTTTTTTT.. — showing full-screen CallKit UI");

      try {
        // Always show the native full-screen incoming call UI (works for
        // foreground, background, AND killed states). This triggers the
        // CallkitIncomingActivity overlay so the user sees Accept/Decline
        // even when the phone is locked or another app is in front.
        await showIncomingCallNotification(message.data);
        logger.w("showIncomingCallNotification called successfully");
      } on Exception catch (e) {
        logger.e("ERROR showing CallKit screen ==> $e");
      }
    }
  }
}

class PushNotificationService {
   FirebaseMessaging _fcm = FirebaseMessaging.instance;

    FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  Future initialize() async {
   // Request permissions
   //  await _fcm.requestPermission(
   //    alert: true,
   //    announcement: false,
   //    badge: true,
   //    carPlay: false,
   //    criticalAlert: false,
   //    provisional: false,
   //    sound: true,
   //  );

    await getDeviceData();
  }

  Future getDeviceData() async {
    final DeviceInfoPlugin deviceInfoPlugin = DeviceInfoPlugin();
    SharedPreferences pref = await SharedPreferences.getInstance();
    String token = pref.getString(AppConstants.fcmToken) ?? '';
    String? voipToken = pref.getString(AppConstants.voipToken);

    try {
      // On iOS, APNs token may take a moment after first launch permission grant
      if (Platform.isIOS) {
        for (int attempt = 0; attempt < 5; attempt++) {
          final apns = await _fcm.getAPNSToken();
          if (apns != null && apns.isNotEmpty) break;
          await Future.delayed(const Duration(milliseconds: 300));
        }
      }
      final fetchedToken = await _fcm.getToken();
      if (fetchedToken != null && fetchedToken.isNotEmpty) {
        token = fetchedToken;
      }
    } catch (e) {
      logger.w('Could not fetch FCM token immediately: $e');
    }

    PackageInfo? packageInfo;
    try {
      packageInfo = await PackageInfo.fromPlatform();
    } catch (e) {
      logger.w('PackageInfo error: $e');
    }

    String? osVersion;
    String? deviceCompany;
    String? model;
    String? deviceId;

    try {
      if (Platform.isAndroid) {
        var build = await deviceInfoPlugin.androidInfo;
        osVersion = build.version.sdkInt.toString();
        deviceCompany = '${build.manufacturer} - ${build.brand}';
        model = build.model;
        deviceId = build.id;
      } else if (Platform.isIOS) {
        var data = await deviceInfoPlugin.iosInfo;
        osVersion = data.systemVersion;
        deviceCompany = 'Apple - ${data.utsname.machine.iOSProductName}';
        model = data.model;
        deviceId = data.identifierForVendor ?? 'ios-${DateTime.now().millisecondsSinceEpoch}';

        try {
          // Wait briefly on fresh iOS installs for PushKit to deliver the VoIP token
          for (int attempt = 0; attempt < 6; attempt++) {
            final fetchedVoip = await FlutterCallkitIncoming.getDevicePushTokenVoIP();
            if (fetchedVoip != null && fetchedVoip.toString().isNotEmpty) {
              voipToken = fetchedVoip.toString();
              break;
            }
            await Future.delayed(const Duration(milliseconds: 300));
          }
          logger.i('Fetched VoIP PushKit Token: $voipToken');
        } catch (e) {
          logger.e('Failed to fetch VoIP PushKit token: $e');
        }
      }
    } catch (e) {
      logger.e('Failed to get platform device info: $e');
    }

    deviceId = deviceId ?? 'device-${DateTime.now().millisecondsSinceEpoch}';

    Map<String, dynamic> data = {
      "deviceId": deviceId,
      "fcmToken": token,
      "voipToken": voipToken ?? '',
      "deviceCompany": deviceCompany ?? 'Unknown',
      "deviceName": model ?? 'Mobile Device',
      "os": Platform.isAndroid ? 'android' : 'ios',
      "appVersion": packageInfo?.version.toString() ?? '1.0.0',
      "osVersion": osVersion ?? '1.0',
    };

    if (token.isNotEmpty) {
      await pref.setString(AppConstants.fcmToken, token);
    }
    if (voipToken != null && voipToken.isNotEmpty) {
      await pref.setString(AppConstants.voipToken, voipToken);
    }
    await pref.setString(AppConstants.deviceId, deviceId);
    String deviceData = jsonEncode(data);
    await pref.setString(AppConstants.deviceData, deviceData);
  }
}
