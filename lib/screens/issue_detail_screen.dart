import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/issue.dart';
import '../providers/auth_provider.dart';
import '../providers/issue_provider.dart';
import '../utils/konstanta.dart';
import '../utils/tampilkan_error.dart';
import '../widgets/pembungkus.dart';

class IssueDetailScreen extends StatefulWidget {
  final String issueId;

  const IssueDetailScreen({super.key, required this.issueId});

  @override
  State<IssueDetailScreen> createState() => _IssueDetailScreenState();
}

class _IssueDetailScreenState extends State<IssueDetailScreen> {
  final catatanCtrl = TextEditingController();
  bool sedangProses = false;

  @override
  void dispose() {
    catatanCtrl.dispose();
    super.dispose();
  }

  Future<void> ubahStatus(Issue issue, String statusBaru) async {
    setState(() => sedangProses = true);
    try {
      await context
          .read<IssueProvider>()
          .ubahStatus(issue.id, statusBaru, catatanCtrl.text.trim());
      catatanCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Status diperbarui')),
        );
      }
    } catch (e) {
      if (mounted) tampilkanError(context, e);
    } finally {
      if (mounted) setState(() => sedangProses = false);
    }
  }

  Future<void> batalkan(Issue issue) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Batalkan laporan?'),
          content: const Text('Laporan ini akan dihapus dan tidak bisa dikembalikan.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Tidak'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Batalkan'),
            ),
          ],
        );
      },
    );
    if (yakin != true || !mounted) return;

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final provider = context.read<IssueProvider>();

    setState(() => sedangProses = true);
    try {
      await provider.hapusLaporan(issue);
      navigator.pop();
      messenger.showSnackBar(const SnackBar(content: Text('Laporan dibatalkan')));
    } catch (e) {
      if (mounted) {
        setState(() => sedangProses = false);
        tampilkanError(context, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<IssueProvider>();
    final auth = context.watch<AuthProvider>();
    final issue = provider.cari(widget.issueId);

    if (issue == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Laporan')),
        body: const Center(child: Text('Laporan tidak ditemukan')),
      );
    }

    final berikutnya = statusBerikutnya(issue.status);

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Laporan')),
      body: Pembungkus(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              height: 140,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                border: Border.all(color: Colors.grey),
              ),
              child: const Center(child: Text('Foto bukti')),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    issue.judul,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                Chip(label: Text(issue.prioritas)),
              ],
            ),
            const SizedBox(height: 4),
            Text('${issue.kategori}  -  Status: ${issue.status}'),
            Text('Pelapor: ${issue.namaPelapor}'),
            Text('Dibuat: ${formatWaktu(issue.dibuat)}'),
            if (issue.syncStatus == 'pending')
              const Text('Belum terkirim ke server'),
            const SizedBox(height: 8),
            Text(issue.deskripsi.isEmpty ? '-' : issue.deskripsi),
            const SizedBox(height: 8),
            const Text('Lokasi: GPS menyusul di tahap berikutnya'),
            const SizedBox(height: 20),
            const Text('Timeline',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...issue.riwayat.map((e) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 4, right: 12),
                      child: Icon(Icons.circle, size: 12),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.status,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          Text(
                              '${formatWaktu(e.waktu)}  -  ${e.catatan}  -  ${e.oleh}'),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
            if (auth.teknisi && berikutnya != null) ...[
              const Divider(height: 32),
              const Text('Khusus teknisi',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: catatanCtrl,
                decoration: const InputDecoration(
                  labelText: 'Catatan penanganan (opsional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: sedangProses ? null : () => ubahStatus(issue, berikutnya),
                child: Text(sedangProses ? 'Memproses...' : 'Ubah status ke $berikutnya'),
              ),
              const SizedBox(height: 4),
              const Text(
                'Ubah status butuh koneksi internet.',
                style: TextStyle(color: Colors.black54),
              ),
            ],
            if (auth.pelapor && issue.status == 'Baru') ...[
              const Divider(height: 32),
              OutlinedButton(
                onPressed: sedangProses ? null : () => batalkan(issue),
                child: const Text('Batalkan laporan'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
