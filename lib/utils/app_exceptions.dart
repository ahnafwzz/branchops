class NetworkException implements Exception {
  final String message;

    NetworkException(
      [this.message = 'Tidak dapat terhubung ke server. Periksa koneksi atau coba lagi nanti.']);
  @override
  String toString() => message;
}

class AuthException implements Exception {
  final String message;

  AuthException([this.message = 'Sesi telah berakhir. Silakan masuk kembali.']);

  @override
  String toString() => message;
}

class ServerException implements Exception {
  final String message;
  final int? kode;

  ServerException([this.message = 'Data ditolak oleh server.', this.kode]);

  @override
  String toString() => message;
}
