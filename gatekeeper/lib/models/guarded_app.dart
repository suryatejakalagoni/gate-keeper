import 'dart:typed_data';

class GuardedApp {
  final String packageName;
  final String label;
  final Uint8List? icon;
  final bool isEnabled;
  final String? customMessage;
  final String? exitButtonText;
  final String? continueButtonText;
  final int exitCount;
  final int continueCount;

  GuardedApp({
    required this.packageName,
    required this.label,
    this.icon,
    this.isEnabled = false,
    this.customMessage,
    this.exitButtonText,
    this.continueButtonText,
    this.exitCount = 0,
    this.continueCount = 0,
  });

  GuardedApp copyWith({
    String? packageName,
    String? label,
    Uint8List? icon,
    bool? isEnabled,
    String? customMessage,
    String? exitButtonText,
    String? continueButtonText,
    int? exitCount,
    int? continueCount,
  }) {
    return GuardedApp(
      packageName: packageName ?? this.packageName,
      label: label ?? this.label,
      icon: icon ?? this.icon,
      isEnabled: isEnabled ?? this.isEnabled,
      customMessage: customMessage ?? this.customMessage,
      exitButtonText: exitButtonText ?? this.exitButtonText,
      continueButtonText: continueButtonText ?? this.continueButtonText,
      exitCount: exitCount ?? this.exitCount,
      continueCount: continueCount ?? this.continueCount,
    );
  }
}