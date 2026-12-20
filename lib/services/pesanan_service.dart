import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/pesanan.dart';

/// Komunikasi ke API PHP untuk pesanan dan pendaftaran token FCM.
/// Berbeda dengan CRUD paket (form-urlencoded), endpoint ini memakai JSON
/// seperti pada materi 16.
class PesananService {
  /// Menyimpan / memperbarui token FCM perangkat di tabel `fcm_tokens`.
  Future<bool> daftarkanToken({
    required String userId,
    required String fcmToken,
  }) async {
    final hasil = await _postJson(ApiConfig.registerToken, {
      'user_id': userId,
      'fcm_token': fcmToken,
    });
    return hasil['success'] == true;
  }

  /// Membuat pesanan baru (status awal: menunggu).
  Future<bool> buat({
    required String userId,
    required String namaPaket,
    required int total,
  }) async {
    final hasil = await _postJson(ApiConfig.pesananCreate, {
      'user_id': userId,
      'nama_paket': namaPaket,
      'total': total,
    });
    return hasil['success'] == true;
  }

  /// Daftar pesanan milik [userId], terbaru di atas. Melempar exception jika gagal.
  Future<List<Pesanan>> daftar(String userId) async {
    final uri = Uri.parse(ApiConfig.pesananRead)
        .replace(queryParameters: {'user_id': userId});
    final respon = await http.get(uri).timeout(ApiConfig.timeout);

    if (respon.statusCode != 200) {
      throw Exception('Status ${respon.statusCode}');
    }
    final List data = jsonDecode(respon.body);
    return data.map((e) => Pesanan.fromJson(e)).toList();
  }

  /// Mengubah status pesanan. Server sekaligus mengirim push FCM ke pemilik pesanan.
  /// Mengembalikan pesan dari server (atau pesan kesalahan).
  Future<String> ubahStatus({required int idPesanan, required String status}) async {
    final hasil = await _postJson(ApiConfig.pesananUpdateStatus, {
      'id_pesanan': idPesanan,
      'status': status,
    });
    return (hasil['message'] ?? hasil['error'] ?? 'Tidak ada respons').toString();
  }

  Future<Map<String, dynamic>> _postJson(
      String url, Map<String, dynamic> body) async {
    try {
      final respon = await http
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(ApiConfig.timeout);
      return jsonDecode(respon.body) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('Error POST $url: $e');
      return {'success': false, 'error': 'Gagal terhubung ke server'};
    }
  }
}
