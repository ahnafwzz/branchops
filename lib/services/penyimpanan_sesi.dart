import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/profil.dart';

class PenyimpananSesi {
  final FlutterSecureStorage _aman = const FlutterSecureStorage();

  Future<void> simpan(String token, Profil profil, String email) async {
    await _aman.write(key: 'access_token', value: token);
    await _aman.write(key: 'user_id', value: profil.id);
    await _aman.write(key: 'email', value: email);
    await _aman.write(key: 'nama_lengkap', value: profil.namaLengkap);
    await _aman.write(key: 'peran', value: profil.peran);
    await _aman.write(key: 'branch_id', value: profil.branchId ?? '');
    await _aman.write(key: 'nama_cabang', value: profil.namaCabang ?? '');
  }

  Future<Map<String, String>?> muat() async {
    final semua = await _aman.readAll();
    final token = semua['access_token'] ?? '';
    if (token.isEmpty) return null;
    return semua;
  }

  Future<void> hapus() async {
    await _aman.deleteAll();
  }

  Future<String?> bacaPemilikData() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('pemilik_data');
  }

  Future<void> simpanPemilikData(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pemilik_data', userId);
  }

  Future<String?> bacaWaktuSinkron() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('waktu_sinkron_terakhir');
  }

  Future<void> simpanWaktuSinkron(String waktu) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('waktu_sinkron_terakhir', waktu);
  }
}
