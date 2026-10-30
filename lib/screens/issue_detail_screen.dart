import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/issue_provider.dart';
import '../utils/konstanta.dart';
import '../widgets/pembungkus.dart';

class IssueDetailScreen extends StatefulWidget {
  final String issueId;

  const IssueDetailScreen({super.key, required this.issueId});

  @override
  State<IssueDetailScreen> createState() => _IssueDetailScreenState();
}

class _IssueDetailScreenState extends State<IssueDetailScreen> {
  final catatanCtrl = TextEditingController();
  String? statusPilihan;

  @override
  void dispose() {
    catatanCtrl.dispose();
    super.dispose();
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

    final statusTerpilih = statusPilihan ?? issue.status;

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
            if (auth.teknisi) ...[
              const Divider(height: 32),
              const Text('Khusus teknisi',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: daftarStatus.map((s) {
                  return ChoiceChip(
                    label: Text(s),
                    selected: statusTerpilih == s,
                    onSelected: (_) => setState(() => statusPilihan = s),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: catatanCtrl,
                decoration: const InputDecoration(
                  labelText: 'Catatan penanganan',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  await provider.ubahStatus(
                    issue.id,
                    statusTerpilih,
                    catatanCtrl.text.trim(),
                    'Teknisi pusat',
                  );
                  catatanCtrl.clear();
                  messenger.showSnackBar(
                    const SnackBar(content: Text('Status disimpan')),
                  );
                },
                child: const Text('Simpan status'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
