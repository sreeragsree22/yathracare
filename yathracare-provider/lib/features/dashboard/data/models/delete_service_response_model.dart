class DeleteServiceResponse {
  final bool success;
  final String message;
  final String? deletedServiceId;
  final String? categorySlug;
  final int? remainingServicesCount;
  final Map<String, dynamic>? errors;

  bool get isSuccess => success;

  String? get errorDisplayMessage {
    if (errors != null && errors!.isNotEmpty) {
      final firstVal = errors!.values.first;
      if (firstVal is List && firstVal.isNotEmpty) {
        return firstVal.first.toString();
      }
      return firstVal.toString();
    }
    if (message.isNotEmpty) return message;
    return null;
  }

  const DeleteServiceResponse({
    required this.success,
    required this.message,
    this.deletedServiceId,
    this.categorySlug,
    this.remainingServicesCount,
    this.errors,
  });

  factory DeleteServiceResponse.fromJson(Map<String, dynamic> json) {
    String? srvId;
    String? catSlug;
    int? count;

    if (json['data'] is Map<String, dynamic>) {
      final data = json['data'] as Map<String, dynamic>;
      srvId = data['deleted_service_id']?.toString() ?? data['id']?.toString();
      catSlug = data['category_slug']?.toString() ?? data['category']?.toString();
      if (data['remaining_services_count'] is num) {
        count = (data['remaining_services_count'] as num).toInt();
      }
    }

    Map<String, dynamic>? errs;
    if (json['errors'] is Map<String, dynamic>) {
      errs = json['errors'] as Map<String, dynamic>;
    }

    return DeleteServiceResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      deletedServiceId: srvId,
      categorySlug: catSlug,
      remainingServicesCount: count,
      errors: errs,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      if (deletedServiceId != null || categorySlug != null || remainingServicesCount != null)
        'data': {
          if (deletedServiceId != null) 'deleted_service_id': deletedServiceId,
          if (categorySlug != null) 'category_slug': categorySlug,
          if (remainingServicesCount != null) 'remaining_services_count': remainingServicesCount,
        },
      if (errors != null) 'errors': errors,
    };
  }
}
