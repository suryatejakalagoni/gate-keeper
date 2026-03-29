import 'package:flutter/services.dart';

class AppAccessibilityService {
  static const MethodChannel _channel = MethodChannel('com.example.gatekeeper/accessibility');

  Future<bool> isAccessibilityServiceEnabled() async {
    try {
      final bool result = await _channel.invokeMethod('isAccessibilityEnabled');
      return result;
    } on PlatformException {
      return false;
    }
  }

  Future<void> openAccessibilitySettings() async {
    try {
      await _channel.invokeMethod('openAccessibilitySettings');
    } on PlatformException catch (e) {
      print("Failed to open settings: '${e.message}'.");
    }
  }

  Future<bool> hasUsageStatsPermission() async {
    try {
      final bool result = await _channel.invokeMethod('hasUsageStatsPermission');
      return result;
    } on PlatformException {
      return false;
    }
  }

  Future<void> openUsageStatsSettings() async {
    try {
      await _channel.invokeMethod('openUsageStatsSettings');
    } on PlatformException {
      // ignore
    }
  }
}