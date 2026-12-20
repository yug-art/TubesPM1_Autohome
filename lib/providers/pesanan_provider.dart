import 'package:flutter/foundation.dart';

import '../models/pesanan.dart';
import '../services/pesanan_service.dart';
import '../services/prefs_service.dart';
import '../services/push_service.dart';

/// State global pesanan + pendaftaran token FCM (materi 16).
///
/// Alur push:
/// 1. [init] mengambil token FCM perangkat dan mendaftarkannya ke MySQL.
/// 2. Status pesanan diubah di server (PHP) -> PHP mengirim push lewat FCM.
/// 3. Perangkat menerima push -> notifikasi tampil, daftar pesanan dimuat ulang.
class PesananProvider extends ChangeNotifier {
  final PesananService _service = PesananService();
  final PushService _push = PushService();
  final PrefsService _prefs = PrefsService();

  String _userId = '';
  String? _token;
  bool _fcmSiap = false;
  String _statusFcm = 'Menyiapkan notifikasi...';

  List<Pesanan> _pesanan = [];
  bool _loading = false;
  String? _error;

  String get userId => _userId;
  String? get token => _token;
  bool get fcmSiap => _fcmSiap;
  String get statusFcm => _statusFcm;
  List<Pesanan> get pesanan => List.unmodifiable(_pesanan);
  bool get loading => _loading;
  String? get error => _error;

  Future<void> init() async {
    _userId = await _prefs.ambilUserId();
    notifyListeners();

    await _siapkanFcm();
    await muat();
  }

  Future<void> _siapkanFcm() async {
    final token = await _push.init(onForeground: muat);

    if (token == null) {
      _fcmSiap = false;
      _statusFcm = 'Push belum aktif. Periksa konfigurasi Firebase.';
      notifyListeners();
      return;
    }

    _token = token;
    final tersimpan = await _prefs.ambilFcmToken();
    if (tersimpan == token) {
      // token tidak berubah, tidak perlu dikirim ulang
      _fcmSiap = true;
      _statusFcm = 'Notifikasi siap diterima!';
    } else {
      await _daftarkan(token);
    }
    notifyListeners();

    _push.pantauTokenBaru((baru) async {
      _token = baru;
      await _daftarkan(baru);
      notifyListeners();
    });
  }

  Future<void> _daftarkan(String token) async {
    final ok = await _service.daftarkanToken(userId: _userId, fcmToken: token);
    if (ok) {
      await _prefs.simpanFcmToken(token);
      _fcmSiap = true;
      _statusFcm = 'Notifikasi siap diterima!';
    } else {
      _fcmSiap = false;
      _statusFcm = 'Gagal mendaftarkan token. Periksa server PHP dan alamat IP.';
    }
  }

  /// Memaksa kirim ulang token ke server (mis. setelah database dibuat ulang).
  Future<void> daftarkanUlang() async {
    final token = _token ?? await _push.ambilToken();
    if (token == null) {
      _statusFcm = 'Token FCM belum tersedia.';
      notifyListeners();
      return;
    }
    _token = token;
    await _daftarkan(token);
    notifyListeners();
  }

  Future<void> muat() async {
    if (_userId.isEmpty) return;
    _loading = true;
    notifyListeners();
    try {
      _pesanan = await _service.daftar(_userId);
      _error = null;
    } catch (e) {
      _error = 'Gagal memuat pesanan.';
    }
    _loading = false;
    notifyListeners();
  }

  Future<bool> buat({required String namaPaket, required int total}) async {
    final ok = await _service.buat(
      userId: _userId,
      namaPaket: namaPaket,
      total: total,
    );
    if (ok) await muat();
    return ok;
  }

  /// Mensimulasikan admin mengubah status. Server mengirim push ke perangkat ini.
  Future<String> ubahStatus(int idPesanan, String status) async {
    final pesan = await _service.ubahStatus(idPesanan: idPesanan, status: status);
    await muat();
    return pesan;
  }
}
