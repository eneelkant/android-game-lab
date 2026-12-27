import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tac_toe/constants/settings.dart';

void main() {
  test('Markline app name branding', () {
    expect(AppSettings.appName, 'Markline');
  });

  test('Bloopiverse branding: privacy policy URL is for the Markline game', () {
    // The URL encodes the game slug (si-004-markline) under the shared
    // android-game-lab host — that is the Bloopiverse family host.
    expect(
      AppSettings.privacyPolicyUrl.toLowerCase(),
      contains('markline'),
    );
  });

  test('Bloopiverse branding: at least one Bloop skin is registered', () {
    expect(AppSettings.skins.any((s) => s.name.contains('Bloop')), isTrue);
  });
}
