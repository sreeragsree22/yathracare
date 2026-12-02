import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';

/// Response received from POST /api/provider/branches
class CreateBranchResponse {
  final bool success;
  final String message;
  final BranchModel? branch;
  final Map<String, dynamic>? errors;

  const CreateBranchResponse({
    required this.success,
    required this.message,
    this.branch,
    this.errors,
  });

  factory CreateBranchResponse.fromJson(Map<String, dynamic> json) {
    BranchModel? parsedBranch;
    if (json['data'] is Map<String, dynamic>) {
      parsedBranch = BranchModel.fromJson(json['data'] as Map<String, dynamic>);
    }

    Map<String, dynamic>? parsedErrors;
    if (json['errors'] is Map<String, dynamic>) {
      parsedErrors = json['errors'] as Map<String, dynamic>;
    }

    return CreateBranchResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      branch: parsedBranch,
      errors: parsedErrors,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      if (branch != null) 'data': branch!.toJson(),
      if (errors != null) 'errors': errors,
    };
  }
}
