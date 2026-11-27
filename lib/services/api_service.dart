import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/bengkel_model.dart';

class BengkelApiService {
  static const String baseUrl =
      'https://raw.githubusercontent.com/rayhangepe707/motocare_3019/main/api/bengkel.json';

  final http.Client _client;

  BengkelApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Bengkel>> fetchBengkel() async {
    try {
      final response = await _client
          .get(Uri.parse(baseUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is! List) {
          throw const FormatException(
            'Format data dari server tidak sesuai (diharapkan daftar JSON).',
          );
        }

        return decoded
            .whereType<Map<String, dynamic>>()
            .map((item) => Bengkel.fromJson(item))
            .toList();
      } else {
        throw Exception(
          'Gagal memuat data bengkel (Kode HTTP: ${response.statusCode}).',
        );
      }
    } on TimeoutException {
      throw Exception(
        'Koneksi timeout. Pastikan internet Anda aktif lalu coba lagi.',
      );
    } on SocketException {
      throw Exception(
        'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
      );
    } on http.ClientException catch (e) {
      throw Exception('Gagal melakukan permintaan jaringan: ${e.message}');
    } on FormatException {
      throw Exception(
        'Format data JSON dari server tidak valid.',
      );
    }
  }
}
