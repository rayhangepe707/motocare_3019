import 'package:flutter_test/flutter_test.dart';
import 'package:motocare_3019/models/bengkel_model.dart';
import 'package:motocare_3019/providers/bengkel_provider.dart';
import 'package:motocare_3019/services/api_service.dart';

class FakeBengkelApiService extends BengkelApiService {
  final bool shouldFail;

  FakeBengkelApiService({this.shouldFail = false});

  @override
  Future<List<Bengkel>> fetchBengkel() async {
    if (shouldFail) {
      throw Exception('Tidak dapat terhubung ke server.');
    }
    return const [
      Bengkel(
        id: '1',
        nama: 'Bengkel Motor Andalas Jaya',
        kategori: 'Servis Umum',
        alamat: 'Jl. Dr. Moh. Hatta No. 45, Padang',
        jamBuka: '08:00 - 17:30 WIB',
        rating: 4.8,
        estimasiHarga: 'Rp 35.000 - Rp 150.000',
        imageUrl: '',
        layanan: ['Ganti Oli Mesin', 'Tune Up'],
        deskripsi: 'Bengkel terpercaya dekat Unand.',
      ),
      Bengkel(
        id: '2',
        nama: 'Minang Matic Specialist',
        kategori: 'Spesialis Matic',
        alamat: 'Jl. Prof. Dr. Hamka No. 112, Padang',
        jamBuka: '09:00 - 18:00 WIB',
        rating: 4.7,
        estimasiHarga: 'Rp 40.000 - Rp 200.000',
        imageUrl: '',
        layanan: ['Servis CVT'],
        deskripsi: 'Spesialis motor matic.',
      ),
    ];
  }
}

void main() {
  group('Bengkel Model & Provider Unit Tests', () {
    test('Bengkel.fromJson memetakan JSON dengan benar', () {
      final json = {
        'id': '10',
        'nama': 'Bengkel Test Padang',
        'kategori': 'Motor Sport',
        'alamat': 'Jl. Khatib Sulaiman, Padang',
        'jam_buka': '08:00 - 17:00',
        'rating': 4.9,
        'estimasi_harga': 'Rp 50.000',
        'image_url': 'https://example.com/foto.jpg',
        'layanan': ['Tune Up', 'Ganti Oli'],
        'deskripsi': 'Deskripsi test',
      };

      final bengkel = Bengkel.fromJson(json);

      expect(bengkel.id, '10');
      expect(bengkel.nama, 'Bengkel Test Padang');
      expect(bengkel.kategori, 'Motor Sport');
      expect(bengkel.rating, 4.9);
      expect(bengkel.layanan, ['Tune Up', 'Ganti Oli']);
      expect(Bengkel.fromMap(bengkel.toMap()).nama, 'Bengkel Test Padang');
    });

    test('BengkelProvider memuat data dan memfilter dengan fake service', () async {
      final provider = BengkelProvider(
        apiService: FakeBengkelApiService(),
        enableLocalDb: false,
      );

      await provider.fetchBengkel();

      expect(provider.isLoading, false);
      expect(provider.errorMessage, isNull);
      expect(provider.bengkelList.length, 2);

      provider.setSearchQuery('Andalas');
      expect(provider.filteredList.length, 1);
      expect(provider.filteredList.first.id, '1');
    });

    test('BengkelProvider menangani error saat fetch gagal', () async {
      final provider = BengkelProvider(
        apiService: FakeBengkelApiService(shouldFail: true),
        enableLocalDb: false,
      );

      await provider.fetchBengkel();

      expect(provider.isLoading, false);
      expect(provider.bengkelList, isEmpty);
      expect(provider.errorMessage, contains('Tidak dapat terhubung ke server.'));
    });
  });
}
