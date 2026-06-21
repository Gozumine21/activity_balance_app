enum ActivityIntensity {
  light,
  moderate,
  vigorous;

  /// METs(運動強度の代表値)。
  double get met {
    switch (this) {
      case ActivityIntensity.light:
        return 3.0;
      case ActivityIntensity.moderate:
        return 5.0;
      case ActivityIntensity.vigorous:
        return 8.0;
    }
  }

  String get label {
    switch (this) {
      case ActivityIntensity.light:
        return '軽い(散歩など)';
      case ActivityIntensity.moderate:
        return '普通(早歩き・軽い運動)';
      case ActivityIntensity.vigorous:
        return '激しい(ランニングなど)';
    }
  }
}
