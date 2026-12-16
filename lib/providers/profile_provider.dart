import 'package:flutter/foundation.dart';

import '../models/user_stats.dart';
import '../services/api/profile_api.dart';

/// Learning statistics and preferences of the signed-in user.
///
/// Changes return `true` on success so the screen can show a message.
class ProfileProvider extends ChangeNotifier {
  ProfileProvider({ProfileApi? api}) : _api = api ?? RestProfileApi();

  final ProfileApi _api;

  UserStats _stats = const UserStats();
  bool _isLoading = false;
  bool _isSaving = false;
  String? _error;

  UserStats get stats => _stats;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get error => _error;

  Future<void> loadStats() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _stats = UserStats.fromJson(await _api.getStats());
    } catch (e) {
      debugPrint('Could not load stats: $e');
      _error = 'Не удалось загрузить статистику';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> setLanguage(String language) => _save(() async {
    await _api.updatePreferences(language: language);
    _stats = _stats.copyWith(language: language);
  });

  Future<bool> setLevel(String level) => _save(() async {
    await _api.updatePreferences(level: level);
    _stats = _stats.copyWith(level: level);
  });

  Future<bool> updateName({String? firstName, String? lastName}) =>
      _save(() => _api.updateName(firstName: firstName, lastName: lastName));

  Future<bool> uploadPhoto(List<int> bytes, String filename) =>
      _save(() => _api.uploadPhoto(bytes, filename));

  Future<bool> _save(Future<void> Function() action) async {
    _isSaving = true;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (e) {
      debugPrint('Could not save the profile: $e');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
