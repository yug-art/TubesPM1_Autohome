import 'package:flutter/foundation.dart';

import '../config/api_config.dart';
import '../models/aktivitas.dart';
import '../services/notification_service.dart';
import '../services/socket_service.dart';

/// State global koneksi realtime (WebSocket / Socket.IO) - materi 15.
///
/// Alur:
/// 1. CRUD paket berhasil -> [kirimPerubahan] mengirim event ke server.
/// 2. Server meneruskan ke semua perangkat LAIN (pengirim dikecualikan).
/// 3. Perangkat penerima: tampil notifikasi lokal + daftar paket dimuat ulang.
class RealtimeProvider extends ChangeNotifier {
  /// Nama pengguna saat ini (diambil saat mengirim, bukan saat dibuat).
  final String Function() namaPengguna;

  /// Dipanggil saat ada perubahan dari perangkat lain (mis. memuat ulang paket).
  final VoidCallback? onRemoteChange;

  RealtimeProvider({required this.namaPengguna, this.onRemoteChange});

  final SocketService _socket = SocketService();
  final NotificationService _notif = NotificationService();

  bool _connected = false;
  final List<Aktivitas> _aktivitas = []; // terbaru di indeks 0

  bool get connected => _connected;
  List<Aktivitas> get aktivitas => List.unmodifiable(_aktivitas);

  void connect() {
    _socket.connect(
      serverUrl: ApiConfig.realtimeUrl,
      onPackageChanged: _onRemote,
      onHistory: _onHistory,
      onConnected: () {
        _connected = true;
        notifyListeners();
      },
      onDisconnected: () {
        _connected = false;
        notifyListeners();
      },
    );
  }

  /// Riwayat dari server (urut lama -> baru), ditampilkan terbaru di atas.
  /// Tidak memunculkan notifikasi karena bukan kejadian baru.
  void _onHistory(List<Map<String, dynamic>> data) {
    _aktivitas
      ..clear()
      ..addAll(data.reversed.map((e) => Aktivitas.fromJson(e)));
    notifyListeners();
  }

  Future<void> _onRemote(Map<String, dynamic> data) async {
    final a = Aktivitas.fromJson(data);
    _aktivitas.insert(0, a);
    notifyListeners();

    await _notif.show(title: a.judul, body: a.deskripsi);
    onRemoteChange?.call();
  }

  /// Menyiarkan perubahan ke perangkat lain. Perangkat ini TIDAK menerima
  /// notifikasi dari pesannya sendiri (broadcast di server mengecualikan pengirim).
  void kirimPerubahan(String aksi, String namaPaket) {
    final nama = namaPengguna();
    final terkirim = _socket.sendChange(
      senderName: nama,
      action: aksi,
      packageName: namaPaket,
    );
    if (!terkirim) return;

    _aktivitas.insert(
      0,
      Aktivitas(
        senderName: nama,
        action: aksi,
        packageName: namaPaket,
        timestamp: DateTime.now().toIso8601String(),
        dariSaya: true,
      ),
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _socket.disconnect();
    super.dispose();
  }
}
