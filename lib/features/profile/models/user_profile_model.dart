class UserProfileModel {
  final String uid;
  final String name;
  final String email;
  final String stomachCondition;
  final List<String> foodTriggers;
  final String specialNote;

  const UserProfileModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.stomachCondition,
    required this.foodTriggers,
    required this.specialNote,
  });

  factory UserProfileModel.fromMap(String uid, Map<String, dynamic>? map) {
    final data = map ?? {};
    return UserProfileModel(
      uid: uid,
      name: (data['name'] ?? '').toString(),
      email: (data['email'] ?? '').toString(),
      stomachCondition: (data['stomachCondition'] ?? '').toString(),
      foodTriggers: data['foodTriggers'] != null
          ? List<String>.from(data['foodTriggers'])
          : const [],
      specialNote: (data['specialNote'] ?? '').toString(),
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