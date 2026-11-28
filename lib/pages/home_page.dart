import 'package:flutter/material.dart';

import '../models/bengkel_model.dart';
import 'detail_page.dart';
import 'profile_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    const sampleBengkel = Bengkel(
      id: '1',
      nama: 'Bengkel Motor Andalas Jaya',
      kategori: 'Servis Umum',
      alamat: 'Jl. Dr. Moh. Hatta No. 45, Pasar Ambacang, Padang',
      jamBuka: '08:00 - 17:30 WIB',
      rating: 4.8,
      estimasiHarga: 'Rp 35.000 - Rp 150.000',
      imageUrl: '',
      layanan: ['Ganti Oli Mesin', 'Servis Ringan & Tune Up'],
      deskripsi:
          'Bengkel motor terpercaya dekat kawasan Universitas Andalas.',
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('MotoCare 3019'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profil & Pengaturan',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfilePage()),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.build_circle, size: 40),
              title: Text(sampleBengkel.nama),
              subtitle: Text(sampleBengkel.kategori),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DetailPage(bengkel: sampleBengkel),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
