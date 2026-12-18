import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> setScoreTopic(bool enabled, String code) async {
  if (kIsWeb ||
      ![TargetPlatform.iOS, TargetPlatform.android]
          .contains(defaultTargetPlatform)) return;
  if (Firebase.apps.isEmpty) await Firebase.initializeApp();
  final prefs = await SharedPreferences.getInstance();
  final old = prefs.getString('scoreTopic') ?? 'newroz_scores';
  final topic = code == 'en' ? 'newroz_scores' : 'newroz_scores_$code';
  final messaging = FirebaseMessaging.instance;
  if (enabled) await messaging.subscribeToTopic(topic);
  if (!enabled || old != topic) await messaging.unsubscribeFromTopic(old);
  await prefs.setString('scoreTopic', topic);
  await prefs.setBool('scorePush', enabled);
}
