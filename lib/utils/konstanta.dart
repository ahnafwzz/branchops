import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class Konstanta {
  static String get supabaseUrl {
    if (!dotenv.isInitialized) return '';
    var url = dotenv.env['SUPABASE_URL'] ?? '';
    if (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }

  static String get supabaseAnonKey {
    if (!dotenv.isInitialized) return '';
    return dotenv.env['SUPABASE_ANON_KEY'] ?? '';
  }

  static bool get kunciLengkap {
    return supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
  }
}

const List<String> daftarKategori = ['Peralatan', 'Fasilitas', 'IT'];
const List<String> daftarPrioritas = ['Kritis', 'Tinggi', 'Sedang', 'Rendah'];
const List<String> daftarStatus = ['Baru', 'Diproses', 'Selesai'];

int urutanPrioritas(String prioritas) {
  return daftarPrioritas.indexOf(prioritas);
}

String? statusBerikutnya(String status) {
  final posisi = daftarStatus.indexOf(status);
  if (posisi < 0 || posisi >= daftarStatus.length - 1) return null;
  return daftarStatus[posisi + 1];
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

String formatWaktu(DateTime waktu) {
  final t = waktu.toLocal();
  return '${duaDigit(t.day)}/${duaDigit(t.month)} ${duaDigit(t.hour)}:${duaDigit(t.minute)}';
}
