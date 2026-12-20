/// Model paket servis AutoHome (data berasal dari MySQL lewat API).
class ServicePackage {
  final int id;
  final String name;
  final String description;
  final int price;
  final bool freeAdmin;

  const ServicePackage({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.freeAdmin = false,
  });

  factory ServicePackage.fromJson(Map<String, dynamic> json) {
    final free = json['free_admin'];
    return ServicePackage(
      id: int.parse(json['id_paket'].toString()),
      name: json['nama_paket'].toString(),
      description: json['deskripsi_paket'].toString(),
      price: int.parse(json['harga_paket'].toString()),
      // API mengirim bool; toleran juga untuk 1 / "1"
      freeAdmin: free == true || free.toString() == '1',
    );
  }
}
