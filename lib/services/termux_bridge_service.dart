import 'dart:convert';

import 'package:http/http.dart' as http;

import 'settings_service.dart';

/// Sends ordinary conversational turns to the existing Termux voice gateway.
/// The gateway is deliberately restricted to this device's loopback interface:
/// the shared token must never be sent to a LAN host or public server.
class TermuxBridgeService {
  TermuxBridgeService._();
  static final TermuxBridgeService instance = TermuxBridgeService._();

  // Keep this aligned with voice_bridge.py, which rejects text over 2000 characters.
  static const int maxPromptLength = 2000;

  // Gemini retries/fallback can take over a minute on a slow or busy network.
  // The phone must wait for the gateway's full response rather than abandoning
  // a request that Termux is still processing.
  static const Duration requestTimeout = Duration(seconds: 180);

  /// Validates the endpoint before any secret is transmitted.
  /// Only the documented local /voice endpoint is accepted.
  static Uri validateEndpoint(String endpoint) {
    final uri = Uri.tryParse(endpoint.trim());
    if (uri == null ||
        !uri.hasScheme ||
        !const {'http', 'https'}.contains(uri.scheme.toLowerCase()) ||
        uri.host.isEmpty ||
        !const {'127.0.0.1', 'localhost', '::1'}.contains(uri.host.toLowerCase()) ||
        uri.userInfo.isNotEmpty ||
        uri.path != '/voice' ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw const FormatException(
        'Termux gateway must be the local device URL ending in /voice.',
      );
    }
    return uri;
  }

  Future<String> send(String text) async {
    final settings = SettingsService.instance;
    final endpoint = validateEndpoint(settings.termuxBridgeUrl);
    final token = settings.termuxBridgeToken.trim();
    final prompt = text.trim();

    if (token.isEmpty) {
      throw const FormatException('Termux bridge token is missing.');
    }
    if (prompt.isEmpty || prompt.length > maxPromptLength) {
      throw const FormatException(
        'Message is empty or exceeds the 2000-character Termux gateway limit.',
      );
    }

    final response = await http
        .post(
          endpoint,
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({'token': token, 'text': prompt}),
        )
        .timeout(requestTimeout);

    Map<String, dynamic> data;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Unexpected response format.');
      }
      data = decoded;
    } catch (_) {
      throw FormatException(
        'Termux returned an unreadable response (HTTP ${response.statusCode}).',
      );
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
