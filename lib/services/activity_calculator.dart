import '../models/activity_intensity.dart';
import '../models/user_profile.dart';

class ActivityResult {
  final double consumedCalories;
  final double remainingCalories;
  final double remainingMinutes;
  final double sleepFactor;

  const ActivityResult({
    required this.consumedCalories,
    required this.remainingCalories,
    required this.remainingMinutes,
    required this.sleepFactor,
  });

  bool get isDeficit => remainingCalories <= 0;
}

class ActivityCalculator {
  /// 推奨睡眠時間(7-8時間)を基準にした活動効率係数。
  static double sleepFactor(double sleepHours) {
    if (sleepHours >= 7) return 1.0;
    if (sleepHours >= 6) return 0.9;
    if (sleepHours >= 5) return 0.8;
    if (sleepHours >= 4) return 0.7;
    return 0.6;
  }

  /// MET値・体重・運動時間(分)から消費カロリー(kcal)を算出。
  static double exerciseCalories({
    required ActivityIntensity intensity,
    required double weightKg,
    required double exerciseMinutes,
  }) {
    return intensity.met * 3.5 * weightKg / 200 * exerciseMinutes;
  }

  static ActivityResult calculate({
    required UserProfile profile,
    required double intakeCalories,
    required double sleepHours,
    required double exerciseMinutes,
    required ActivityIntensity intensity,
  }) {
    final exerciseKcal = exerciseCalories(
      intensity: intensity,
      weightKg: profile.weightKg,
      exerciseMinutes: exerciseMinutes,
    );
    final consumed = profile.bmr + exerciseKcal;
    final remainingCalories = intakeCalories - consumed;
    final factor = sleepFactor(sleepHours);

    final kcalPerMinute = intensity.met * 3.5 * profile.weightKg / 200;
    final remainingMinutes = remainingCalories <= 0
        ? 0.0
        : (remainingCalories / kcalPerMinute) * factor;

    return ActivityResult(
      consumedCalories: consumed,
      remainingCalories: remainingCalories,
      remainingMinutes: remainingMinutes,
      sleepFactor: factor,
    );
  }
}
