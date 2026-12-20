/// Satu kejadian realtime: seseorang menambah / mengubah / menghapus paket.
class Aktivitas {
  final String senderName;
  final String action; // 'tambah' | 'ubah' | 'hapus'
  final String packageName;
  final String timestamp; // ISO 8601
  final bool dariSaya;

  const Aktivitas({
    required this.senderName,
    required this.action,
    required this.packageName,
    required this.timestamp,
    this.dariSaya = false,
  });

  factory Aktivitas.fromJson(Map<String, dynamic> json, {bool dariSaya = false}) {
    return Aktivitas(
      senderName: (json['senderName'] ?? 'Unknown').toString(),
      action: (json['action'] ?? '').toString(),
      packageName: (json['packageName'] ?? '').toString(),
      timestamp: (json['timestamp'] ?? '').toString(),
      dariSaya: dariSaya,
    );
  }

  /// Judul notifikasi.
  String get judul {
    switch (action) {
      case 'tambah':
        return 'Paket baru ditambahkan';
      case 'ubah':
        return 'Paket diperbarui';
      case 'hapus':
        return 'Paket dihapus';
      default:
        return 'Perubahan paket';
    }
  }

  /// Isi notifikasi / teks di daftar aktivitas.
  String get deskripsi {
    final kata = {
          'tambah': 'menambahkan',
          'ubah': 'mengubah',
          'hapus': 'menghapus',
        }[action] ??
        'mengubah';
    return '$senderName $kata paket "$packageName"';
  }

  /// Jam (HH:mm) dari timestamp, kosong jika tidak valid.
  String get jam {
    final t = DateTime.tryParse(timestamp)?.toLocal();
    if (t == null) return '';
    String dua(int n) => n.toString().padLeft(2, '0');
    return '${dua(t.hour)}:${dua(t.minute)}';
  }
}
