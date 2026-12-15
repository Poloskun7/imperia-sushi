import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';

enum LegalDocument {
  privacy,
  consent;

  String title(AppLocalizations strings) => switch (this) {
    privacy => strings.privacyPolicy,
    consent => strings.dataConsent,
  };

  String body(AppLocalizations strings) => switch (this) {
    privacy => strings.privacyBody,
    consent => strings.consentBody,
  };

  Future<void> open(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title(strings)),
        scrollable: true,
        content: SelectableText(body(strings)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(strings.close),
          ),
        ],
      ),
    );
  }
}
