import 'dart:convert';

class Bengkel {
  final String id;
  final String nama;
  final String kategori;
  final String alamat;
  final String jamBuka;
  final double rating;
  final String estimasiHarga;
  final String imageUrl;
  final List<String> layanan;
  final String deskripsi;

  const Bengkel({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.alamat,
    required this.jamBuka,
    required this.rating,
    required this.estimasiHarga,
    required this.imageUrl,
    required this.layanan,
    required this.deskripsi,
  });

  factory Bengkel.fromJson(Map<String, dynamic> json) {
    final rawLayanan = json['layanan'];
    List<String> parsedLayanan = [];
    if (rawLayanan is List) {
      parsedLayanan = rawLayanan.map((e) => e.toString()).toList();
    } else if (rawLayanan is String && rawLayanan.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawLayanan);
        if (decoded is List) {
          parsedLayanan = decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {
        parsedLayanan = rawLayanan.split(',').map((e) => e.trim()).toList();
      }
    }

    return Bengkel(
      id: (json['id'] ?? '').toString(),
      nama: (json['nama'] ?? 'Bengkel Tanpa Nama').toString(),
      kategori: (json['kategori'] ?? 'Servis Umum').toString(),
      alamat: (json['alamat'] ?? '-').toString(),
      jamBuka: (json['jam_buka'] ?? '-').toString(),
      rating: (json['rating'] is num)
          ? (json['rating'] as num).toDouble()
          : double.tryParse((json['rating'] ?? '0').toString()) ?? 0.0,
      estimasiHarga: (json['estimasi_harga'] ?? '-').toString(),
      imageUrl: (json['image_url'] ?? '').toString(),
      layanan: parsedLayanan,
      deskripsi: (json['deskripsi'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'kategori': kategori,
      'alamat': alamat,
      'jam_buka': jamBuka,
      'rating': rating,
      'estimasi_harga': estimasiHarga,
      'image_url': imageUrl,
      'layanan': jsonEncode(layanan),
      'deskripsi': deskripsi,
    };
  }

  factory Bengkel.fromMap(Map<String, dynamic> map) {
    return Bengkel.fromJson(map);
  }
}
