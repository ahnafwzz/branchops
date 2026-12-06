import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';

import '../models/issue.dart';
import '../models/profil.dart';
import '../repositories/issue_repository.dart';
import '../utils/app_exceptions.dart';
import 'api_client.dart';

class SyncService {
  final IssueRepository _repo;
  final String? Function() _ambilToken;
  final Profil? Function() _ambilProfil;
  final ApiClient _api = ApiClient();

  SyncService(this._repo, this._ambilToken, this._ambilProfil);

  Future<bool> adaJaringan() async {
    final hasil = await Connectivity().checkConnectivity();
    return !hasil.every((r) => r == ConnectivityResult.none);
  }

  String _tokenWajib() {
    final token = _ambilToken();
    if (token == null) throw AuthException();
    return token;
  }

  Future<void> sinkronkan() async {
    final token = _ambilToken();
    if (token == null) return;
    if (!await adaJaringan()) {
      throw NetworkException('Tidak ada koneksi internet. Aplikasi dalam mode offline.');
    }

    final gagal = await _kirimPending(token);
    await _tarikDariServer(token);
    if (gagal != null) throw gagal;
  }

  Future<ServerException?> _kirimPending(String token) async {
    ServerException? gagal;
    final daftar = await _repo.ambilPending();

    for (final issue in daftar) {
      try {
        await _api.kirim(
          'POST',
          '/rest/v1/issues',
          token: token,
          body: issue.keServer(),
          headerTambahan: {'Prefer': 'return=minimal'},
        );
        await _repo.tandaiTerkirim(issue.id);
      } on ServerException catch (e) {
        if (e.kode == 409) {
          await _repo.tandaiTerkirim(issue.id);
        } else {
          gagal ??= ServerException(
            'Laporan "${issue.judul}" ditolak: ${e.message}',
            e.kode,
          );
        }
      }
    }
    return gagal;
  }

  Future<void> _tarikDariServer(String token) async {
    final response = await _api.kirim(
      'GET',
      '/rest/v1/issues',
      token: token,
      query: {'select': '*,issue_events(*)', 'order': 'created_at.desc'},
    );

    List<Issue> daftar;
    try {
      final data = jsonDecode(response.body) as List;
      daftar = data.map((e) => Issue.dariServer(e as Map<String, dynamic>)).toList();
    } on FormatException {
      throw ServerException('Respons server tidak dikenali.');
    } on TypeError {
      throw ServerException('Respons server tidak dikenali.');
    }

    await _repo.simpanDariServer(daftar);
  }

  Future<void> ubahStatus(String id, String statusBaru, String catatan) async {
    if (!await adaJaringan()) {
      throw NetworkException('Ubah status butuh koneksi internet.');
    }
    final token = _tokenWajib();
    final profil = _ambilProfil();
    if (profil == null) throw AuthException();

    final response = await _api.kirim(
      'PATCH',
      '/rest/v1/issues',
      token: token,
      query: {'id': 'eq.$id'},
      body: {'status': statusBaru},
      headerTambahan: {'Prefer': 'return=representation'},
    );
    final berubah = jsonDecode(response.body) as List;
    if (berubah.isEmpty) {
      throw ServerException(
          'Status tidak bisa diubah. Laporan mungkin sudah berubah, coba refresh.');
    }

    try {
      if (catatan.isNotEmpty) {
        await _api.kirim(
          'POST',
          '/rest/v1/issue_events',
          token: token,
          body: {
            'issue_id': id,
            'actor_id': profil.id,
            'actor_name': profil.namaLengkap,
            'status': statusBaru,
            'note': catatan,
          },
          headerTambahan: {'Prefer': 'return=minimal'},
        );
      }
    } finally {
      await _tarikDariServer(token);
    }
  }

  Future<void> hapus(Issue issue) async {
    if (issue.syncStatus == 'pending') {
      await _repo.hapus(issue.id);
      return;
    }

    if (!await adaJaringan()) {
      throw NetworkException('Membatalkan laporan butuh koneksi internet.');
    }
    final token = _tokenWajib();

    final response = await _api.kirim(
      'DELETE',
      '/rest/v1/issues',
      token: token,
      query: {'id': 'eq.${issue.id}'},
      headerTambahan: {'Prefer': 'return=representation'},
    );
    final terhapus = jsonDecode(response.body) as List;
    if (terhapus.isEmpty) {
      throw ServerException(
          'Laporan tidak bisa dibatalkan. Hanya laporan berstatus Baru milik sendiri yang boleh dibatalkan.');
    }
    await _repo.hapus(issue.id);
  }
}
