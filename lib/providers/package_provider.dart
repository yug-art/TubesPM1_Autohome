import 'package:flutter/foundation.dart';

import '../models/service_package.dart';
import '../services/package_service.dart';
import '../services/prefs_service.dart';

/// State global paket servis.
/// Semua layar membaca data dari sini, dan semua perubahan (CRUD) lewat sini,
/// sehingga tampilan di setiap layar selalu sinkron.
class PackageProvider extends ChangeNotifier {
  final PackageService _service = PackageService();
  final PrefsService _prefs = PrefsService();

  /// Dipanggil setelah Create / Update / Delete BERHASIL.
  /// Dipakai untuk menyiarkan perubahan ke perangkat lain lewat WebSocket.
  /// [aksi]: 'tambah' | 'ubah' | 'hapus'
  final void Function(String aksi, String namaPaket)? onChanged;

  PackageProvider({this.onChanged});

  List<ServicePackage> _packages = [];
  bool _loading = true;
  bool _dariCache = false; // true jika data berasal dari Shared Preferences
  String? _error;

  List<ServicePackage> get packages => List.unmodifiable(_packages);
  bool get loading => _loading;
  bool get dariCache => _dariCache;
  String? get error => _error;

  /// Read: API dahulu, cadangan dari Shared Preferences bila API gagal.
  Future<void> load({bool showLoader = true}) async {
    if (showLoader) {
      _loading = true;
      _error = null;
      notifyListeners();
    }

    try {
      final data = await _service.getAll();
      await _prefs.simpanCachePaket(data);
      _packages = data;
      _dariCache = false;
      _error = null;
    } catch (e) {
      final cache = await _prefs.ambilCachePaket();
      if (cache != null) {
        _packages = cache;
        _dariCache = true;
        _error = null;
      } else {
        _error = 'Gagal memuat data. Periksa koneksi dan alamat server.';
      }
    }

    _loading = false;
    notifyListeners();
  }

  /// Create. Jika berhasil, perubahan disiarkan lalu daftar dimuat ulang.
  Future<bool> tambah({
    required String name,
    required String description,
    required int price,
    required bool freeAdmin,
  }) async {
    final berhasil = await _service.tambah(
      name: name,
      description: description,
      price: price,
      freeAdmin: freeAdmin,
    );
    if (berhasil) {
      onChanged?.call('tambah', name);
      await load(showLoader: false);
    }
    return berhasil;
  }

  /// Update. Jika berhasil, perubahan disiarkan lalu daftar dimuat ulang.
  Future<bool> ubah({
    required int id,
    required String name,
    required String description,
    required int price,
    required bool freeAdmin,
  }) async {
    final berhasil = await _service.ubah(
      id: id,
      name: name,
      description: description,
      price: price,
      freeAdmin: freeAdmin,
    );
    if (berhasil) {
      onChanged?.call('ubah', name);
      await load(showLoader: false);
    }
    return berhasil;
  }

  /// Delete. [nama] dipakai untuk isi notifikasi di perangkat lain.
  Future<bool> hapus(int id, {String nama = ''}) async {
    final berhasil = await _service.hapus(id);
    if (berhasil) {
      onChanged?.call('hapus', nama);
      await load(showLoader: false);
    }
    return berhasil;
  }
}
