import 'dart:convert';

import 'package:flutter/material.dart';

import '../models/profil.dart';
import '../repositories/issue_repository.dart';
import '../services/api_client.dart';
import '../services/penyimpanan_sesi.dart';
import '../utils/app_exceptions.dart';

class AuthProvider extends ChangeNotifier {
  final IssueRepository _repo;
  final ApiClient _api = ApiClient();
  final PenyimpananSesi _sesi = PenyimpananSesi();

  AuthProvider(this._repo);

  String? _token;
  Profil? _profil;
  String email = '';
  bool memuat = true;
  String? pesanLogin;

  String? get token => _token;
  Profil? get profil => _profil;
  bool get sudahLogin => _token != null && _profil != null;
  bool get pelapor => _profil?.peran == 'pelapor';
  bool get teknisi => _profil?.peran == 'teknisi';
  String get namaPeran => pelapor ? 'Pelapor Cabang' : 'Teknisi';
  String get namaCabang => _profil?.namaCabang ?? 'Kantor Pusat';

  String? _kosongJadiNull(String? nilai) {
    if (nilai == null || nilai.isEmpty) return null;
    return nilai;
  }

  Future<void> periksaSesi() async {
    try {
      final data = await _sesi.muat();
      if (data != null) {
        _token = data['access_token'];
        email = data['email'] ?? '';
        _profil = Profil(
          id: data['user_id'] ?? '',
          namaLengkap: data['nama_lengkap'] ?? '',
          peran: data['peran'] ?? '',
          branchId: _kosongJadiNull(data['branch_id']),
          namaCabang: _kosongJadiNull(data['nama_cabang']),
        );
      }
    } catch (_) {
      _token = null;
      _profil = null;
    }
    memuat = false;
    notifyListeners();
  }

  Future<void> masuk(String emailInput, String password) async {
    final emailBersih = emailInput.trim();
    if (pesanLogin != null) {
      pesanLogin = null;
      notifyListeners();
    }    

    try {
      final response = await _api.kirim(
        'POST',
        '/auth/v1/token',
        query: {'grant_type': 'password'},
        body: {'email': emailBersih, 'password': password},
      );

      final data = jsonDecode(response.body);
      final token = data['access_token'] as String;
      final userId = data['user']['id'] as String;
      final profil = await _ambilProfil(token, userId);

      final pemilikLama = await _sesi.bacaPemilikData();
      if (pemilikLama != null && pemilikLama != userId) {
        await _repo.hapusSemua();
      }
      await _sesi.simpanPemilikData(userId);
      await _sesi.simpan(token, profil, emailBersih);

      _token = token;
      _profil = profil;
      email = emailBersih;
      pesanLogin = null;
      notifyListeners();
    } on ServerException catch (e) {
      if (e.kode == 400) {
        if (e.message.toLowerCase().contains('not confirmed')) {
          throw ServerException('Email belum dikonfirmasi. Hubungi admin.', 400);
        }
        throw ServerException('Email atau kata sandi salah.', 400);
      }
      rethrow;
    } on AuthException {
      throw ServerException('Kunci Supabase di file .env tidak valid.');
    } on FormatException {
      throw ServerException('Respons server tidak dikenali.');
    } on TypeError {
      throw ServerException('Respons server tidak dikenali.');
    }
  }

  Future<Profil> _ambilProfil(String token, String userId) async {
    final response = await _api.kirim(
      'GET',
      '/rest/v1/profiles',
      token: token,
      query: {
        'id': 'eq.$userId',
        'select': 'full_name,role,branch_id,branches(name)',
      },
    );

    final daftar = jsonDecode(response.body) as List;
    if (daftar.isEmpty) {
      throw ServerException(
          'Akun belum diaktifkan admin. Hubungi admin untuk menetapkan cabang dan peran.');
    }
    return Profil.dariJson(daftar.first as Map<String, dynamic>, userId);
  }

  Future<void> daftar(String emailInput, String password) async {
    try {
      await _api.kirim(
        'POST',
        '/auth/v1/signup',
        body: {'email': emailInput.trim(), 'password': password},
      );
    } on AuthException {
      throw ServerException('Kunci Supabase di file .env tidak valid.');
    }
  }

  Future<void> keluar({bool sesiBerakhir = false}) async {
    try {
      await _sesi.hapus();
    } catch (_) {}
    _token = null;
    _profil = null;
    email = '';
    pesanLogin = sesiBerakhir ? 'Sesi berakhir. Silakan masuk kembali.' : null;
    notifyListeners();
  }
}
