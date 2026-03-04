class CrisisContactModel {
  const CrisisContactModel({
    required this.name,
    this.description,
    this.phone,
    this.country,
    required this.type,
  });

  factory CrisisContactModel.fromJson(Map<String, dynamic> json) {
    return CrisisContactModel(
      name: json['name'] as String,
      description: json['description'] as String?,
      phone: json['phone'] as String?,
      country: json['country'] as String?,
      type: json['type'] as String,
    );
  }

  final String name;
  final String? description;
  final String? phone;
  final String? country;
  final String type;
}

class CrisisPayloadModel {
  const CrisisPayloadModel({
    required this.breathingDuration,
    required this.immediateSteps,
    required this.groundingSteps,
    required this.personalCopingSteps,
    required this.emergencyMessageTemplate,
    required this.contacts,
  });

  factory CrisisPayloadModel.fromJson(Map<String, dynamic> json) {
    final contacts = json['contacts'] as List<dynamic>? ?? [];
    return CrisisPayloadModel(
      breathingDuration: json['breathing_duration'] as int? ?? 90,
      immediateSteps:
          (json['immediate_steps'] as List<dynamic>? ?? []).cast<String>(),
      groundingSteps:
          (json['grounding_steps'] as List<dynamic>? ?? []).cast<String>(),
      personalCopingSteps:
          (json['personal_coping_steps'] as List<dynamic>? ?? [])
              .cast<String>(),
      emergencyMessageTemplate:
          json['emergency_message_template'] as String? ?? '',
      contacts: contacts
          .map((item) =>
              CrisisContactModel.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  final int breathingDuration;
  final List<String> immediateSteps;
  final List<String> groundingSteps;
  final List<String> personalCopingSteps;
  final String emergencyMessageTemplate;
  final List<CrisisContactModel> contacts;
}
