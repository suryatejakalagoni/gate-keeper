import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/usage_stat.dart';

class StorageService {
  static const String _guardedAppsKey = 'guarded_apps';
  static const String _statsBoxName = 'stats';
  late SharedPreferences _prefs;
  late Box _statsBox;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await Hive.initFlutter();
    _statsBox = await Hive.openBox(_statsBoxName);
  }

  List<String> getGuardedApps() {
    final String? jsonStr = _prefs.getString(_guardedAppsKey);
    if (jsonStr == null) return [];
    final List<dynamic> decoded = jsonDecode(jsonStr);
    return decoded.cast<String>();
  }

  Future<void> setGuardedApp(String packageName, bool isEnabled) async {
    final List<String> current = getGuardedApps();
    if (isEnabled && !current.contains(packageName)) {
      current.add(packageName);
    } else if (!isEnabled) {
      current.remove(packageName);
    }
    await _prefs.setString(_guardedAppsKey, jsonEncode(current));
  }

  bool isAppGuarded(String packageName) {
    return getGuardedApps().contains(packageName);
  }

  String? getCustomMessage(String packageName) {
    return _prefs.getString('message_$packageName');
  }

  Future<void> setCustomMessage(String packageName, String message) async {
    if (message.isEmpty) {
      await _prefs.remove('message_$packageName');
    } else {
      await _prefs.setString('message_$packageName', message);
    }
  }

  String getExitButtonText(String packageName) {
    return _prefs.getString('exit_text_$packageName') ?? 'Exit';
  }

  Future<void> setExitButtonText(String packageName, String text) async {
    if (text.isEmpty || text == 'Exit') {
      await _prefs.remove('exit_text_$packageName');
    } else {
      await _prefs.setString('exit_text_$packageName', text);
    }
  }

  String getContinueButtonText(String packageName) {
    return _prefs.getString('continue_text_$packageName') ?? 'Continue';
  }

  Future<void> setContinueButtonText(String packageName, String text) async {
    if (text.isEmpty || text == 'Continue') {
      await _prefs.remove('continue_text_$packageName');
    } else {
      await _prefs.setString('continue_text_$packageName', text);
    }
  }

  UsageStat getAppStats(String packageName) {
    final Map<dynamic, dynamic>? data = _statsBox.get(packageName);
    if (data == null) return UsageStat.empty();
    return UsageStat.fromMap(data);
  }

  Future<void> recordExit(String packageName) async {
    final UsageStat current = getAppStats(packageName);
    final String today = DateTime.now().toIso8601String().split('T').first;
    
    final Map<String, int> daily = Map.from(current.dailyAttempts);
    daily[today] = (daily[today] ?? 0) + 1;

    final updated = UsageStat(
      exitCount: current.exitCount + 1,
      continueCount: current.continueCount,
      dailyAttempts: daily,
    );
    await _statsBox.put(packageName, updated.toMap());
  }

  Future<void> recordContinue(String packageName) async {
    final UsageStat current = getAppStats(packageName);
    final String today = DateTime.now().toIso8601String().split('T').first;
    
    final Map<String, int> daily = Map.from(current.dailyAttempts);
    daily[today] = (daily[today] ?? 0) + 1;

    final updated = UsageStat(
      exitCount: current.exitCount,
      continueCount: current.continueCount + 1,
      dailyAttempts: daily,
    );
    await _statsBox.put(packageName, updated.toMap());
  }

  Future<void> resetStats(String packageName) async {
    await _statsBox.delete(packageName);
  }
}