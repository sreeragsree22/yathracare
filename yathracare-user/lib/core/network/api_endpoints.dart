final class ApiEndpoints {
  const ApiEndpoints._();

  static const String sendOtp = '/auth/send-otp';
  static const String verifyOtp = '/auth/verify-otp';
  static const String socialLogin = '/auth/social-login';

  // Profile & User
  static const String userProfile = '/user/profile';
  static const String userVehicles = '/user/vehicles';
  static String userVehicleDetail(String id) => '/user/vehicles/$id';
  static const String userAddresses = '/user/addresses';
  static String userAddressDetail(String id) => '/user/addresses/$id';
  static const String userBrands = '/user/brands';
  static String brandServiceCentres(String brandSlug) =>
      '/user/brands/$brandSlug/service-centres';

  // Emergency Contacts
  static const String emergencyContacts = '/user/emergency-contacts';
  static String emergencyContactDetail(dynamic id) => '/user/emergency-contacts/$id';

  // Notification Preferences
  static const String notificationPreferences = '/user/preferences/notifications';

  // Service History & Bookings
  static const String serviceHistory = '/user/service-history';
  static String serviceHistoryDetail(dynamic id) => '/user/service-history/$id';
  static const String bookings = '/user/bookings';
  static String bookingDetail(dynamic id) => '/user/bookings/$id';

  // Support / Help Centre / FAQ
  static const String helpCentre = '/user/help-centre';
  static const String faq = '/user/faq';
  static const String support = '/user/support';

  // Account & Auth
  static const String deleteAccount = '/user/account';
  static const String deleteAccountPost = '/user/account/delete';
  static const String logout = '/user/auth/logout';

  // Vehicle Documents
  static String vehicleDocuments(String vehicleId) =>
      '/user/vehicles/$vehicleId/documents';
  static String userDocumentDetail(String documentId) =>
      '/user/documents/$documentId';

  // Notifications
  static const String notifications = '/notifications';
  static const String userNotifications = '/user/notifications';
  static String markNotificationRead(String id) =>
      '/user/notifications/$id/read';
  static const String markAllNotificationsRead =
      '/user/notifications/read-all';

  // Services & Categories
  static const String servicesCategories = '/user/services/categories';
  static String categoryBranches(String categorySlug) =>
      '/user/services/$categorySlug/list';
  static String branchDetails(String categorySlug, String branchId) =>
      '/user/services/$categorySlug/details/$branchId';
  static String branchReviews(String branchId) =>
      '/user/branches/$branchId/reviews';
  static const String userReviews = '/user/reviews';

  // Favorites & Bookmarking
  static const String userFavorites = '/user/favorites';
  static const String toggleFavorite = '/user/favorites/toggle';

  // Feature Providers & Stations
  static const String workshops = '/workshops';
  static const String mechanics = '/mechanics';
  static const String vehicleCare = '/vehicle-care';
  static const String rentalsProviders = '/rentals/providers';
  static const String rentalsCars = '/rentals/cars';
  static const String taxiCabs = '/taxi/cabs';
  static const String taxiPartners = '/taxi/partners';
  static const String towingServices = '/towing/services';
  static const String fuelStations = '/fuel/stations';
  static const String tyreServices = '/tyre-replacement/services';
  static const String serviceStations = '/service-stations';

  // Banners & Demo Videos
  static const String userBanners = '/user/banners';
  static const String demoVideos = '/user/demo-videos';

  // Recently Viewed
  static const String recentlyViewed = '/user/recently-viewed';

  // SOS Emergency Services
  static const String sosTrigger = '/user/sos/trigger';
  static const String sosHelplines = '/user/sos/helplines';
}
