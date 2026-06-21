enum Sex { male, female }

class UserProfile {
  final double weightKg;
  final double heightCm;
  final int age;
  final Sex sex;

  const UserProfile({
    required this.weightKg,
    required this.heightCm,
    required this.age,
    required this.sex,
  });

  /// Mifflin-St Jeor式による基礎代謝量(kcal/日)。
  double get bmr {
    final base = 10 * weightKg + 6.25 * heightCm - 5 * age;
    return sex == Sex.male ? base + 5 : base - 161;
  }

  Map<String, dynamic> toJson() => {
    'weightKg': weightKg,
    'heightCm': heightCm,
    'age': age,
    'sex': sex.name,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    weightKg: json['weightKg'] as double,
    heightCm: json['heightCm'] as double,
    age: json['age'] as int,
    sex: Sex.values.byName(json['sex'] as String),
  );
}
