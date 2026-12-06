import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'app_exceptions.dart';

void tampilkanError(
  BuildContext context,
  Object error, {
  bool keluarBilaSesiBerakhir = true,
}) {
  final messenger = ScaffoldMessenger.of(context);
  String pesan;
  Color warna;

  if (error is NetworkException) {
    pesan = error.message;
    warna = Colors.orange.shade800;
  } else if (error is AuthException) {
    pesan = error.message;
    warna = Colors.red.shade700;
    if (keluarBilaSesiBerakhir) {
      context.read<AuthProvider>().keluar(sesiBerakhir: true);
    }
  } else if (error is ServerException) {
    pesan = error.message;
    warna = Colors.red.shade700;
  } else {
    pesan = 'Terjadi kesalahan tak terduga: $error';
    warna = Colors.red.shade700;
  }

  messenger.showSnackBar(
    SnackBar(content: Text(pesan), backgroundColor: warna),
  );
}
