import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../screens/meal_detail_screen.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('Background message received: ${message.messageId}');
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
  GlobalKey<ScaffoldMessengerState>();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized || Firebase.apps.isEmpty) return;
    _initialized = true;

    try {
      final messaging = FirebaseMessaging.instance;

      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      final token = await messaging.getToken();
      debugPrint('FCM Token: $token');

      await messaging.subscribeToTopic('daily_recipe');

      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
      FirebaseMessaging.onMessageOpenedApp.listen((_) => _openRandomRecipe());

      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        _openRandomRecipe();
      }
    } catch (e) {
      debugPrint('Грешка при поставување нотификации: $e');
    }
  }

  void _handleForegroundMessage(RemoteMessage message) {
    final title = message.notification?.title ?? 'Рецепт на денот';
    final body = message.notification?.body ??
        'Отвори ја апликацијата за да видиш рандом рецепт!';

    scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text('$title\n$body'),
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: 'Отвори',
          onPressed: _openRandomRecipe,
        ),
      ),
    );
  }

  void _openRandomRecipe() {
    navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => const MealDetailScreen(isRandom: true),
      ),
    );
  }
}