import 'package:flutter_test/flutter_test.dart';
import 'package:kaspium_wallet/ai/gemini_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GeminiService API key handling', () {
    test('has no key by default so the assistant stays inactive', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final service = GeminiService(prefs);

      expect(service.apiKey, isEmpty);
      expect(service.hasApiKey, isFalse);
    });

    test('uses the key the user configured', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'kaspa_gemini_api_key': '  user-key  ',
      });
      final prefs = await SharedPreferences.getInstance();
      final service = GeminiService(prefs);

      expect(service.apiKey, 'user-key');
      expect(service.hasApiKey, isTrue);
      expect(service.requireApiKey(), 'user-key');
    });

    test('blank configured key falls back to inactive', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'kaspa_gemini_api_key': '   ',
      });
      final prefs = await SharedPreferences.getInstance();
      final service = GeminiService(prefs);

      expect(service.hasApiKey, isFalse);
    });

    test('requireApiKey explains the situation instead of throwing a raw error', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final service = GeminiService(prefs);

      expect(service.requireApiKey, throwsA(isA<GeminiException>()));
      try {
        service.requireApiKey();
        fail('expected a GeminiException');
      } on GeminiException catch (error) {
        expect(error.message, contains('API key'));
        expect(error.toString(), error.message);
      }
    });

    test('streaming without a key fails before any network call', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final service = GeminiService(prefs);

      await expectLater(
        service.streamKaspaResponse(userPrompt: 'apa itu kaspa?', history: const []),
        emitsError(isA<GeminiException>()),
      );
    });

    test('generate without a key fails before any network call', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final service = GeminiService(prefs);

      await expectLater(
        service.generateKaspaResponse(userPrompt: 'apa itu kaspa?', history: const []),
        throwsA(isA<GeminiException>()),
      );
    });

    test('selected model defaults to the documented default', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final service = GeminiService(prefs);

      expect(service.selectedModel, GeminiService.defaultModel);
      expect(GeminiService.supportedModels, contains(GeminiService.defaultModel));
    });
  });
}
