import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yathra_care/core/utils/phone_dialer_util.dart';

enum LocationState {
  loading,
  serviceDisabled,
  permissionDenied,
  permanentlyDenied,
  success,
  error,
}

class UserLocationResult {
  final double latitude;
  final double longitude;
  final String locationTitle;
  final String fullAddress;
  final bool isSuccess;
  final String? errorMessage;
  final LocationState locationState;

  const UserLocationResult({
    required this.latitude,
    required this.longitude,
    required this.locationTitle,
    required this.fullAddress,
    required this.isSuccess,
    this.errorMessage,
    this.locationState = LocationState.success,
  });
}

class LocationService {
  const LocationService();

  Future<UserLocationResult> fetchCurrentLocationAndAddress() async {
    bool serviceEnabled;
    LocationPermission permission;

    // 1. Check if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return const UserLocationResult(
        latitude: 0.0,
        longitude: 0.0,
        locationTitle: 'Location Disabled',
        fullAddress: 'Please turn on GPS location services on your device.',
        isSuccess: false,
        errorMessage: 'Location services are disabled on your device.',
        locationState: LocationState.serviceDisabled,
      );
    }

    // 2. Check location permissions.
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return const UserLocationResult(
          latitude: 0.0,
          longitude: 0.0,
          locationTitle: 'Permission Denied',
          fullAddress: 'Location permission was denied by user.',
          isSuccess: false,
          errorMessage: 'Location permission denied.',
          locationState: LocationState.permissionDenied,
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return const UserLocationResult(
        latitude: 0.0,
        longitude: 0.0,
        locationTitle: 'Permission Denied',
        fullAddress: 'Location permission permanently denied. Enable in Settings.',
        isSuccess: false,
        errorMessage: 'Location permission permanently denied. Please enable in App Settings.',
        locationState: LocationState.permanentlyDenied,
      );
    }

    // 3. Get current position with high accuracy.
    try {
      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      // 4. Reverse geocode position into readable address.
      String title = 'Current Location';
      String fullAddress = 'Lat: ${position.latitude.toStringAsFixed(4)}, Lng: ${position.longitude.toStringAsFixed(4)}';

      try {
        final List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          final Placemark place = placemarks.first;
          final List<String> titleParts = [];
          if (place.subLocality != null && place.subLocality!.isNotEmpty) {
            titleParts.add(place.subLocality!);
          } else if (place.street != null && place.street!.isNotEmpty) {
            titleParts.add(place.street!);
          } else if (place.name != null && place.name!.isNotEmpty) {
            titleParts.add(place.name!);
          }

          if (place.locality != null && place.locality!.isNotEmpty) {
            titleParts.add(place.locality!);
          }

          if (titleParts.isNotEmpty) {
            title = titleParts.join(', ');
          }

          final List<String> addressParts = [];
          if (place.subAdministrativeArea != null && place.subAdministrativeArea!.isNotEmpty) {
            addressParts.add(place.subAdministrativeArea!);
          } else if (place.locality != null && place.locality!.isNotEmpty) {
            addressParts.add(place.locality!);
          }
          if (place.administrativeArea != null && place.administrativeArea!.isNotEmpty) {
            addressParts.add(place.administrativeArea!);
          }
          if (place.postalCode != null && place.postalCode!.isNotEmpty) {
            addressParts.add(place.postalCode!);
          }

          if (addressParts.isNotEmpty) {
            fullAddress = addressParts.join(', ');
          }
        }
      } catch (_) {
        // Geocoding fallback if offline or failed
      }

      return UserLocationResult(
        latitude: position.latitude,
        longitude: position.longitude,
        locationTitle: title,
        fullAddress: fullAddress,
        isSuccess: true,
        locationState: LocationState.success,
      );
    } catch (e) {
      return UserLocationResult(
        latitude: 0.0,
        longitude: 0.0,
        locationTitle: 'Location Error',
        fullAddress: 'Unable to fetch current GPS coordinates.',
        isSuccess: false,
        errorMessage: 'Failed to retrieve location: ${e.toString()}',
        locationState: LocationState.error,
      );
    }
  }

  Future<bool> launchMapApp(double latitude, double longitude) async {
    // 1. Google Maps Web/App URL
    final Uri googleMapsUri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude',
    );

    // 2. Fallback geo: scheme for native map apps
    final Uri geoUri = Uri.parse('geo:$latitude,$longitude?q=$latitude,$longitude');

    try {
      if (await canLaunchUrl(googleMapsUri)) {
        return await launchUrl(googleMapsUri, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(geoUri)) {
        return await launchUrl(geoUri, mode: LaunchMode.externalApplication);
      } else {
        return await launchUrl(googleMapsUri, mode: LaunchMode.platformDefault);
      }
    } catch (_) {
      try {
        return await launchUrl(googleMapsUri, mode: LaunchMode.externalApplication);
      } catch (_) {
        return false;
      }
    }
  }

  Future<bool> launchPhoneDialer(String rawPhoneNumber) async {
    return PhoneDialerUtil.launchDialer(null, rawPhoneNumber);
  }

  /// Opens WhatsApp directly without parsing or requiring any phone number.
  Future<bool> launchWhatsapp() async {
    final Uri appUri = Uri.parse('whatsapp://send');
    final Uri webUri = Uri.parse('https://wa.me');

    try {
      if (await canLaunchUrl(appUri)) {
        return await launchUrl(appUri, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(webUri)) {
        return await launchUrl(webUri, mode: LaunchMode.externalApplication);
      } else {
        return await launchUrl(webUri, mode: LaunchMode.platformDefault);
      }
    } catch (_) {
      try {
        return await launchUrl(webUri, mode: LaunchMode.externalApplication);
      } catch (_) {
        return false;
      }
    }
  }
}
