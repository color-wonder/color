import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:color/l10n/app_localizations.dart';
import 'package:color/l10n/app_localizations_ext.dart';
import 'package:color/l10n/supported_languages.dart';

void main() {
  test('Italian locale resolves and loads l10n', () {
    expect(supportedLanguageTags, contains('it'));

    const locale = Locale('it');
    final l10n = lookupAppLocalizations(locale);
    final ext = lookupAppLocalizationsExt(locale);

    expect(l10n.localeName, 'it');
    expect(l10n.retry, 'Riprova');
    expect(l10n.cancel, 'Cancellare');
    expect(ext.defaultCharacters, isNotEmpty);
    expect(ext.oauthHintTitle, isNotEmpty);
  });

  test('Italian locale exposes the simplified AI setup copy', () {
    expect(supportedLanguageTags, contains('it'));

    const locale = Locale('it');
    final l10n = lookupAppLocalizations(locale);

    expect(l10n.aiSetupStatusColorTitle, 'Utilizzando il servizio ufficiale C.O.L.O.R.');
    expect(
      l10n.aiSetupOfficialRouteDescription,
      'Accedi a C.O.L.O.R. per utilizzare il servizio AI ufficiale.',
    );
    expect(
      l10n.aiSetupCustomRouteDescription,
      'Aggiungi il tuo provider e la chiave API.',
    );
    expect(l10n.aiSetupStatusColorDescription, isNot(contains('C.O.L.O.R.')));
  });
}
