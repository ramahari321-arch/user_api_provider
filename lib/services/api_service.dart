import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/post.dart';
import '../models/user.dart';
import 'platform_error_stub.dart'
    if (dart.library.io) 'platform_error_io.dart';

/// Service untuk komunikasi HTTP dengan REST API.
///
/// Class ini menangani request GET ke JSONPlaceholder API
/// dengan penanganan error yang terpusat.
class ApiService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';
  static const Duration _timeout = Duration(seconds: 10);

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Menjalankan request GET ke [endpoint] dan mem-parse respons JSON.
  Future<dynamic> _getJson(String endpoint) async {
    try {
      _logRequest('GET', endpoint);

      final response = await _client
          .get(Uri.parse('$_baseUrl$endpoint'))
          .timeout(_timeout);

      _logResponse(response.statusCode);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'Gagal memuat data. Status: ${response.statusCode}',
        );
      }
    } on TimeoutException {
      throw Exception('Request timeout. Periksa koneksi internet Anda.');
    } on FormatException {
      throw Exception('Format data tidak valid.');
    } on http.ClientException {
      throw Exception('Tidak ada koneksi internet. Periksa jaringan Anda.');
    } catch (e) {
      if (isNetworkSocketError(e)) {
        throw Exception('Tidak ada koneksi internet. Periksa jaringan Anda.');
      }
      rethrow;
    }
  }

  /// Mengambil daftar semua user.
  ///
  /// Mengembalikan [List<User>] jika berhasil.
  /// Melempar [Exception] dengan pesan ramah pengguna jika gagal.
  Future<List<User>> getUsers() async {
    final data = await _getJson('/users') as List<dynamic>;
    return data
        .map((json) => User.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Mengambil user berdasarkan [id].
  Future<User> getUserById(int id) async {
    final data = await _getJson('/users/$id') as Map<String, dynamic>;
    return User.fromJson(data);
  }

  /// Mengambil daftar semua post dari endpoint `/posts`.
  Future<List<Post>> getPosts() async {
    final data = await _getJson('/posts') as List<dynamic>;
    return data
        .map((json) => Post.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Logging request yang aman.
  void _logRequest(String method, String endpoint) {
    if (kDebugMode) {
      debugPrint('[$method] $endpoint');
    }
  }

  /// Logging response yang aman (hanya status code).
  void _logResponse(int statusCode) {
    if (kDebugMode) {
      debugPrint('Response status: $statusCode');
    }
  }

  /// Menutup client.
  void dispose() {
    _client.close();
  }
}
