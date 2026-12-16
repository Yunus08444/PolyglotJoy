import 'auth_service.dart';

/// What the profile screen needs from the server; faked in tests.
abstract class ProfileApi {
  Future<Map<String, dynamic>> getStats();
  Future<void> updateName({String? firstName, String? lastName});
  Future<void> updatePreferences({String? language, String? level});
  Future<void> uploadPhoto(List<int> bytes, String filename);
}

/// [ProfileApi] backed by the REST API.
class RestProfileApi implements ProfileApi {
  RestProfileApi([AuthService? service]) : _service = service ?? AuthService();

  final AuthService _service;

  @override
  Future<Map<String, dynamic>> getStats() => _service.getUserStats();

  @override
  Future<void> updateName({String? firstName, String? lastName}) =>
      _service.updateProfile(firstName: firstName, lastName: lastName);

  @override
  Future<void> updatePreferences({String? language, String? level}) =>
      _service.updatePreferences(currentLanguage: language, level: level);

  @override
  Future<void> uploadPhoto(List<int> bytes, String filename) =>
      _service.uploadProfilePhoto(bytes, filename);
}
