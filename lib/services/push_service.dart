import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'notification_service.dart';

/// Handler untuk pesan FCM saat aplikasi di background / terminated.
/// HARUS berupa fungsi top-level (di luar class).
/// Pesan yang memuat `notification` otomatis ditampilkan oleh sistem Android.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('FCM background: ${message.messageId}');
}

/// Pembungkus Firebase Cloud Messaging (materi 16).
class PushService {
  /// Dipanggil dari main() sebelum runApp.
  /// Aman jika Firebase belum dikonfigurasi (google-services.json belum ada):
  /// aplikasi tetap berjalan, hanya fitur push yang nonaktif.
  static Future<bool> siapkanFirebase() async {
    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      return true;
    } catch (e) {
      debugPrint('Firebase belum aktif (cek google-services.json): $e');
      return false;
    }
  }

  bool get aktif => Firebase.apps.isNotEmpty;

  /// Meminta izin, memasang listener foreground/background/terminated,
  /// lalu mengembalikan token FCM perangkat.
  Future<String?> init({required VoidCallback onForeground}) async {
    if (!aktif) return null;

    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);

      // 1. Foreground: aplikasi sedang dibuka -> tampilkan via notifikasi lokal
      FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
        final n = message.notification;
        if (n != null) {
          await NotificationService().show(
            title: n.title ?? 'Notifikasi',
            body: n.body ?? '',
          );
        }
        onForeground();
      });

      // 2. Background: pengguna mengetuk notifikasi dari tray sistem
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('FCM dibuka dari background: ${message.messageId}');
        onForeground();
      });

      // 3. Terminated: aplikasi dibuka dari notifikasi saat sebelumnya tertutup penuh
      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        debugPrint('FCM dibuka dari terminated: ${initialMessage.messageId}');
        onForeground();
      }

      final token = await messaging.getToken();
      debugPrint('FCM Token: $token');
      return token;
    } catch (e) {
      debugPrint('Gagal menyiapkan FCM: $e');
      return null;
    }
  }

  Future<String?> ambilToken() async {
    if (!aktif) return null;
    try {
      return await FirebaseMessaging.instance.getToken();
    } catch (e) {
      debugPrint('Gagal mengambil token: $e');
      return null;
    }
  }

  /// Token FCM bisa berganti sewaktu-waktu; server perlu diberi tahu.
  void pantauTokenBaru(void Function(String token) onRefresh) {
    if (!aktif) return;
    FirebaseMessaging.instance.onTokenRefresh.listen(onRefresh);
  }
}
