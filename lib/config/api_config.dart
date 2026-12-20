/// Konfigurasi API terpusat.
/// Jika IP komputer (XAMPP) berubah, cukup ubah [host] di sini.
/// Cek IP dengan perintah `ipconfig` (IPv4 Address).
class ApiConfig {
  ApiConfig._();

  static const String host = '192.168.1.17';
  static const String baseUrl = 'http://$host/api_autohome';
  static const Duration timeout = Duration(seconds: 10);

  static String get read => '$baseUrl/read.php';
  static String get create => '$baseUrl/create.php';
  static String get edit => '$baseUrl/edit.php';
  static String get delete => '$baseUrl/delete.php';

  // ---- Materi 15: server realtime (Node.js + Socket.IO) ----
  static const int realtimePort = 3000;
  static String get realtimeUrl => 'http://$host:$realtimePort';

  // ---- Materi 16: FCM + pesanan (PHP + MySQL) ----
  static String get registerToken => '$baseUrl/register_token.php';
  static String get pesananCreate => '$baseUrl/pesanan_create.php';
  static String get pesananRead => '$baseUrl/pesanan_read.php';
  static String get pesananUpdateStatus => '$baseUrl/pesanan_update_status.php';
}
