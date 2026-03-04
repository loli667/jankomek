class PlanDayModel {
  const PlanDayModel({
    required this.day,
    required this.title,
    required this.description,
    required this.action,
  });

  factory PlanDayModel.fromJson(Map<String, dynamic> json) {
    return PlanDayModel(
      day: json['day'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      action: json['action'] as String,
    );
  }

  final int day;
  final String title;
  final String description;
  final String action;
}

class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    this.fullName,
    this.age,
    this.emergencyPhone,
    this.onboardingCompleted = false,
    this.focusAreas = const [],
    this.supportGoals = const [],
    this.preferredCheckInTime,
    this.copingStrategies = const [],
    this.personalPlan = const [],
    this.privacyVersion,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final planItems = json['personal_plan'] as List<dynamic>? ?? [];
    return UserModel(
      id: json['id'] as int,
      email: json['email'] as String,
      fullName: json['full_name'] as String?,
      age: json['age'] as int?,
      emergencyPhone: json['emergency_phone'] as String?,
      onboardingCompleted: json['onboarding_completed'] as bool? ?? false,
      focusAreas: (json['focus_areas'] as List<dynamic>? ?? []).cast<String>(),
      supportGoals:
          (json['support_goals'] as List<dynamic>? ?? []).cast<String>(),
      preferredCheckInTime: json['preferred_check_in_time'] as String?,
      copingStrategies:
          (json['coping_strategies'] as List<dynamic>? ?? []).cast<String>(),
      personalPlan: planItems
          .map((item) => PlanDayModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      privacyVersion: json['privacy_version'] as String?,
    );
  }

  final int id;
  final String email;
  final String? fullName;
  final int? age;
  final String? emergencyPhone;
  final bool onboardingCompleted;
  final List<String> focusAreas;
  final List<String> supportGoals;
  final String? preferredCheckInTime;
  final List<String> copingStrategies;
  final List<PlanDayModel> personalPlan;
  final String? privacyVersion;
}
