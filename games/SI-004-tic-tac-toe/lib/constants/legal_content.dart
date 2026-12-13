import 'package:tic_tac_toe/constants/settings.dart';

enum LegalContactType { email, phone, responseTime }

class LegalContactItem {
  final LegalContactType type;
  final String label;
  final String value;

  const LegalContactItem({
    required this.type,
    required this.label,
    required this.value,
  });
}

class LegalInfoPage {
  final String titleKey;
  final String body;
  final List<LegalContactItem> contactItems;

  const LegalInfoPage({
    required this.titleKey,
    required this.body,
    this.contactItems = const [],
  });
}

/// Static text shown on LegalInfoScreen. Edit here to update app-side copy
/// for Contact Us, About Us, Terms & Conditions, and Privacy Policy.
class LegalContent {
  LegalContent._();

  static const LegalInfoPage contactUs = LegalInfoPage(
    titleKey: 'contactUs',
    body:
        'For support about ${AppSettings.appName}, contact the publisher below. '
        'The phone number is provided for support contact only.',
    contactItems: [
      LegalContactItem(
        type: LegalContactType.email,
        label: 'Email',
        value: AppSettings.supportEmail,
      ),
      LegalContactItem(
        type: LegalContactType.phone,
        label: 'Phone',
        value: AppSettings.supportPhone,
      ),
    ],
  );

  static const LegalInfoPage aboutUs = LegalInfoPage(
    titleKey: 'aboutUs',
    body: '''
Welcome to ${AppSettings.appName}.

Publisher: ${AppSettings.publisherName}
Offline play: local AI and pass-and-play. Online/cloud features stay disabled until an owner-controlled backend is confirmed.
''',
  );

  static const LegalInfoPage termsAndConditions = LegalInfoPage(
    titleKey: 'termsAndConditions',
    body: '''
Terms of Use — ${AppSettings.appName}

By using this app you agree to play fairly and not misuse the service. The game is provided as-is for entertainment. Optional advertising may appear via Google AdMob. In-app purchases, if enabled later under an owner-controlled store listing, are subject to Google Play’s payment terms.

Publisher: ${AppSettings.publisherName}
Support: ${AppSettings.supportEmail}
''',
  );

  static const LegalInfoPage privacyPolicy = LegalInfoPage(
    titleKey: 'privacyPolicy',
    body: '''
Privacy Policy — ${AppSettings.appName}

Publisher: ${AppSettings.publisherName}
Email: ${AppSettings.supportEmail}

What this offline build does:
- Stores local preferences on device (guest/language/sound/settings).
- May load Google AdMob ads. While production ads are not confirmed for live serving, the app requests Google sample/test ad units. AdMob may process advertising identifiers and standard ad-request data when ads load.
- Does not initialize Firebase Auth, Realtime Database, Storage, or App Check while offline mode is enabled.

Full privacy policy: ${AppSettings.privacyPolicyUrl}

Contact ${AppSettings.supportEmail} for privacy questions. Phone support: ${AppSettings.supportPhone}.
''',
  );
}
