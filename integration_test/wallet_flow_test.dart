import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:kaspium_wallet/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Wallet Flow', () {
    testWidgets('App launches and shows intro screen', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Verify intro screen is shown (create/import wallet)
      expect(find.text('Create new wallet'), findsOneWidget);
      expect(find.text('Import wallet'), findsOneWidget);
    });

    testWidgets('Create wallet flow - mnemonic backup', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Tap create new wallet
      await tester.tap(find.text('Create new wallet'));
      await tester.pumpAndSettle();

      // Should show mnemonic backup screen
      expect(find.text('Write down your recovery phrase'), findsOneWidget);

      // TODO: Complete flow - tap through backup verification, PIN setup
    });

    testWidgets('Receive screen shows address', (tester) async {
      // This test requires a pre-created wallet
      // Run on device with existing wallet or mock the wallet state
      // For now, skip - integration tests need test wallet setup
    });
  });
}
