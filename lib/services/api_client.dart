import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../utils/app_exceptions.dart';
import '../utils/konstanta.dart';

class ApiClient {
  final http.Client _client = http.Client();

  Future<http.Response> kirim(
    String metode,
    String path, {
    String? token,
    Map<String, String>? query,
    Object? body,
    Map<String, String>? headerTambahan,
  }) async {
    if (!Konstanta.kunciLengkap) {
      throw ServerException('URL atau kunci Supabase belum diisi di file .env');
    }

    final uri = Uri.parse('${Konstanta.supabaseUrl}$path')
        .replace(queryParameters: query);

    final request = http.Request(metode, uri);
    request.headers['apikey'] = Konstanta.supabaseAnonKey;
    request.headers['Content-Type'] = 'application/json';
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (headerTambahan != null) {
      request.headers.addAll(headerTambahan);
    }
    if (body != null) {
      request.body = jsonEncode(body);
    }

    http.Response response;
    try {
      final stream = await _client.send(request).timeout(
            const Duration(seconds: 15),
          );
      response = await http.Response.fromStream(stream);
    } on TimeoutException {
      throw NetworkException('Server tidak merespons. Coba lagi nanti.');
    } on SocketException {
      throw NetworkException();
    } on http.ClientException {
      throw NetworkException();
    }

    if (response.statusCode == 401) {
      throw AuthException();
    }
    if (response.statusCode >= 400) {
      throw ServerException(_ambilPesan(response.body), response.statusCode);
    }
    return response;
  }

  String _ambilPesan(String body) {
    try {
      final data = jsonDecode(body);
      if (data is Map) {
        for (final kunci in ['message', 'error_description', 'msg', 'error']) {
          final nilai = data[kunci];
          if (nilai is String && nilai.isNotEmpty) return nilai;
        }
      }
    } catch (_) {}
    return 'Data ditolak oleh server.';
  }
}
