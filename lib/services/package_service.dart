import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/service_package.dart';

/// Semua komunikasi dengan API ada di sini; UI tidak perlu tahu URL/HTTP.
class PackageService {
  /// Ambil semua paket. Melempar exception jika gagal.
  Future<List<ServicePackage>> getAll() async {
    final respon = await http
        .get(Uri.parse(ApiConfig.read))
        .timeout(ApiConfig.timeout);

    if (respon.statusCode != 200) {
      throw Exception('Status ${respon.statusCode}');
    }
    final List data = jsonDecode(respon.body);
    return data.map((e) => ServicePackage.fromJson(e)).toList();
  }

  Future<bool> tambah({
    required String name,
    required String description,
    required int price,
    required bool freeAdmin,
  }) {
    return _post(ApiConfig.create, {
      'nama_paket': name,
      'deskripsi_paket': description,
      'harga_paket': price.toString(),
      'free_admin': freeAdmin ? '1' : '0',
    });
  }

  Future<bool> ubah({
    required int id,
    required String name,
    required String description,
    required int price,
    required bool freeAdmin,
  }) {
    return _post(ApiConfig.edit, {
      'id_paket': id.toString(),
      'nama_paket': name,
      'deskripsi_paket': description,
      'harga_paket': price.toString(),
      'free_admin': freeAdmin ? '1' : '0',
    });
  }

  Future<bool> hapus(int id) {
    return _post(ApiConfig.delete, {'id_paket': id.toString()});
  }

  /// true hanya jika server menjawab success == true.
  Future<bool> _post(String url, Map<String, String> body) async {
    try {
      final respon = await http
          .post(Uri.parse(url), body: body)
          .timeout(ApiConfig.timeout);
      if (respon.statusCode == 200) {
        return jsonDecode(respon.body)['success'] == true;
      }
      return false;
    } catch (e) {
      debugPrint('Terjadi kesalahan: $e');
      return false;
    }
  }
}
