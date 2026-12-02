import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/constants/app_constants.dart';

/// Hasil pengecekan status aplikasi dari server.
class AppStatus {
  final bool active;
  final String? project;
  final String? redirectUrl;

  const AppStatus({required this.active, this.project, this.redirectUrl});

  factory AppStatus.fromJson(Map<String, dynamic> json) {
    final url = json['redirect_url'];
    return AppStatus(
      // Hanya `true` yang dianggap aktif; nilai lain = tidak aktif.
      active: json['active'] == true,
      project: json['project'] as String?,
      redirectUrl: url is String && url.trim().isNotEmpty ? url.trim() : null,
    );
  }
}

typedef AppStatusChecker = Future<AppStatus> Function();

/// Memanggil API status. Melempar exception bila jaringan/respons bermasalah;
/// pemanggil memperlakukannya sebagai "belum bisa memastikan aktif".
Future<AppStatus> fetchAppStatus() async {
  final response = await http
      .get(Uri.parse(AppConstants.appStatusUrl))
      .timeout(const Duration(seconds: 15));

  if (response.statusCode != 200) {
    throw Exception('Server mengembalikan status ${response.statusCode}');
  }

  final body = jsonDecode(utf8.decode(response.bodyBytes));
  if (body is! Map<String, dynamic>) {
    throw const FormatException('Format respons tidak dikenal');
  }
  return AppStatus.fromJson(body);
}
