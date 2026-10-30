import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  String? peran;
  String email = '';

  bool get sudahLogin => peran != null;
  bool get pelapor => peran == 'pelapor';
  bool get teknisi => peran == 'teknisi';

  String get namaPeran => pelapor ? 'Pelapor Cabang' : 'Teknisi';
  String get namaCabang => pelapor ? 'Cabang 01' : 'Kantor Pusat';

  void masuk(String peranDipilih, String emailInput) {
    peran = peranDipilih;
    email = emailInput;
    notifyListeners();
  }

  void keluar() {
    peran = null;
    notifyListeners();
  }
}
