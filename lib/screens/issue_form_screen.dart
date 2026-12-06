import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/issue_provider.dart';
import '../utils/konstanta.dart';
import '../widgets/pembungkus.dart';

class IssueFormScreen extends StatefulWidget {
  const IssueFormScreen({super.key});

  @override
  State<IssueFormScreen> createState() => _IssueFormScreenState();
}

class _IssueFormScreenState extends State<IssueFormScreen> {
  final namaCtrl = TextEditingController();
  final judulCtrl = TextEditingController();
  final deskripsiCtrl = TextEditingController();
  String kategori = daftarKategori.first;
  String prioritas = 'Sedang';

  @override
  void dispose() {
    namaCtrl.dispose();
    judulCtrl.dispose();
    deskripsiCtrl.dispose();
    super.dispose();
  }

  Future<void> simpan() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final provider = context.read<IssueProvider>();
    final profil = context.read<AuthProvider>().profil;

    if (profil == null || profil.branchId == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Akunmu belum punya cabang. Hubungi admin.')),
      );
      return;
    }
    if (namaCtrl.text.trim().isEmpty || judulCtrl.text.trim().isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Nama pelapor dan judul wajib diisi')),
      );
      return;
    }

    final pesan = await provider.tambahLaporan(
      judul: judulCtrl.text.trim(),
      deskripsi: deskripsiCtrl.text.trim(),
      kategori: kategori,
      prioritas: prioritas,
      namaPelapor: namaCtrl.text.trim(),
      branchId: profil.branchId!,
      reporterId: profil.id,
    );

    navigator.pop();
    messenger.showSnackBar(SnackBar(content: Text(pesan)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Laporan')),
      body: Pembungkus(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: namaCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama pelapor',
                hintText: 'Budi (shift pagi)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: judulCtrl,
              decoration: const InputDecoration(
                labelText: 'Judul',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: deskripsiCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Deskripsi',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Kategori', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: daftarKategori.map((k) {
                return ChoiceChip(
                  label: Text(k),
                  selected: kategori == k,
                  onSelected: (_) => setState(() => kategori = k),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text('Prioritas', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: daftarPrioritas.map((p) {
                return ChoiceChip(
                  label: Text(p),
                  selected: prioritas == p,
                  onSelected: (_) => setState(() => prioritas = p),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text('Foto bukti', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              height: 90,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.camera_alt_outlined),
                    SizedBox(height: 4),
                    Text('Kamera menyusul di tahap berikutnya'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Lokasi', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('GPS otomatis menyusul di tahap berikutnya'),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: simpan,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Simpan laporan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
