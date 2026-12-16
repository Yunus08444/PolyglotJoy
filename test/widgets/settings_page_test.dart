import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polyglot/pages/settings/settings_page.dart';
import 'package:polyglot/providers/settings_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('text size is chosen from a sheet', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsProvider();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: settings,
        child: const MaterialApp(home: SettingsPage()),
      ),
    );
    expect(find.text('Средний'), findsOneWidget);

    await tester.tap(find.byKey(const Key('text-size')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Большой'));
    await tester.pumpAndSettle();

    expect(settings.textSize, TextSize.large);
    expect(find.text('Большой'), findsOneWidget);
  });
}
