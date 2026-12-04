import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../app_icons.dart';
import '../app_providers.dart';
import '../kaspa/types.dart';
import '../l10n/l10n.dart';
import '../themes/kaspium_light_theme.dart';
import '../util/ui_util.dart';
import '../util/user_data_util.dart';
import '../widgets/app_icon_button.dart';

final homePageScaffoldKeyProvider = Provider((ref) => GlobalKey<ScaffoldState>());

class MainCard extends ConsumerWidget {
  const MainCard({super.key});

  static const _settingsSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none">
<path d="M12 15C13.6569 15 15 13.6569 15 12C15 10.3431 13.6569 9 12 9C10.3431 9 9 10.3431 9 12C9 13.6569 10.3431 15 12 15Z" stroke="currentColor" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M2 12.8799V11.1199C2 10.0799 2.85 9.21994 3.9 9.21994C5.71 9.21994 6.45 7.93994 5.54 6.36994C5.02 5.46994 5.33 4.29994 6.24 3.77994L7.97 2.78994C8.76 2.31994 9.78 2.59994 10.25 3.38994L10.36 3.57994C11.26 5.14994 12.74 5.14994 13.65 3.57994L13.76 3.38994C14.23 2.59994 15.25 2.31994 16.04 2.78994L17.77 3.77994C18.68 4.29994 18.99 5.46994 18.47 6.36994C17.56 7.93994 18.3 9.21994 20.11 9.21994C21.15 9.21994 22.01 10.0699 22.01 11.1199V12.8799C22.01 13.9199 21.16 14.7799 20.11 14.7799C18.3 14.7799 17.56 16.0599 18.47 17.6299C18.99 18.5399 18.68 19.6999 17.77 20.2199L16.04 21.2099C15.25 21.6799 14.23 21.3999 13.76 20.6099L13.65 20.4199C12.75 18.8499 11.27 18.8499 10.36 20.4199L10.25 20.6099C9.78 21.3999 8.76 21.6799 7.97 21.2099L6.24 20.2199C5.33 19.6999 5.02 18.5299 5.54 17.6299C6.45 16.0599 5.71 14.7799 3.9 14.7799C2.85 14.7799 2 13.9199 2 12.8799Z" stroke="currentColor" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

  static const _scanQrSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none">
<path d="M14 2.75C15.9068 2.75 17.2615 2.75159 18.2892 2.88976C19.2952 3.02503 19.8749 3.27869 20.2981 3.7019C20.7852 4.18904 20.9973 4.56666 21.1147 5.23984C21.2471 5.9986 21.25 7.08092 21.25 9C21.25 9.41422 21.5858 9.75 22 9.75C22.4142 9.75 22.75 9.41422 22.75 9L22.75 8.90369C22.7501 7.1045 22.7501 5.88571 22.5924 4.98199C22.417 3.97665 22.0432 3.32568 21.3588 2.64124C20.6104 1.89288 19.6615 1.56076 18.489 1.40314C17.3498 1.24997 15.8942 1.24998 14.0564 1.25H14C13.5858 1.25 13.25 1.58579 13.25 2C13.25 2.41421 13.5858 2.75 14 2.75Z" fill="currentColor"/>
<path d="M2.00001 14.25C2.41422 14.25 2.75001 14.5858 2.75001 15C2.75001 16.9191 2.75289 18.0014 2.88529 18.7602C3.00275 19.4333 3.21477 19.811 3.70191 20.2981C4.12512 20.7213 4.70476 20.975 5.71085 21.1102C6.73852 21.2484 8.09318 21.25 10 21.25C10.4142 21.25 10.75 21.5858 10.75 22C10.75 22.4142 10.4142 22.75 10 22.75H9.94359C8.10583 22.75 6.6502 22.75 5.51098 22.5969C4.33856 22.4392 3.38961 22.1071 2.64125 21.3588C1.95681 20.6743 1.58304 20.0233 1.40762 19.018C1.24992 18.1143 1.24995 16.8955 1.25 15.0964L1.25001 15C1.25001 14.5858 1.58579 14.25 2.00001 14.25Z" fill="currentColor"/>
<path d="M22 14.25C22.4142 14.25 22.75 14.5858 22.75 15L22.75 15.0963C22.7501 16.8955 22.7501 18.1143 22.5924 19.018C22.417 20.0233 22.0432 20.6743 21.3588 21.3588C20.6104 22.1071 19.6615 22.4392 18.489 22.5969C17.3498 22.75 15.8942 22.75 14.0564 22.75H14C13.5858 22.75 13.25 22.4142 13.25 22C13.25 21.5858 13.5858 21.25 14 21.25C15.9068 21.25 17.2615 21.2484 18.2892 21.1102C19.2952 20.975 19.8749 20.7213 20.2981 20.2981C20.7852 19.811 20.9973 19.4333 21.1147 18.7602C21.2471 18.0014 21.25 16.9191 21.25 15C21.25 14.5858 21.5858 14.25 22 14.25Z" fill="currentColor"/>
<path d="M9.94359 1.25H10C10.4142 1.25 10.75 1.58579 10.75 2C10.75 2.41421 10.4142 2.75 10 2.75C8.09319 2.75 6.73852 2.75159 5.71085 2.88976C4.70476 3.02503 4.12512 3.27869 3.70191 3.7019C3.21477 4.18904 3.00275 4.56666 2.88529 5.23984C2.75289 5.9986 2.75001 7.08092 2.75001 9C2.75001 9.41422 2.41422 9.75 2.00001 9.75C1.58579 9.75 1.25001 9.41422 1.25001 9L1.25 8.90369C1.24995 7.10453 1.24992 5.8857 1.40762 4.98199C1.58304 3.97665 1.95681 3.32568 2.64125 2.64124C3.38961 1.89288 4.33856 1.56076 5.51098 1.40314C6.65019 1.24997 8.10584 1.24998 9.94359 1.25Z" fill="currentColor"/>
<path d="M2.00001 11.25C1.58579 11.25 1.25001 11.5858 1.25001 12C1.25001 12.4142 1.58579 12.75 2.00001 12.75H22C22.4142 12.75 22.75 12.4142 22.75 12C22.75 11.5858 22.4142 11.25 22 11.25H2.00001Z" fill="currentColor"/>
</svg>
''';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final styles = ref.watch(stylesProvider);
    final l10n = l10nOf(context);

    final wallet = ref.watch(walletProvider);
    final kaspaBalance = ref.watch(formatedTotalBalanceProvider);
    final fiatBalance = ref.watch(formatedTotalFiatProvider);
    final kaspaPrice = ref.watch(formatedKaspaPriceProvider);
    final scaffoldKey = ref.watch(homePageScaffoldKeyProvider);

    Future<void> scanQrCode() async {
      final qrCode = await UserDataUtil.scanQrCode(context);
      final data = qrCode?.code;
      if (data == null) {
        return;
      }

      final prefix = ref.read(addressPrefixProvider);
      final uri = KaspaUri.tryParse(data, prefix: prefix);

      if (uri == null) {
        UIUtil.showSnackbar(l10n.scanQrCodeError);
        return;
      }

      if (!context.mounted) return;
      UIUtil.showSendFlow(context, ref: ref, uri: uri);
    }

    return GestureDetector(
      onTap: () {
        final notifier = ref.read(mainCardProvider.notifier);
        notifier.setNextState();
      },
      child: Container(
        margin: const .only(left: 14, right: 14, top: 10),
        decoration: BoxDecoration(
          color: theme.backgroundDark,
          borderRadius: .circular(10),
          border: Border.all(color: theme.text15, width: 0.5),
          boxShadow: [theme.boxShadow],
        ),
        child: Column(
          mainAxisAlignment: .start,
          crossAxisAlignment: .stretch,
          children: [
            Padding(
              padding: const .only(left: 6, top: 6, right: 6),
              child: Row(
                crossAxisAlignment: .start,
                mainAxisAlignment: .spaceBetween,
                children: [
                  Consumer(
                    builder: (context, ref, _) {
                      final error = ref.watch(networkErrorProvider);
                      return AppIconButton(
                        icon: error ? AppIcons.warning : null,
                        iconWidget: error
                            ? null
                            : SvgPicture.string(
                                _settingsSvg,
                                width: 24,
                                height: 24,
                                colorFilter: ColorFilter.mode(
                                  theme.text,
                                  BlendMode.srcIn,
                                ),
                              ),
                        onPressed: () => scaffoldKey.currentState?.openDrawer(),
                      );
                    },
                  ),
                  Column(
                    children: [
                      const SizedBox(height: 8),
                      Text(
                        fiatBalance,
                        textAlign: .end,
                        style: styles.textStyleAccount,
                      ),
                      FittedBox(
                        fit: .scaleDown,
                        child: Row(
                          children: [
                            Image.asset(
                              'assets/kaspa_transparent_180.png',
                              width: 30,
                              color: theme is KaspiumLightTheme ? theme.primary : null,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              kaspaBalance,
                              textAlign: .end,
                              style: styles.textStyleCurrency,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        kaspaPrice,
                        textAlign: .end,
                        style: styles.textStyleTransactionAmountSmall.copyWith(
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                  if (wallet.isViewOnly)
                    const SizedBox(width: 40, height: 40)
                  else
                    AppIconButton(
                      iconWidget: SvgPicture.string(
                        _scanQrSvg,
                        width: 22,
                        height: 22,
                        colorFilter: ColorFilter.mode(
                          theme.text,
                          BlendMode.srcIn,
                        ),
                      ),
                      onPressed: scanQrCode,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
