import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../core/settings/domain/app_language.dart';
import 'gen/app_localizations.g.dart';

export 'gen/app_localizations.g.dart' show AppLocalizations;

/// All texts of the app in the current language.
///
/// One accessor for everything: widgets, notifications, error messages. [L10nScope] keeps it in step with the locale of
/// the app and rebuilds all open screens after a change. `domain/` stays free of it.
AppLocalizations get l10n => L10n._texts;

abstract final class L10n {
  static AppLanguage _language = AppLanguage.en;
  static AppLocalizations _texts = lookupAppLocalizations(const Locale('en'));

  static AppLanguage get language => _language;

  /// English is en_GB: date pickers use dd/mm/yyyy and weeks start on Monday. The first one is the fallback.
  static List<Locale> get supportedLocales => [for (final l in AppLanguage.values) localeOf(l)];

  static Locale localeOf(AppLanguage l) => switch (l) {
    AppLanguage.en => const Locale('en', 'GB'),
    _ => Locale(l.name),
  };

  /// The app's language as a tag for the speech recognition. Takes the region of the phone when it has the same
  /// language ("de-AT"); [phone] are its languages, the preferred one first.
  static String speechLocale(List<Locale> phone) {
    for (final p in phone) {
      if (p.languageCode == _language.name && (p.countryCode ?? '').isNotEmpty) {
        return '${p.languageCode}-${p.countryCode}';
      }
    }
    final l = localeOf(_language);
    return '${l.languageCode}-${l.countryCode ?? l.languageCode.toUpperCase()}';
  }

  /// The name of [l] in [l] itself.
  static String nameOf(AppLanguage l) {
    final l10n = lookupAppLocalizations(Locale(l.name));
    return l10n.languageName;
  }

  /// Switches texts, dates and numbers. Called by [L10nScope].
  static void use(Locale locale) {
    _language = AppLanguage.values.asNameMap()[locale.languageCode] ?? AppLanguage.en;
    _texts = lookupAppLocalizations(Locale(_language.name));
    Intl.defaultLocale = _language == AppLanguage.en ? 'en_US' : _language.name;
  }
}

/// Sits right below the `MaterialApp`: applies its locale, and after a change rebuilds everything below, because texts
/// and formatted dates are read without a context. State (inputs, open screens) is kept.
class L10nScope extends StatefulWidget {
  const L10nScope({super.key, required this.child});
  final Widget child;

  @override
  State<L10nScope> createState() => _L10nScopeState();
}

class _L10nScopeState extends State<L10nScope> {
  Locale? _locale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (locale == _locale) return;
    final first = _locale == null;
    _locale = locale;
    L10n.use(locale);
    if (first) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) (context as Element).visitChildren(_rebuild);
    });
  }

  static void _rebuild(Element e) {
    e.markNeedsBuild();
    e.visitChildren(_rebuild);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
