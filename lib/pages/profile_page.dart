import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/bengkel_provider.dart';
import '../services/auth_service.dart';
import 'detail_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BengkelProvider>();
    final favoritList = provider.favoritList;
    final userEmail = AuthService().currentUser?.email ?? 'Pengguna MotoCare';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil & Pengaturan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(userEmail),
            subtitle: const Text('Padang, Sumatera Barat'),
          ),
          const Divider(),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Mode Gelap'),
            subtitle: const Text('Simpan preferensi tampilan aplikasi'),
            value: provider.isDarkMode,
            onChanged: (value) {
              context.read<BengkelProvider>().toggleDarkMode(value);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.favorite, color: Colors.redAccent),
            title: const Text('Bengkel Favorit'),
            trailing: CircleAvatar(
              radius: 14,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Text(
                '${favoritList.length}',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ),
          if (favoritList.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text('Belum ada bengkel favorit yang disimpan.'),
            )
          else
            ...favoritList.map(
              (bengkel) => Dismissible(
                key: ValueKey('fav-${bengkel.id}'),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) {
                  context.read<BengkelProvider>().removeFavorit(bengkel.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${bengkel.nama} dihapus dari favorit'),
                    ),
                  );
                },
                child: Card(
                  child: ListTile(
                    title: Text(bengkel.nama),
                    subtitle: Text(bengkel.kategori),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => DetailPage(bengkel: bengkel),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () async {
              await AuthService().signOut();
              if (context.mounted) {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
            icon: const Icon(Icons.logout),
            label: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}
