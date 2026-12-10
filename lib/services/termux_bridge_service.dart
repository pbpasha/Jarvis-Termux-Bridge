import 'dart:convert';

import 'package:http/http.dart' as http;

import 'settings_service.dart';

/// Sends ordinary conversational turns to the existing Termux voice gateway.
/// Local device commands remain handled by JarvisService before this is called.
class TermuxBridgeService {
  TermuxBridgeService._();
  static final TermuxBridgeService instance = TermuxBridgeService._();

  Future<String> send(String text) async {
    final settings = SettingsService.instance;
    final endpoint = settings.termuxBridgeUrl.trim();
    final token = settings.termuxBridgeToken.trim();
    if (endpoint.isEmpty || token.isEmpty) {
      throw const FormatException('Termux bridge URL or token is missing.');
    }

    final uri = Uri.tryParse(endpoint);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      throw const FormatException('Termux bridge URL is invalid.');
    }

    final response = await http
        .post(
          uri,
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({'token': token, 'text': text}),
        )
        .timeout(const Duration(seconds: 45));

    Map<String, dynamic> data;
    try {
      data = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw FormatException('Termux returned an unreadable response (HTTP ${response.statusCode}).');
    }

    if (response.statusCode != 200 || data['ok'] != true) {
      final message = (data['reply'] ?? 'Termux bridge rejected the request.').toString();
      throw Exception(message);
    }

    final reply = (data['reply'] ?? '').toString().trim();
    if (reply.isEmpty) throw Exception('Termux returned an empty reply.');
    return reply;
  }
}
