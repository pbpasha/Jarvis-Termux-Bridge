import 'package:flutter_test/flutter_test.dart';
import 'package:private_agent/services/termux_bridge_service.dart';

void main() {
  group('Termux bridge endpoint validation', () {
    test('accepts local IPv4 voice endpoint', () {
      expect(
        TermuxBridgeService.validateEndpoint('http://127.0.0.1:8765/voice').host,
        '127.0.0.1',
      );
    });

    test('accepts localhost voice endpoint', () {
      expect(
        TermuxBridgeService.validateEndpoint('http://localhost:8765/voice').path,
        '/voice',
      );
    });

    test('accepts IPv6 loopback voice endpoint', () {
      expect(
        TermuxBridgeService.validateEndpoint('http://[::1]:8765/voice').host,
        '::1',
      );
    });

    test('rejects LAN and public hosts before sending the token', () {
      expect(
        () => TermuxBridgeService.validateEndpoint('http://192.168.1.10:8765/voice'),
        throwsFormatException,
      );
      expect(
        () => TermuxBridgeService.validateEndpoint('https://example.com/voice'),
        throwsFormatException,
      );
    });

    test('rejects non-voice paths and URL tricks', () {
      expect(
        () => TermuxBridgeService.validateEndpoint('http://127.0.0.1:8765/admin'),
        throwsFormatException,
      );
      expect(
        () => TermuxBridgeService.validateEndpoint('http://user:pass@127.0.0.1:8765/voice'),
        throwsFormatException,
      );
      expect(
        () => TermuxBridgeService.validateEndpoint('http://127.0.0.1:8765/voice?forward=1'),
        throwsFormatException,
      );
    });
  });
}
