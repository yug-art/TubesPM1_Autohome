import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

typedef PackageEventHandler = void Function(Map<String, dynamic> data);
typedef HistoryHandler = void Function(List<Map<String, dynamic>> data);

/// Koneksi Socket.IO ke server realtime (singleton).
///
/// Event:
/// - kirim   `package:send`      -> server meneruskan ke SEMUA client lain
/// - terima  `package:received`  -> perubahan paket dari perangkat lain
/// - terima  `activity:history`  -> riwayat aktivitas saat baru terhubung
class SocketService {
  SocketService._internal();
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;

  io.Socket? _socket;

  PackageEventHandler? _onPackageChanged;
  HistoryHandler? _onHistory;
  VoidCallback? _onConnected;
  VoidCallback? _onDisconnected;

  bool get isConnected => _socket?.connected ?? false;

  void connect({
    required String serverUrl,
    required PackageEventHandler onPackageChanged,
    HistoryHandler? onHistory,
    VoidCallback? onConnected,
    VoidCallback? onDisconnected,
  }) {
    _onPackageChanged = onPackageChanged;
    _onHistory = onHistory;
    _onConnected = onConnected;
    _onDisconnected = onDisconnected;

    // Sudah terhubung: tidak perlu membuat koneksi baru,
    // cukup beri tahu UI bahwa koneksi aktif.
    if (_socket != null && _socket!.connected) {
      _onConnected?.call();
      return;
    }

    // Socket ada tetapi tidak terhubung (state nyangkut): bersihkan dulu.
    _disposeSocket();

    _socket = io.io(
      serverUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .enableReconnection()
          .setReconnectionAttempts(100)
          .setReconnectionDelay(1000)
          .build(),
    );

    _bindListeners();
    _socket!.connect();
  }

  void _bindListeners() {
    final s = _socket;
    if (s == null) return;

    s.onConnect((_) {
      log('Socket connected: ${s.id}');
      _onConnected?.call();
    });

    s.onDisconnect((_) {
      log('Socket disconnected');
      _onDisconnected?.call();
    });

    s.onConnectError((data) {
      log('Connect error: $data');
      // dianggap terputus agar indikator di UI tidak "nyangkut hijau"
      _onDisconnected?.call();
    });

    s.onError((data) => log('Socket error: $data'));

    s.on('package:received', (data) {
      if (data is Map) {
        _onPackageChanged?.call(Map<String, dynamic>.from(data));
      }
    });

    s.on('activity:history', (data) {
      if (data is List) {
        _onHistory?.call(
          data
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList(),
        );
      }
    });
  }

  /// Mengirim perubahan paket ke server. Mengembalikan false bila belum terhubung.
  bool sendChange({
    required String senderName,
    required String action,
    required String packageName,
  }) {
    final s = _socket;
    if (s == null || !s.connected) {
      log('sendChange diabaikan: socket belum terhubung');
      return false;
    }

    s.emit('package:send', {
      'senderName': senderName,
      'action': action,
      'packageName': packageName,
      'timestamp': DateTime.now().toIso8601String(),
    });
    return true;
  }

  void disconnect() => _disposeSocket();

  void _disposeSocket() {
    final s = _socket;
    if (s == null) return;
    try {
      s.disconnect();
      s.dispose();
    } catch (e) {
      log('disconnect error: $e');
    } finally {
      _socket = null;
    }
  }
}
