import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tac_toe/constants/settings.dart';

void main() {
  test('Markline app name branding', () {
    expect(AppSettings.appName, 'Markline');
  });
}
