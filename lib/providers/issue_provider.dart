import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/issue.dart';
import '../models/issue_event.dart';
import '../repositories/issue_repository.dart';
import '../utils/konstanta.dart';

class IssueProvider extends ChangeNotifier {
  final IssueRepository _repo;
  final Uuid _uuid = Uuid();

  IssueProvider(this._repo);

  List<Issue> _issues = [];

  List<Issue> get issues => _issues;

  List<Issue> get urutTerbaru {
    final salinan = List<Issue>.from(_issues);
    salinan.sort((a, b) => b.dibuat.compareTo(a.dibuat));
    return salinan;
  }

  List<Issue> get urutKritisDulu {
    final salinan = List<Issue>.from(_issues);
    salinan.sort((a, b) {
      final selisih =
          urutanPrioritas(a.prioritas).compareTo(urutanPrioritas(b.prioritas));
      if (selisih != 0) return selisih;
      return b.dibuat.compareTo(a.dibuat);
    });
    return salinan;
  }

  int jumlah(String status) {
    return _issues.where((i) => i.status == status).length;
  }

  int get jumlahKritisAktif {
    return _issues
        .where((i) => i.prioritas == 'Kritis' && i.status != 'Selesai')
        .length;
  }

  Issue? cari(String id) {
    for (final i in _issues) {
      if (i.id == id) return i;
    }
    return null;
  }

  Future<void> muat() async {
    _issues = await _repo.ambilSemua();
    notifyListeners();
  }

  Future<void> tambahLaporan({
    required String judul,
    required String deskripsi,
    required String kategori,
    required String prioritas,
    required String namaPelapor,
  }) async {
    final sekarang = DateTime.now();
    final issue = Issue(
      id: _uuid.v4(),
      judul: judul,
      deskripsi: deskripsi,
      kategori: kategori,
      prioritas: prioritas,
      namaPelapor: namaPelapor,
      dibuat: sekarang,
      riwayat: [
        IssueEvent(
          status: 'Baru',
          catatan: 'Dilaporkan',
          oleh: namaPelapor,
          waktu: sekarang,
        ),
      ],
    );
    await _repo.tambah(issue);
    await muat();
  }

  Future<void> ubahStatus(
      String id, String status, String catatan, String oleh) async {
    await _repo.ubahStatus(id, status, catatan, oleh);
    await muat();
  }
}
