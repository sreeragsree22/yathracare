import 'package:yathracare_provider/features/onboarding/data/models/branch_model.dart';

/// Response received from POST /api/provider/branches/{id}/primary
class PromoteBranchResponse {
  final bool success;
  final String message;
  final BranchModel? branch;
  final Map<String, dynamic>? errors;

  const PromoteBranchResponse({
    required this.success,
    required this.message,
    this.branch,
    this.errors,
  });

  factory PromoteBranchResponse.fromJson(Map<String, dynamic> json) {
    BranchModel? parsedBranch;
    if (json['data'] is Map<String, dynamic>) {
      parsedBranch = BranchModel.fromJson(json['data'] as Map<String, dynamic>);
    }

    Map<String, dynamic>? parsedErrors;
    if (json['errors'] is Map<String, dynamic>) {
      parsedErrors = json['errors'] as Map<String, dynamic>;
    }

    return PromoteBranchResponse(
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

/// Response received from DELETE /api/provider/branches/{id}
class DeleteBranchResponse {
  final bool success;
  final String message;
  final List<BranchModel> remainingBranches;
  final Map<String, dynamic>? errors;

  const DeleteBranchResponse({
    required this.success,
    required this.message,
    this.remainingBranches = const [],
    this.errors,
  });

  factory DeleteBranchResponse.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? parsedErrors;
    if (json['errors'] is Map<String, dynamic>) {
      parsedErrors = json['errors'] as Map<String, dynamic>;
    }

    final List<BranchModel> branches = [];
    final rawData = json['data'];
    dynamic rawRemaining;
    if (rawData is Map<String, dynamic>) {
      rawRemaining = rawData['remaining_branches'] ?? rawData['branches'];
    } else if (json['remaining_branches'] != null) {
      rawRemaining = json['remaining_branches'];
    }
    if (rawRemaining is List) {
      for (final item in rawRemaining) {
        if (item is Map<String, dynamic>) {
          branches.add(BranchModel.fromJson(item));
        }
      }
    }

    return DeleteBranchResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      remainingBranches: branches,
      errors: parsedErrors,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      if (remainingBranches.isNotEmpty)
        'data': {
          'remaining_branches': remainingBranches.map((b) => b.toJson()).toList(),
        },
      if (errors != null) 'errors': errors,
    };
  }
}

