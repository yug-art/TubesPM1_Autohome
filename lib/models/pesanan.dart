/// Pesanan montir panggilan (tabel `tb_pesanan`).
class Pesanan {
  final int id;
  final String namaPaket;
  final int total;
  final String status;
  final String createdAt;

  const Pesanan({
    required this.id,
    required this.namaPaket,
    required this.total,
    required this.status,
    required this.createdAt,
  });

  /// Urutan status yang dipakai server (harus sama dengan ENUM di MySQL).
  static const List<String> semuaStatus = [
    'menunggu',
    'diproses',
    'dalam_perjalanan',
    'selesai',
  ];

  static const Map<String, String> _label = {
    'menunggu': 'Menunggu',
    'diproses': 'Diproses',
    'dalam_perjalanan': 'Montir Dalam Perjalanan',
    'selesai': 'Selesai',
  };

  static String labelStatus(String status) => _label[status] ?? status;

  String get statusLabel => labelStatus(status);

  factory Pesanan.fromJson(Map<String, dynamic> json) {
    return Pesanan(
      id: int.parse(json['id_pesanan'].toString()),
      namaPaket: json['nama_paket'].toString(),
      total: int.parse(json['total'].toString()),
      status: json['status'].toString(),
      createdAt: json['created_at'].toString(),
    );
  }
}
