import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../widgets/pembungkus.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: Pembungkus(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Center(
              child: CircleAvatar(radius: 36, child: Icon(Icons.person, size: 36)),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                auth.namaCabang,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            Center(child: Text(auth.namaPeran)),
            const SizedBox(height: 20),
            Card(
              child: ListTile(
                title: const Text('Email'),
                subtitle: Text(auth.email),
              ),
            ),
            const Card(
              child: ListTile(
                title: Text('Sinkronisasi'),
                subtitle: Text('Menyusul di tahap berikutnya (G2)'),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => context.read<AuthProvider>().keluar(),
              child: const Text('Keluar'),
            ),
          ],
        ),
      ),
    );
  }
}
