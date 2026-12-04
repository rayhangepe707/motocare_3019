import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/bengkel_model.dart';
import '../providers/bengkel_provider.dart';

class DetailPage extends StatefulWidget {
  final Bengkel bengkel;

  const DetailPage({super.key, required this.bengkel});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  bool _showLayanan = true;

  @override
  Widget build(BuildContext context) {
    final bengkel = widget.bengkel;
    final isFavorit = context.watch<BengkelProvider>().isFavorit(bengkel.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(bengkel.nama),
        actions: [
          IconButton(
            icon: Icon(
              isFavorit ? Icons.favorite : Icons.favorite_border,
              color: isFavorit ? Colors.redAccent : Colors.white,
            ),
            tooltip: isFavorit ? 'Hapus dari Favorit' : 'Simpan ke Favorit',
            onPressed: () {
              context.read<BengkelProvider>().toggleFavorit(bengkel);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isFavorit
                        ? '${bengkel.nama} dihapus dari favorit'
                        : '${bengkel.nama} disimpan ke favorit',
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'bengkel-image-${bengkel.id}',
              child: SizedBox(
                height: 220,
                width: double.infinity,
                child: Image.network(
                  bengkel.imageUrl,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(child: CircularProgressIndicator());
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[200],
                      child: const Center(
                        child: Icon(
                          Icons.two_wheeler,
                          size: 64,
                          color: Colors.grey,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Chip(
                        label: Text(bengkel.kategori),
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: 0.12),
                      ),
                      const Spacer(),
                      const Icon(Icons.star, color: Colors.amber, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        bengkel.rating.toStringAsFixed(1),
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    bengkel.nama,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(
                    icon: Icons.location_on_outlined,
                    text: bengkel.alamat,
                  ),
                  const SizedBox(height: 6),
                  _InfoRow(
                    icon: Icons.access_time,
                    text: 'Jam Buka: ${bengkel.jamBuka}',
                  ),
                  const SizedBox(height: 6),
                  _InfoRow(
                    icon: Icons.payments_outlined,
                    text: 'Estimasi Harga: ${bengkel.estimasiHarga}',
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Tentang Bengkel',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(bengkel.deskripsi),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: () {
                      setState(() {
                        _showLayanan = !_showLayanan;
                      });
                    },
                    child: Row(
                      children: [
                        Text(
                          'Daftar Layanan (${bengkel.layanan.length})',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const Spacer(),
                        Icon(
                          _showLayanan
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  AnimatedCrossFade(
                    firstChild: Column(
                      children: bengkel.layanan
                          .map(
                            (layanan) => ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(
                                Icons.check_circle_outline,
                                size: 20,
                              ),
                              title: Text(layanan),
                            ),
                          )
                          .toList(),
                    ),
                    secondChild: const SizedBox.shrink(),
                    crossFadeState: _showLayanan
                        ? CrossFadeState.showFirst
                        : CrossFadeState.showSecond,
                    duration: const Duration(milliseconds: 250),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.read<BengkelProvider>().toggleFavorit(bengkel);
                      },
                      icon: Icon(
                        isFavorit ? Icons.favorite : Icons.favorite_border,
                      ),
                      label: Text(
                        isFavorit
                            ? 'Tersimpan di Favorit'
                            : 'Simpan ke Bengkel Favorit',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    );
  }
}
