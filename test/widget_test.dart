import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaspium_wallet/core/core_providers.dart';
import 'package:kaspium_wallet/kaspa/kaspa.dart';
import 'package:kaspium_wallet/settings/available_themes.dart';
import 'package:kaspium_wallet/widgets/address/address_one_line_text.dart';

Widget wrap(Widget child, {double width = 360, double textScale = 1.0}) {
  return ProviderScope(
    overrides: [
      themeProvider.overrideWithValue(
        const ThemeSetting(ThemeOptions.KASPIUM_DARK).getTheme(),
      ),
    ],
    child: MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
          size: Size(width, 800),
          textScaler: TextScaler.linear(textScale),
        ),
        child: Scaffold(body: Center(child: child)),
      ),
    ),
  );
}

void main() {
  final encoded = Address.publicKey(
    prefix: .kaspa,
    publicKey: Uint8List.fromList(List<int>.filled(32, 7)),
  ).toString();

  group('AddressOneLineText', () {
    testWidgets('shows the address head and checksum', (tester) async {
      await tester.pumpWidget(wrap(AddressOneLineText(address: encoded)));
      await tester.pump();

      // The widget abbreviates the middle but must keep the head and the last
      // 8 characters so the user can compare it with the sender.
      final richText = tester.widget<RichText>(find.byType(RichText));
      final span = richText.text as TextSpan;
      final rendered = span.toPlainText();

      expect(rendered, contains(encoded.substring(0, encoded.indexOf(':') + 7)));
      expect(rendered, contains(encoded.substring(encoded.length - 8)));
      expect(rendered, contains('…'));
      expect(rendered.length, lessThan(encoded.length));
      expect(tester.takeException(), isNull);
    });

    testWidgets('does not overflow a narrow screen', (tester) async {
      await tester.pumpWidget(
        wrap(AddressOneLineText(address: encoded), width: 280),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
    });

    testWidgets('survives a large accessibility text scale', (tester) async {
      await tester.pumpWidget(
        wrap(AddressOneLineText(address: encoded), textScale: 2.0),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });
}
