import 'package:flutter_test/flutter_test.dart';

import 'package:branchops/providers/issue_provider.dart';
import 'package:branchops/repositories/issue_repository.dart';

IssueProvider buatProvider() {
  return IssueProvider(IssueRepositoryMemori());
}

void main() {
  test('laporan baru muncul di daftar dengan status pending', () async {
    final provider = buatProvider();
    await provider.muat();
    final jumlahAwal = provider.issues.length;
    final tertundaAwal = provider.jumlahTertunda;

    await provider.tambahLaporan(
      judul: 'Lampu mati',
      deskripsi: 'Lampu gudang mati',
      kategori: 'Fasilitas',
      prioritas: 'Rendah',
      namaPelapor: 'Budi',
      branchId: 'cabang-tes',
      reporterId: 'user-tes',
    );

    expect(provider.issues.length, jumlahAwal + 1);
    expect(provider.issues.last.judul, 'Lampu mati');
    expect(provider.issues.last.syncStatus, 'pending');
    expect(provider.jumlahTertunda, tertundaAwal + 1);
  });

  test('urutan teknisi menaruh prioritas kritis paling atas', () async {
    final provider = buatProvider();
    await provider.muat();

    expect(provider.urutKritisDulu.first.prioritas, 'Kritis');
  });

  test('ringkasan jumlah per status', () async {
    final provider = buatProvider();
    await provider.muat();

    expect(provider.jumlah('Baru'), 1);
    expect(provider.jumlah('Diproses'), 1);
    expect(provider.jumlah('Selesai'), 1);
    expect(provider.jumlahKritisAktif, 1);
  });

  test('membatalkan laporan menghapusnya dari daftar', () async {
    final provider = buatProvider();
    await provider.muat();
    final laporan = provider.cari('dummy-1')!;

    await provider.hapusLaporan(laporan);

    expect(provider.cari('dummy-1'), isNull);
    expect(provider.issues.length, 2);
  });
}
