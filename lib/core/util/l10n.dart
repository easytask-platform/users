import 'package:flutter/widgets.dart';

import 'package:users/l10n/app_localizations.dart';

/// Shorthand: `context.l10n.loginTitle` instead of `AppLocalizations.of(...)`.
extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
