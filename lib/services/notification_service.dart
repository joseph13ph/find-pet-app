import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../screens/messages_screen.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const AndroidNotificationChannel _androidChannel = AndroidNotificationChannel(
    'find_pet_messages',
    'Mensajes Find Pet',
    description: 'Notificaciones de mensajes y actividad de Find Pet',
    importance: Importance.high,
  );

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  GlobalKey<NavigatorState>? _navigatorKey;
  bool _initialized = false;
  String? _pendingRecipient;

  Future<void> initialize(GlobalKey<NavigatorState> navigatorKey) async {
    _navigatorKey = navigatorKey;
    if (_initialized) {
      return;
    }

    await _initializeLocalNotifications();
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessage.listen(_onForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpenedApp);

    final RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _queueNavigationFromData(initialMessage.data);
    }

    _initialized = true;
  }

  Future<void> initializeBackground() async {
    await _initializeLocalNotifications();
  }

  Future<void> handleBackgroundMessage(RemoteMessage message) async {
    await _showLocalNotification(message);
  }

  Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

    await _localNotifications.initialize(
      settings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        _handleNotificationPayload(response.payload);
      },
    );

    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _localNotifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidImplementation?.createNotificationChannel(_androidChannel);
  }

  Future<void> _onForegroundMessage(RemoteMessage message) async {
    await _showLocalNotification(message);
  }

  void _onMessageOpenedApp(RemoteMessage message) {
    _queueNavigationFromData(message.data);
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    final Map<String, dynamic> data = Map<String, dynamic>.from(message.data);
    final String title =
        (message.notification?.title ?? data['title'] ?? 'Find Pet').toString();
    final String body = (message.notification?.body ?? data['body'] ?? data['text'] ??
            'Tienes una actualización nueva')
        .toString();

    await _localNotifications.show(
      message.hashCode,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'find_pet_messages',
          'Mensajes Find Pet',
          channelDescription: 'Notificaciones de mensajes y actividad de Find Pet',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      payload: jsonEncode(data),
    );
  }

  void _handleNotificationPayload(String? payload) {
    if (payload == null || payload.trim().isEmpty) {
      _openMessages();
      return;
    }

    try {
      final Map<String, dynamic> data = jsonDecode(payload) as Map<String, dynamic>;
      _queueNavigationFromData(data);
    } catch (_) {
      _openMessages();
    }
  }

  void _queueNavigationFromData(Map<String, dynamic> data) {
    final String recipient = _recipientFromData(data);
    if (recipient.isNotEmpty) {
      _pendingRecipient = recipient;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _flushPendingNavigation();
    });
  }

  String _recipientFromData(Map<String, dynamic> data) {
    final String from = (data['from'] ?? data['sender'] ?? data['senderId'] ?? '').toString().trim();
    final String to = (data['to'] ?? data['recipient'] ?? data['recipientId'] ?? '').toString().trim();
    return to.isNotEmpty ? to : from;
  }

  void _flushPendingNavigation() {
    final NavigatorState? navigator = _navigatorKey?.currentState;
    if (navigator == null) {
      return;
    }

    final String recipient = _pendingRecipient?.trim() ?? '';
    _pendingRecipient = null;

    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => MessagesScreen(initialRecipient: recipient.isEmpty ? null : recipient),
      ),
    );
  }

  void _openMessages() {
    _pendingRecipient = null;
    final NavigatorState? navigator = _navigatorKey?.currentState;
    if (navigator == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _openMessages();
      });
      return;
    }

    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => const MessagesScreen(),
      ),
    );
  }

  Future<void> requestPermissionsIfNeeded() async {
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
  }

  /// Notificación local cuando llega un mensaje (app abierta o en segundo plano).
  Future<void> showIncomingMessage({
    required String messageId,
    required String sender,
    required String title,
    required String body,
  }) async {
    final Map<String, String> payload = <String, String>{
      'from': sender,
      'type': 'chat',
    };

    await _localNotifications.show(
      messageId.hashCode,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'find_pet_messages',
          'Mensajes Find Pet',
          channelDescription: 'Notificaciones de mensajes y actividad de Find Pet',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          playSound: true,
          enableVibration: true,
        ),
      ),
      payload: jsonEncode(payload),
    );
  }
}