import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/issue.dart';
import '../models/issue_event.dart';
import '../repositories/issue_repository.dart';
import '../services/penyimpanan_sesi.dart';
import '../services/sync_service.dart';
import '../utils/app_exceptions.dart';
import '../utils/konstanta.dart';

class IssueProvider extends ChangeNotifier {
  final IssueRepository _repo;
  final SyncService? _sync;
  final Uuid _uuid = const Uuid();
  final PenyimpananSesi _sesi = PenyimpananSesi();
  StreamSubscription<List<ConnectivityResult>>? _pantauKoneksi;

  IssueProvider(this._repo, [this._sync]);

  List<Issue> _issues = [];
  bool sedangSinkron = false;
  String terakhirSinkron = '-';
  void Function()? saatSesiBerakhir;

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

  int get jumlahTertunda {
    return _issues.where((i) => i.syncStatus == 'pending').length;
  }

  Issue? cari(String id) {
    for (final i in _issues) {
      if (i.id == id) return i;
    }
    return null;
  }

  Future<void> mulai() async {
    terakhirSinkron = await _sesi.bacaWaktuSinkron() ?? '-';
    await muat();
    _mulaiPantauKoneksi();
    sinkronDiam();
  }

  Future<void> muat() async {
    _issues = await _repo.ambilSemua();
    notifyListeners();
  }

  void _mulaiPantauKoneksi() {
    if (_sync == null || _pantauKoneksi != null) return;
    _pantauKoneksi = Connectivity().onConnectivityChanged.listen((hasil) {
      final adaJaringan = !hasil.every((r) => r == ConnectivityResult.none);
      if (adaJaringan) sinkronDiam();
    });
  }

  Future<String> tambahLaporan({
    required String judul,
    required String deskripsi,
    required String kategori,
    required String prioritas,
    required String namaPelapor,
    required String branchId,
    required String reporterId,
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
      branchId: branchId,
      reporterId: reporterId,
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

    final sync = _sync;
    if (sync == null) return 'Laporan disimpan.';

    final online = await sync.adaJaringan();
    sinkronDiam();
    return online
        ? 'Disimpan, sedang dikirim...'
        : 'Disimpan di HP, terkirim saat ada sinyal.';
  }

  Future<void> sinkronkan() async {
    final sync = _sync;
    if (sync == null || sedangSinkron) return;

    sedangSinkron = true;
    notifyListeners();
    try {
      await sync.sinkronkan();
      final sekarang = DateTime.now();
      terakhirSinkron = '${duaDigit(sekarang.hour)}:${duaDigit(sekarang.minute)}';
      await _sesi.simpanWaktuSinkron(terakhirSinkron);
    } finally {
      sedangSinkron = false;
      await muat();
    }
  }

  Future<void> sinkronDiam() async {
    try {
      await sinkronkan();
    } on AuthException {
      saatSesiBerakhir?.call();
    } catch (_) {}
  }

  Future<void> ubahStatus(String id, String statusBaru, String catatan) async {
    final sync = _sync;
    if (sync == null) return;
    await sync.ubahStatus(id, statusBaru, catatan);
    await muat();
  }

  Future<void> hapusLaporan(Issue issue) async {
    final sync = _sync;
    if (sync == null) {
      await _repo.hapus(issue.id);
    } else {
      await sync.hapus(issue);
    }
    await muat();
  }

  @override
  void dispose() {
    _pantauKoneksi?.cancel();
    super.dispose();
  }
}
