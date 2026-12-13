import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motocare_3019/models/bengkel_model.dart';
import 'package:motocare_3019/pages/home_page.dart';
import 'package:motocare_3019/pages/login_page.dart';
import 'package:motocare_3019/providers/bengkel_provider.dart';
import 'package:motocare_3019/services/api_service.dart';
import 'package:provider/provider.dart';

class _FakeSuccessApiService extends BengkelApiService {
  @override
  Future<List<Bengkel>> fetchBengkel() async {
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
        layanan: ['Ganti Oli Mesin'],
        deskripsi: 'Bengkel terpercaya.',
      ),
    ];
  }
}

class _FakeErrorApiService extends BengkelApiService {
  @override
  Future<List<Bengkel>> fetchBengkel() async {
    throw Exception('Koneksi internet terputus.');
  }
}

void main() {
  testWidgets('LoginPage menampilkan form login dan validasi input kosong', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: LoginPage()),
    );

    expect(find.text('MotoCare 3019'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Kata Sandi'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);

    await tester.tap(find.text('Masuk'));
    await tester.pump();

    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
  });

  testWidgets('HomePage menampilkan daftar bengkel dari fake provider', (
    WidgetTester tester,
  ) async {
    final provider = BengkelProvider(
      apiService: _FakeSuccessApiService(),
      enableLocalDb: false,
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<BengkelProvider>.value(
        value: provider,
        child: const MaterialApp(home: HomePage()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Bengkel Motor Andalas Jaya'), findsOneWidget);
    expect(find.text('Servis Umum'), findsAtLeastNWidgets(1));
  });

  testWidgets('HomePage menampilkan error state dan tombol Coba Lagi', (
    WidgetTester tester,
  ) async {
    final provider = BengkelProvider(
      apiService: _FakeErrorApiService(),
      enableLocalDb: false,
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<BengkelProvider>.value(
        value: provider,
        child: const MaterialApp(home: HomePage()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Koneksi internet terputus.'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);
  });
}
