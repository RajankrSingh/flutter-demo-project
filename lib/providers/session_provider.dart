import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';

const _kUserName = 'session_user_display_name';
const _kIsGuest = 'session_is_guest';
const _kCompleted = 'session_completed_onboarding';

class SessionProvider extends ChangeNotifier {
  SessionProvider();

  bool _ready = false;
  bool _completedOnboarding = false;
  AppUser? _user;

  bool get isReady => _ready;
  bool get hasCompletedOnboarding => _completedOnboarding;
  AppUser? get user => _user;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _completedOnboarding = prefs.getBool(_kCompleted) ?? false;
    final name = prefs.getString(_kUserName);
    final guest = prefs.getBool(_kIsGuest) ?? false;
    if (_completedOnboarding && name != null && name.isNotEmpty) {
      _user = AppUser(
        displayName: name,
        mode: guest ? AuthMode.guest : AuthMode.signedIn,
      );
    } else {
      _user = null;
    }
    _ready = true;
    notifyListeners();
  }

  Future<void> signInDemo(String name) async {
    final trimmed = name.trim();
    final display = trimmed.isEmpty ? 'Demo user' : trimmed;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kCompleted, true);
    await prefs.setBool(_kIsGuest, false);
    await prefs.setString(_kUserName, display);
    _completedOnboarding = true;
    _user = AppUser(displayName: display, mode: AuthMode.signedIn);
    notifyListeners();
  }

  Future<void> skipAsGuest() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kCompleted, true);
    await prefs.setBool(_kIsGuest, true);
    await prefs.setString(_kUserName, AppUser.guest.displayName);
    _completedOnboarding = true;
    _user = AppUser.guest;
    notifyListeners();
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kCompleted);
    await prefs.remove(_kIsGuest);
    await prefs.remove(_kUserName);
    _completedOnboarding = false;
    _user = null;
    notifyListeners();
  }
}
