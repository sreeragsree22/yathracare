import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:yathracare_provider/core/auth/auth_session.dart';
import 'package:yathracare_provider/features/auth/data/models/user_model.dart';
import 'package:yathracare_provider/features/auth/presentation/screens/login_screen.dart';
import 'package:yathracare_provider/features/auth/presentation/screens/otp_screen.dart';
import 'package:yathracare_provider/features/mechanic/presentation/screens/mechanic_dashboard_screen.dart';
import 'package:yathracare_provider/features/mechanic/presentation/screens/mechanic_personal_info_screen.dart';
import 'package:yathracare_provider/features/mechanic/presentation/screens/mechanic_review_screen.dart';
import 'package:yathracare_provider/features/mechanic/presentation/screens/mechanic_specialization_screen.dart';
import 'package:yathracare_provider/features/mechanic/presentation/screens/mechanic_upload_documents_screen.dart';
import 'package:yathracare_provider/features/onboarding/business_details/presentation/screens/business_details_screen.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/business_type_screen.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/document_verification_screen.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/provider_profile_screen.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/services_photos_screen.dart';
import 'package:yathracare_provider/features/onboarding/presentation/screens/staff_availability_screen.dart';

import 'package:yathracare_provider/features/driver/presentation/screens/driver_dashboard_screen.dart';
import 'package:yathracare_provider/features/driver/presentation/screens/driver_personal_info_screen.dart';
import 'package:yathracare_provider/features/driver/presentation/screens/driver_review_screen.dart';
import 'package:yathracare_provider/features/driver/presentation/screens/driver_upload_documents_screen.dart';
import 'package:yathracare_provider/features/dashboard/data/models/service_item_model.dart';
import 'package:yathracare_provider/features/dashboard/presentation/screens/provider_dashboard_screen.dart';
import 'package:yathracare_provider/features/dashboard/testing/dev_dashboard_testing_screen.dart';
import 'package:yathracare_provider/features/notifications/presentation/screens/provider_notifications_screen.dart';
import 'package:yathracare_provider/features/branch_details/presentation/screens/branch_details_screen.dart';
import 'package:yathracare_provider/features/service_details/presentation/screens/service_details_screen.dart';
import 'package:yathracare_provider/features/sos/presentation/screens/provider_sos_screen.dart';

final class AppRouter {
  const AppRouter._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static const String login = '/login';
  static const String otp = '/otp';
  static const String dashboard = '/dashboard';
  static const String devDashboardTesting = '/dev/dashboard-testing';
  static const String notifications = '/notifications';
  static const String sos = '/sos';
  static const String businessType = '/business-type';
  static const String businessDetails = '/business-details';
  static const String servicesPhotos = '/services-photos';
  static const String staffAvailability = '/staff-availability';
  static const String documentVerification = '/document-verification';
  static const String providerProfile = '/provider-profile';
  static const String serviceDetails = '/service-details';
  static const String branchDetails = '/branch-details';

  // Dedicated Individual Mechanic Routes
  static const String mechanicPersonalInfo = '/mechanic/personal-info';
  static const String mechanicSpecialization = '/mechanic/specialization';
  static const String mechanicUploadDocuments = '/mechanic/upload-documents';
  static const String mechanicReview = '/mechanic/review';
  static const String mechanicDashboard = '/mechanic/dashboard';

  // Dedicated Individual Driver Routes
  static const String driverPersonalInfo = '/driver/personal-info';
  static const String driverUploadDocuments = '/driver/upload-documents';
  static const String driverReview = '/driver/review';
  static const String driverDashboard = '/driver/dashboard';

  /// Resolves the starting route based on saved session and provider status.
  static String resolveInitialRoute([ProviderDataModel? provider]) {
    if (!AuthSession.instance.isAuthenticated) {
      return login;
    }

    final effectiveProvider = provider ?? AuthSession.instance.provider;
    final status = effectiveProvider?.status.toUpperCase() ?? 'INCOMPLETE';
    final businessTypeStr =
        effectiveProvider?.businessType?.toLowerCase() ?? '';

    // If onboarding is active/completed/verified/approved/under_review:
    if (status == 'ACTIVE' ||
        status == 'VERIFIED' ||
        status == 'COMPLETED' ||
        status == 'APPROVED' ||
        status == 'UNDER_REVIEW') {
      if (businessTypeStr.contains('mechanic')) {
        return mechanicDashboard;
      } else if (businessTypeStr.contains('driver')) {
        return driverDashboard;
      } else {
        return dashboard;
      }
    }

    // If provider is in the middle of onboarding for a selected role:
    if (businessTypeStr.contains('mechanic')) {
      return mechanicPersonalInfo;
    } else if (businessTypeStr.contains('driver')) {
      return driverPersonalInfo;
    }

    // Default route for authenticated provider who has not completed onboarding
    return businessType;
  }

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );
      case otp:
        final mobile = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (_) => OtpScreen(mobileNumber: mobile),
          settings: settings,
        );
      case businessType:
        return MaterialPageRoute(
          builder: (_) => const BusinessTypeScreen(),
          settings: settings,
        );
      case businessDetails:
        return MaterialPageRoute(
          builder: (_) => const BusinessDetailsScreen(),
          settings: settings,
        );
      case servicesPhotos:
        return MaterialPageRoute(
          builder: (_) => const ServicesPhotosScreen(),
          settings: settings,
        );
      case staffAvailability:
        return MaterialPageRoute(
          builder: (_) => const StaffAvailabilityScreen(),
          settings: settings,
        );
      case documentVerification:
        return MaterialPageRoute(
          builder: (_) => const DocumentVerificationScreen(),
          settings: settings,
        );
      case providerProfile:
        String? catId;
        String? branchId;
        String? serviceId;
        bool showSubmit = false;
        bool isAddNew = false;
        if (settings.arguments is String) {
          catId = settings.arguments as String?;
        } else if (settings.arguments is Map) {
          final map = settings.arguments as Map;
          catId = map['initialServiceCategory'] as String? ??
              map['categoryId'] as String? ??
              map['category'] as String?;
          branchId = map['initialBranchId'] as String? ??
              map['branchId'] as String?;
          serviceId = map['serviceId'] as String?;
          showSubmit = map['showSubmitForApproval'] as bool? ?? false;
          isAddNew = map['isAddNewService'] as bool? ?? false;
        }
        return MaterialPageRoute(
          builder: (_) => ProviderProfileScreen(
            initialServiceCategory: catId,
            initialBranchId: branchId,
            serviceId: serviceId,
            showSubmitForApproval: showSubmit,
            isAddNewService: isAddNew,
          ),
          settings: settings,
        );
      case serviceDetails:
        String? srvId;
        String? catId;
        String? brId;
        ServiceItemModel? srvModel;
        if (settings.arguments is String) {
          srvId = settings.arguments as String;
        } else if (settings.arguments is Map) {
          final map = settings.arguments as Map;
          srvId = map['serviceId'] as String?;
          catId = map['categoryId'] as String?;
          brId = map['branchId'] as String?;
          if (map['service'] is ServiceItemModel) {
            srvModel = map['service'] as ServiceItemModel;
          }
        } else if (settings.arguments is ServiceItemModel) {
          final srv = settings.arguments as ServiceItemModel;
          srvId = srv.id;
          catId = srv.categorySlug.isNotEmpty ? srv.categorySlug : srv.category;
          brId = srv.branchId;
          srvModel = srv;
        }
        return MaterialPageRoute(
          builder: (_) => ServiceDetailsScreen(
            serviceId: srvId,
            categoryId: catId,
            branchId: brId,
            service: srvModel,
          ),
          settings: settings,
        );
      case branchDetails:
        String? branchId;
        if (settings.arguments is String) {
          branchId = settings.arguments as String;
        } else if (settings.arguments is Map) {
          branchId = (settings.arguments as Map)['branchId'] as String?;
        }
        return MaterialPageRoute(
          builder: (_) => BranchDetailsScreen(
            branchId: branchId ?? '',
          ),
          settings: settings,
        );
      case mechanicPersonalInfo:
        return MaterialPageRoute(
          builder: (_) => const MechanicPersonalInfoScreen(),
          settings: settings,
        );
      case mechanicSpecialization:
        return MaterialPageRoute(
          builder: (_) => const MechanicSpecializationScreen(),
          settings: settings,
        );
      case mechanicUploadDocuments:
        return MaterialPageRoute(
          builder: (_) => const MechanicUploadDocumentsScreen(),
          settings: settings,
        );
      case mechanicReview:
        return MaterialPageRoute(
          builder: (_) => const MechanicReviewScreen(),
          settings: settings,
        );
      case mechanicDashboard:
        return MaterialPageRoute(
          builder: (_) => const MechanicDashboardScreen(),
          settings: settings,
        );
      case driverPersonalInfo:
        return MaterialPageRoute(
          builder: (_) => const DriverPersonalInfoScreen(),
          settings: settings,
        );
      case driverUploadDocuments:
        return MaterialPageRoute(
          builder: (_) => const DriverUploadDocumentsScreen(),
          settings: settings,
        );
      case driverReview:
        return MaterialPageRoute(
          builder: (_) => const DriverReviewScreen(),
          settings: settings,
        );
      case driverDashboard:
        return MaterialPageRoute(
          builder: (_) => const DriverDashboardScreen(),
          settings: settings,
        );
      case dashboard:
        return MaterialPageRoute(
          builder: (_) => const ProviderDashboardScreen(),
          settings: settings,
        );
      case devDashboardTesting:
        if (kReleaseMode) {
          return MaterialPageRoute(
            builder: (_) => const LoginScreen(),
            settings: settings,
          );
        }
        return MaterialPageRoute(
          builder: (_) => const DevDashboardTestingScreen(),
          settings: settings,
        );
      case notifications:
        return MaterialPageRoute(
          builder: (_) => const ProviderNotificationsScreen(),
          settings: settings,
        );
      case sos:
        return MaterialPageRoute(
          builder: (_) => const ProviderSosScreen(),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );
    }
  }
}
