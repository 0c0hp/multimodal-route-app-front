import 'package:flutter/foundation.dart';
import '../data/models/user_preferences.dart';
import '../data/repositories/user_repository.dart';

class UserPreferencesProvider with ChangeNotifier {
  final UserRepository repository;
  
  UserPreferences _preferences = UserPreferences();
  bool _isLoading = false;
  String? _error;
  
  UserPreferencesProvider(this.repository) {
    loadPreferences();
  }

  UserPreferences get preferences => _preferences;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadPreferences() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _preferences = await repository.getPreferences();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ 닉네임 업데이트
  Future<void> updateNickname(String nickname) async {
    _preferences = _preferences.copyWith(nickname: nickname);
    await _savePreferences();
  }

  // ✅ 집 주소 업데이트
  Future<void> updateHomeAddress(String? address) async {
    _preferences = _preferences.copyWith(homeAddress: address);
    await _savePreferences();
  }

  // ✅ 회사 주소 업데이트
  Future<void> updateWorkAddress(String? address) async {
    _preferences = _preferences.copyWith(workAddress: address);
    await _savePreferences();
  }

  Future<void> updateDefaultMode(String mode) async {
    _preferences = _preferences.copyWith(defaultMode: mode);
    await _savePreferences();
  }

  Future<void> updateMaxTransfers(int maxTransfers) async {
    _preferences = _preferences.copyWith(maxTransfers: maxTransfers);
    await _savePreferences();
  }

  Future<void> updateMaxWalkMinutes(int maxWalkMinutes) async {
    _preferences = _preferences.copyWith(maxWalkMinutes: maxWalkMinutes);
    await _savePreferences();
  }

  Future<void> updateDepartureNotification(bool enabled) async {
    _preferences = _preferences.copyWith(departureNotification: enabled);
    await _savePreferences();
  }

  Future<void> updateVoiceGuidance(bool enabled) async {
    _preferences = _preferences.copyWith(voiceGuidance: enabled);
    await _savePreferences();
  }

  Future<void> _savePreferences() async {
    try {
      await repository.updatePreferences(_preferences);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}