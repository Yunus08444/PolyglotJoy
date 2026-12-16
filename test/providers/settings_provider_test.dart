import 'package:flutter_test/flutter_test.dart';
import 'package:polyglot/providers/settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('defaults to the medium text size', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsProvider();

    await settings.load();

    expect(settings.textSize, TextSize.medium);
  });

  test('remembers the chosen size between launches', () async {
    SharedPreferences.setMockInitialValues({});
    await SettingsProvider().setTextSize(TextSize.large);

    final relaunched = SettingsProvider();
    await relaunched.load();

    expect(relaunched.textSize, TextSize.large);
  });

  test('reset goes back to the default', () async {
    SharedPreferences.setMockInitialValues({
      SettingsProvider.textSizeKey: TextSize.small.label,
    });
    final settings = SettingsProvider();
    await settings.load();

    await settings.reset();

    expect(settings.textSize, TextSize.medium);
  });
}
