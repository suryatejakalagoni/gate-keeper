class UsageStat {
  final int exitCount;
  final int continueCount;
  final Map<String, int> dailyAttempts; // date formatted as yyyy-MM-dd

  UsageStat({
    required this.exitCount,
    required this.continueCount,
    required this.dailyAttempts,
  });

  factory UsageStat.empty() {
    return UsageStat(
      exitCount: 0,
      continueCount: 0,
      dailyAttempts: <String, int>{},
    );
  }

  factory UsageStat.fromMap(Map<dynamic, dynamic> map) {
    return UsageStat(
      exitCount: map['exitCount'] as int? ?? 0,
      continueCount: map['continueCount'] as int? ?? 0,
      dailyAttempts: Map<String, int>.from(map['dailyAttempts'] as Map? ?? {}),
    );
  }

  Map<dynamic, dynamic> toMap() {
    return {
      'exitCount': exitCount,
      'continueCount': continueCount,
      'dailyAttempts': dailyAttempts,
    };
  }
}