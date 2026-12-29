/// The languages the app is translated to. The name is the language code; each one has an `l10n/app_<code>.arb`.
enum AppLanguage {
  en('English'),
  de('German'),
  fr('French'),
  es('Spanish'),
  it('Italian');

  const AppLanguage(this.englishName);

  /// For the instructions of the AI. The user reads `languageName` of the ARB files.
  final String englishName;
}
