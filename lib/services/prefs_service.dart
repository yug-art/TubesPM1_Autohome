import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/service_package.dart';

/// Seluruh akses Shared Preferences dipusatkan di class ini,
/// sehingga UI tidak perlu tahu nama key maupun cara penyimpanannya.
///
/// Data yang disimpan:
/// 1. Nama pengguna          -> String
/// 2. Cache daftar paket     -> String (JSON)
/// 3. Gejala diagnosa terakhir -> List<String> (indeks gejala)
class PrefsService {
  static const String namaDefault = 'Budi';

  static const String _kNama = 'nama_pengguna';
  static const String _kCachePaket = 'cache_paket';
  static const String _kGejala = 'gejala_terakhir';
  static const String _kUserId = 'user_id_perangkat';
  static const String _kFcmToken = 'fcm_token_terdaftar';

  /// Profil lanjutan yang bisa diedit di halaman Pengaturan.
  static const String _kTelepon = 'telepon_pengguna';
  static const String _kAlamat = 'alamat_pengguna';

  // ---------------------------------------------------------------
  // 1. Nama pengguna (String)
  // ---------------------------------------------------------------

  Future<void> simpanNama(String nama) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kNama, nama);
  }

  /// Mengembalikan nama tersimpan, atau [namaDefault] jika belum ada.
  Future<String> ambilNama() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kNama) ?? namaDefault;
  }

  Future<void> hapusNama() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kNama);
  }

  // ---------------------------------------------------------------
  // 2. Cache daftar paket (JSON String)
  //    Ditulis hanya saat request API berhasil, dibaca hanya saat gagal.
  // ---------------------------------------------------------------

  Future<void> simpanCachePaket(List<ServicePackage> daftar) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = jsonEncode(
        daftar
            .map((p) => {
                  'id_paket': p.id,
                  'nama_paket': p.name,
                  'deskripsi_paket': p.description,
                  'harga_paket': p.price,
                  'free_admin': p.freeAdmin,
                })
            .toList(),
      );
      await prefs.setString(_kCachePaket, json);
    } catch (e) {
      debugPrint('Gagal menyimpan cache paket: $e');
    }
  }

  /// null jika belum ada cache atau cache rusak.
  Future<List<ServicePackage>?> ambilCachePaket() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getString(_kCachePaket);
      if (json == null) return null;
      final List data = jsonDecode(json);
      return data.map((e) => ServicePackage.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Gagal membaca cache paket: $e');
      return null;
    }
  }

  // ---------------------------------------------------------------
  // 3. Gejala diagnosa terakhir (List<String>)
  // ---------------------------------------------------------------

  Future<void> simpanGejala(Set<int> indeks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _kGejala,
      indeks.map((i) => i.toString()).toList(),
    );
  }

  Future<Set<int>> ambilGejala() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_kGejala) ?? [];
    return list.map(int.tryParse).whereType<int>().toSet();
  }

  Future<void> hapusGejala() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kGejala);
  }

  // ---------------------------------------------------------------
  // 4. ID pengguna perangkat (String) - identitas untuk pesanan & FCM
  //    Dibuat sekali, lalu dipakai terus (tidak berubah antar sesi).
  // ---------------------------------------------------------------

  Future<String> ambilUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final ada = prefs.getString(_kUserId);
    if (ada != null && ada.isNotEmpty) return ada;

    final baru =
        'user_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9999)}';
    await prefs.setString(_kUserId, baru);
    return baru;
  }

  // ---------------------------------------------------------------
  // 5. Token FCM terakhir yang sudah didaftarkan ke server (String)
  //    Dipakai agar token tidak dikirim ulang bila tidak berubah.
  // ---------------------------------------------------------------

  Future<void> simpanFcmToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kFcmToken, token);
  }

  Future<String?> ambilFcmToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kFcmToken);
  }

  Future<void> hapusFcmToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kFcmToken);
  }

  // ---------------------------------------------------------------
  // 6. Profil lanjutan: nomor telepon & alamat (Pengaturan)
  // ---------------------------------------------------------------

  Future<void> simpanTelepon(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kTelepon, value.trim());
  }

  Future<String> ambilTelepon() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kTelepon) ?? '';
  }

  Future<void> simpanAlamat(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAlamat, value.trim());
  }

  Future<String> ambilAlamat() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kAlamat) ?? '';
  }

  Future<void> hapusProfilLanjutan() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kTelepon);
    await prefs.remove(_kAlamat);
  }
}
