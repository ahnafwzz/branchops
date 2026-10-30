import 'package:flutter/material.dart';

const List<String> daftarKategori = ['Peralatan', 'Fasilitas', 'IT'];
const List<String> daftarPrioritas = ['Kritis', 'Tinggi', 'Sedang', 'Rendah'];
const List<String> daftarStatus = ['Baru', 'Diproses', 'Selesai'];

int urutanPrioritas(String prioritas) {
  return daftarPrioritas.indexOf(prioritas);
}

Color warnaPrioritas(String prioritas) {
  switch (prioritas) {
    case 'Kritis':
      return Colors.black87;
    case 'Tinggi':
      return Colors.grey.shade700;
    case 'Sedang':
      return Colors.grey.shade500;
    default:
      return Colors.grey.shade300;
  }
}

String duaDigit(int n) {
  return n.toString().padLeft(2, '0');
}

String formatWaktu(DateTime t) {
  return '${duaDigit(t.day)}/${duaDigit(t.month)} ${duaDigit(t.hour)}:${duaDigit(t.minute)}';
}
