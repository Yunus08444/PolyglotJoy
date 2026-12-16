import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Text sizes offered in the settings, applied to the whole app.
enum TextSize {
  small('Маленький', 0.9),
  medium('Средний', 1.0),
  large('Большой', 1.15);

  const TextSize(this.label, this.scale);

  final String label;
  final double scale;
}

/// Device-only preferences, stored in SharedPreferences.
class SettingsProvider extends ChangeNotifier {
  static const textSizeKey = 'fontSize';

  TextSize _textSize = TextSize.medium;

  TextSize get textSize => _textSize;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(textSizeKey);
    _textSize = TextSize.values.firstWhere(
      (size) => size.label == saved,
      orElse: () => TextSize.medium,
    );
    notifyListeners();
  }

  Future<void> setTextSize(TextSize size) async {
    if (size == _textSize) return;
    _textSize = size;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(textSizeKey, size.label);
  }

  Future<void> reset() => setTextSize(TextSize.medium);
}
