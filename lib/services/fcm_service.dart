import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_peliculas202601/services/notifications_service.dart';

class FcmService {
  static final FcmService _instance = FcmService._();
  factory FcmService() => _instance;
  FcmService._();

  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  String? _token;
  String? get token => _token;

  Future<void> init() async {
    await requestPermission();
    await getToken();
    _listenTokenRefresh();
    _listenForegroundMessages();
    _listenBackgroundTap();
  }

  Future<void> requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    debugPrint('FCM: Permission status: ${settings.authorizationStatus}');
  }

  Future<void> getToken() async {
    _token = await _messaging.getToken();
    debugPrint('FCM Token: $_token');
  }

  void _listenTokenRefresh() {
    _messaging.onTokenRefresh.listen((newToken) {
      _token = newToken;
      debugPrint('FCM Token refreshed: $newToken');
    });
  }

  void _listenForegroundMessages() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('FCM: Foreground message received');
      debugPrint('FCM: ${message.notification?.title}');
      debugPrint('FCM: ${message.notification?.body}');
      debugPrint('FCM: Data: ${message.data}');

      final title = message.notification?.title ?? 'Nueva notificacion';
      final body = message.notification?.body ?? '';

      NotificationsService.showSnackbar('$title\n$body');
    });
  }

  void _listenBackgroundTap() {
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('FCM: Notification tapped (app in background)');
      _navigateByPayload(message.data);
    });
  }

  Future<void> checkInitialMessage() async {
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('FCM: App opened from terminated state by notification');
      _navigateByPayload(initialMessage.data);
    }
  }

  void _navigateByPayload(Map<String, dynamic> data) {
    if (data.containsKey('route')) {
      navigatorKey.currentState?.pushNamed(data['route'] as String, arguments: data);
      return;
    }

    if (data.containsKey('movie_id')) {
      final movieId = int.tryParse(data['movie_id'].toString());
      if (movieId != null) {
        navigatorKey.currentState?.pushNamed('detail', arguments: movieId);
        return;
      }
    }
  }

  Future<void> subscribeToTopic(String topic) async {
    await _messaging.subscribeToTopic(topic);
    debugPrint('FCM: Subscribed to topic: $topic');
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    await _messaging.unsubscribeFromTopic(topic);
    debugPrint('FCM: Unsubscribed from topic: $topic');
  }
}
