class NotificationModel {
  final String id;
  final String title;
  final String time;
  final String description;
  final String actionText;
  final bool hasUnreadDot;
  final String iconType; // 'warning', 'fuel', 'workshop', 'info'
  final String? actionUrl;
  final DateTime? createdAt;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.time,
    required this.description,
    this.actionText = 'View Details',
    this.hasUnreadDot = false,
    this.iconType = 'info',
    this.actionUrl,
    this.createdAt,
  });

  bool get isRead => !hasUnreadDot;

  NotificationModel copyWith({
    String? id,
    String? title,
    String? time,
    String? description,
    String? actionText,
    bool? hasUnreadDot,
    String? iconType,
    String? actionUrl,
    DateTime? createdAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      time: time ?? this.time,
      description: description ?? this.description,
      actionText: actionText ?? this.actionText,
      hasUnreadDot: hasUnreadDot ?? this.hasUnreadDot,
      iconType: iconType ?? this.iconType,
      actionUrl: actionUrl ?? this.actionUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic val) {
      if (val == null) return null;
      if (val is DateTime) return val;
      return DateTime.tryParse(val.toString());
    }

    final id = json['id']?.toString() ?? '';

    // In Laravel database notifications, fields are often stored in a nested "data" map
    final nestedData = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : (json['data'] is Map ? Map<String, dynamic>.from(json['data'] as Map) : null);

    final title = json['title']?.toString() ??
        nestedData?['title']?.toString() ??
        'Notification';
    final desc = json['message']?.toString() ??
        json['description']?.toString() ??
        json['body']?.toString() ??
        nestedData?['message']?.toString() ??
        nestedData?['description']?.toString() ??
        nestedData?['body']?.toString() ??
        '';
    final isRead = json['is_read'] == true ||
        json['is_read'] == 1 ||
        json['is_read'] == '1' ||
        json['read_at'] != null ||
        nestedData?['is_read'] == true;
    final iconType = json['type']?.toString().toLowerCase() ??
        json['icon_type']?.toString().toLowerCase() ??
        nestedData?['type']?.toString().toLowerCase() ??
        'info';
    final actionText = json['action_text']?.toString() ??
        nestedData?['action_text']?.toString() ??
        'View Details';
    final actionUrl = json['action_url']?.toString() ??
        json['url']?.toString() ??
        nestedData?['action_url']?.toString() ??
        nestedData?['url']?.toString();
    final dt = parseDate(json['created_at'] ?? nestedData?['created_at']);
    final timeStr = json['time']?.toString() ??
        nestedData?['time']?.toString() ??
        (dt != null ? '${dt.day}/${dt.month} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}' : 'Just now');

    return NotificationModel(
      id: id,
      title: title,
      time: timeStr,
      description: desc,
      actionText: actionText,
      hasUnreadDot: !isRead,
      iconType: iconType,
      actionUrl: actionUrl,
      createdAt: dt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'is_read': !hasUnreadDot,
    'type': iconType,
    if (actionUrl != null) 'action_url': actionUrl,
  };
}
