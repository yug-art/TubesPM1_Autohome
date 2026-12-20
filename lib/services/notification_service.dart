import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Pengelola notifikasi lokal (singleton).
/// Dipakai bersama oleh:
/// - WebSocket (materi 15): perubahan paket dari perangkat lain
/// - FCM (materi 16): pesan push yang tiba saat aplikasi sedang dibuka
///
/// Channel ID harus sama dengan meta-data di AndroidManifest.xml dan
/// `channel_id` di fcm_helper.php supaya push saat background ikut memakainya.
class NotificationService {
  NotificationService._internal();
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  static const String channelId = 'high_importance_channel';
  static const String channelName = 'Notifikasi Penting';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// ID unik per notifikasi (kalau sama, notifikasi lama tertimpa).
  int _nextId = 0;

  /// Aplikasi ini hanya memakai channel Android, jadi platform lain dilewati.
  bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;

  Future<void> init() async {
    if (_initialized) return;

    // Plugin akan melempar ArgumentError di platform non-Android karena
    // InitializationSettings hanya berisi konfigurasi Android.
    if (!_isAndroid) {
      _initialized = true;
      return;
    }

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings =
        InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings: settings);

    // Channel dibuat eksplisit agar notifikasi tampil sebagai pop-up (importance max)
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            channelId,
            channelName,
            description: 'Notifikasi realtime AutoHome',
            importance: Importance.max,
          ),
        );

    _initialized = true;
  }

  /// Android 13+ (API 33+) wajib meminta izin notifikasi saat runtime.
  Future<bool> requestPermission() async {
    if (!_isAndroid) return false;

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission() ?? false;
    debugPrint('Izin notifikasi: $granted');
    return granted;
  }

  Future<void> show({required String title, required String body}) async {
    // Bisa dipanggil dari WebSocket/FCM, pastikan plugin sudah siap.
    await init();
    if (!_isAndroid) return;

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: 'Notifikasi realtime AutoHome',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
    );

    await _plugin.show(
      id: _nextId++,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(android: androidDetails),
    );
  }
}
