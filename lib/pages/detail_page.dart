import 'package:flutter/material.dart';

import '../models/bengkel_model.dart';

class DetailPage extends StatelessWidget {
  final Bengkel bengkel;

  const DetailPage({super.key, required this.bengkel});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(bengkel.nama),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              bengkel.nama,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text('${bengkel.kategori} • Rating ${bengkel.rating}'),
            const SizedBox(height: 12),
            Text('Alamat: ${bengkel.alamat}'),
            const SizedBox(height: 6),
            Text('Jam Buka: ${bengkel.jamBuka}'),
            const SizedBox(height: 6),
            Text('Estimasi Harga: ${bengkel.estimasiHarga}'),
            const SizedBox(height: 16),
            Text(bengkel.deskripsi),
          ],
        ),
      ),
    );
  }
}
