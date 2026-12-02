class NotificationPreferencesModel {
  final bool pushEnabled;
  final bool smsEnabled;
  final bool emailEnabled;
  final bool promotionalEnabled;
  final bool serviceUpdatesEnabled;

  const NotificationPreferencesModel({
    this.pushEnabled = true,
    this.smsEnabled = true,
    this.emailEnabled = true,
    this.promotionalEnabled = false,
    this.serviceUpdatesEnabled = true,
  });

  NotificationPreferencesModel copyWith({
    bool? pushEnabled,
    bool? smsEnabled,
    bool? emailEnabled,
    bool? promotionalEnabled,
    bool? serviceUpdatesEnabled,
  }) {
    return NotificationPreferencesModel(
      pushEnabled: pushEnabled ?? this.pushEnabled,
      smsEnabled: smsEnabled ?? this.smsEnabled,
      emailEnabled: emailEnabled ?? this.emailEnabled,
      promotionalEnabled: promotionalEnabled ?? this.promotionalEnabled,
      serviceUpdatesEnabled: serviceUpdatesEnabled ?? this.serviceUpdatesEnabled,
    );
  }

  factory NotificationPreferencesModel.fromJson(Map<String, dynamic> json) {
    bool parseBool(dynamic val, {bool defaultVal = false}) {
      if (val == null) return defaultVal;
      if (val is bool) return val;
      if (val is num) return val == 1;
      final str = val.toString().toLowerCase().trim();
      return str == '1' || str == 'true';
    }

    return NotificationPreferencesModel(
      pushEnabled: parseBool(json['push_enabled'] ?? json['push'], defaultVal: true),
      smsEnabled: parseBool(json['sms_enabled'] ?? json['sms'], defaultVal: true),
      emailEnabled: parseBool(json['email_enabled'] ?? json['email'], defaultVal: true),
      promotionalEnabled: parseBool(json['promotional_enabled'] ?? json['promotions'], defaultVal: false),
      serviceUpdatesEnabled: parseBool(json['service_updates_enabled'] ?? json['service_updates'], defaultVal: true),
    );
  }

  Map<String, dynamic> toJson() => {
    'push_enabled': pushEnabled,
    'sms_enabled': smsEnabled,
    'email_enabled': emailEnabled,
    'promotional_enabled': promotionalEnabled,
    'service_updates_enabled': serviceUpdatesEnabled,
  };
}
