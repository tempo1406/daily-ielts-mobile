import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class OnboardingStorage {
  bool hasSeenOnboarding();
  Future<void> setHasSeenOnboarding(bool value);
}

@LazySingleton(as: OnboardingStorage)
class LandingPageStorageImpl implements OnboardingStorage {
  final SharedPreferences _sharedPreferences;

  LandingPageStorageImpl(this._sharedPreferences);

  @override
  bool hasSeenOnboarding() {
    return _sharedPreferences.getBool("has_seen_onboarding") ?? false;
  }

  @override
  Future<void> setHasSeenOnboarding(bool value) async {
    await _sharedPreferences.setBool("has_seen_onboarding", value);
  }
}
