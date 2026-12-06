import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/issue_provider.dart';
import '../utils/konstanta.dart';
import '../utils/tampilkan_error.dart';
import '../widgets/issue_card.dart';
import '../widgets/pembungkus.dart';
import '../widgets/status_koneksi.dart';
import 'issue_form_screen.dart';

class IssueListScreen extends StatefulWidget {
  const IssueListScreen({super.key});

  @override
  State<IssueListScreen> createState() => _IssueListScreenState();
}

class _IssueListScreenState extends State<IssueListScreen> {
  String filterStatus = 'Semua';

  Future<void> _segarkan() async {
    try {
      await context.read<IssueProvider>().sinkronkan();
    } catch (e) {
      if (mounted) tampilkanError(context, e);
    }
  }

  Widget kotakRingkasan(String label, int angka) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Text('$angka', style: Theme.of(context).textTheme.headlineSmall),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<IssueProvider>();
    final auth = context.watch<AuthProvider>();

    var daftar = auth.teknisi ? provider.urutKritisDulu : provider.urutTerbaru;
    if (filterStatus != 'Semua') {
      daftar = daftar.where((i) => i.status == filterStatus).toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(child: StatusKoneksi()),
          ),
        ],
      ),
      floatingActionButton: auth.pelapor
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const IssueFormScreen()),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
      body: Pembungkus(
        child: RefreshIndicator(
          onRefresh: _segarkan,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              if (provider.sedangSinkron) const LinearProgressIndicator(),
              Row(
                children: [
                  kotakRingkasan('Baru', provider.jumlah('Baru')),
                  kotakRingkasan('Diproses', provider.jumlah('Diproses')),
                  kotakRingkasan('Selesai', provider.jumlah('Selesai')),
                ],
              ),
              const SizedBox(height: 8),
              if (auth.teknisi && provider.jumlahKritisAktif > 0)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(width: 2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '!  ${provider.jumlahKritisAktif} tiket kritis butuh penanganan',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              Wrap(
                spacing: 8,
                children: ['Semua', ...daftarStatus].map((s) {
                  return ChoiceChip(
                    label: Text(s),
                    selected: filterStatus == s,
                    onSelected: (_) => setState(() => filterStatus = s),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              if (daftar.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('Belum ada laporan')),
                )
              else
                ...daftar.map((i) => IssueCard(issue: i)),
            ],
          ),
        ),
      ),
    );
  }
}
