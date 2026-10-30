import 'package:flutter_test/flutter_test.dart';

import 'package:branchops/providers/issue_provider.dart';
import 'package:branchops/repositories/issue_repository.dart';

void main() {
  test('laporan baru muncul di daftar', () async {
    final provider = IssueProvider(IssueRepositoryMemori());
    await provider.muat();
    final jumlahAwal = provider.issues.length;

    await provider.tambahLaporan(
      judul: 'Lampu mati',
      deskripsi: 'Lampu gudang mati',
      kategori: 'Fasilitas',
      prioritas: 'Rendah',
      namaPelapor: 'Budi',
    );

    expect(provider.issues.length, jumlahAwal + 1);
    expect(provider.issues.last.judul, 'Lampu mati');
  });

  test('urutan teknisi menaruh prioritas kritis paling atas', () async {
    final provider = IssueProvider(IssueRepositoryMemori());
    await provider.muat();

    expect(provider.urutKritisDulu.first.prioritas, 'Kritis');
  });

  test('ubah status menambah riwayat', () async {
    final provider = IssueProvider(IssueRepositoryMemori());
    await provider.muat();
    final awal = provider.cari('dummy-1')!.riwayat.length;

    await provider.ubahStatus(
        'dummy-1', 'Diproses', 'Menuju lokasi', 'Teknisi pusat');

    expect(provider.cari('dummy-1')!.status, 'Diproses');
    expect(provider.cari('dummy-1')!.riwayat.length, awal + 1);
  });
}
