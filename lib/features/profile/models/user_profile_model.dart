class UserProfileModel {
  final String uid;
  final String name;
  final String occupation;
  final String age;
  final String stomachCondition;
  final List<String> foodTriggers;
  final String specialNote;

  const UserProfileModel({
    required this.uid,
    required this.name,
    required this.occupation,
    required this.age,
    required this.stomachCondition,
    required this.foodTriggers,
    required this.specialNote,
  });

  factory UserProfileModel.fromMap(String uid, Map<String, dynamic>? map) {
    final data = map ?? {};
    return UserProfileModel(
      uid: uid,
      name: (data['name'] ?? 'Kinan').toString(),
      occupation: (data['occupation'] ?? 'Pelajar').toString(),
      age: (data['age'] ?? '19').toString(),
      stomachCondition:
          (data['stomachCondition'] ?? 'Maag / Gastritis').toString(),
      foodTriggers: List<String>.from(
        data['foodTriggers'] ?? ['Kopi Susu', 'Gorengan', 'Pedas'],
      ),
      specialNote: (data['specialNote'] ??
              'Mual kalau minum kopi saat perut kosong')
          .toString(),
    );
  }
}

class ScanStatsModel {
  final int suitable;
  final int caution;
  final int unevaluated;

  const ScanStatsModel({
    required this.suitable,
    required this.caution,
    required this.unevaluated,
  });
}