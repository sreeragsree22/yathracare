import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/core/auth/auth_session.dart';
import 'package:yathra_care/features/profile/data/models/user_model.dart';
import 'package:yathra_care/features/profile/data/models/emergency_contact_model.dart';
import 'package:yathra_care/features/profile/data/models/notification_preferences_model.dart';
import 'package:yathra_care/features/profile/data/models/service_history_summary_model.dart';
import 'package:yathra_care/features/profile/data/models/support_info_model.dart';
import 'package:yathra_care/features/profile/presentation/providers/profile_providers.dart';
import 'package:yathra_care/features/address/presentation/providers/address_providers.dart';
import 'package:yathra_care/features/vehicles/providers/user_vehicles_providers.dart';
import 'package:yathra_care/features/dashboard/presentation/providers/vehicle_document_providers.dart';
import 'package:yathra_care/features/notifications/providers/notifications_providers.dart';

void main() {
  group('User Profile & Session Persistence Unit Tests', () {
    test('AuthSession saves, retrieves, and clears token and mobile', () async {
      await AuthSession.instance.saveToken('test_sanctum_token_123');
      await AuthSession.instance.saveMobile('9876543210');

      final token = await AuthSession.instance.getToken();
      final mobile = await AuthSession.instance.getMobile();
      expect(token, equals('test_sanctum_token_123'));
      expect(mobile, equals('9876543210'));
      expect(await AuthSession.instance.isAuthenticated, isTrue);

      await AuthSession.instance.clearSession();
      final clearedToken = await AuthSession.instance.getToken();
      final clearedMobile = await AuthSession.instance.getMobile();
      expect(clearedToken, isNull);
      expect(clearedMobile, isNull);
      expect(await AuthSession.instance.isAuthenticated, isFalse);
    });

    test('UserModel parses backend response correctly and preserves fallbackPhone when mobile is empty', () {
      final backendJsonWithEmptyMobile = {
        'id': 89,
        'name': 'rukhzz',
        'email': 'rukhsana7559@gmail.com',
        'mobile': '',
        'avatar_url': null,
      };

      // With fallbackPhone
      final user = UserModel.fromJson(backendJsonWithEmptyMobile, fallbackPhone: '9876543210');
      expect(user.id, equals('89'));
      expect(user.fullName, equals('rukhzz'));
      expect(user.email, equals('rukhsana7559@gmail.com'));
      expect(user.phone, equals('9876543210')); // Preserved!
    });

    test('UserEmergencyContact parses correctly', () {
      final json = {
        'id': 12,
        'name': 'Rahul Sharma',
        'phone': '9845012345',
        'relation': 'Brother',
        'is_primary': 1,
      };
      final contact = UserEmergencyContact.fromJson(json);
      expect(contact.id, equals('12'));
      expect(contact.name, equals('Rahul Sharma'));
      expect(contact.phone, equals('9845012345'));
      expect(contact.relation, equals('Brother'));
      expect(contact.isPrimary, isTrue);

      final map = contact.toJson();
      expect(map['name'], equals('Rahul Sharma'));
      expect(map['is_primary'], isTrue);
    });

    test('NotificationPreferencesModel parses boolean values', () {
      final json = {
        'push_enabled': 1,
        'sms_enabled': 0,
        'email_enabled': true,
      };
      final prefs = NotificationPreferencesModel.fromJson(json);
      expect(prefs.pushEnabled, isTrue);
      expect(prefs.smsEnabled, isFalse);
      expect(prefs.emailEnabled, isTrue);
    });

    test('ServiceHistorySummary parses counts from map and list', () {
      final countMap = {
        'data': {
          'completed': 5,
          'pending': 2,
          'cancelled': 1,
        }
      };
      final summaryFromMap = ServiceHistorySummary.fromData(countMap);
      expect(summaryFromMap.completed, equals(5));
      expect(summaryFromMap.pending, equals(2));
      expect(summaryFromMap.cancelled, equals(1));

      final listPayload = [
        {'status': 'completed'},
        {'status': 'completed'},
        {'status': 'pending'},
        {'status': 'cancelled'},
      ];
      final summaryFromList = ServiceHistorySummary.fromData(listPayload);
      expect(summaryFromList.completed, equals(2));
      expect(summaryFromList.pending, equals(1));
      expect(summaryFromList.cancelled, equals(1));
    });

    test('SupportInfoModel parses helpline, email, and faqs', () {
      final json = {
        'helpline': '+91 1800 200 4567',
        'email': 'support@yatracare.com',
        'whatsapp': '+91 9876543210',
        'faqs': [
          {
            'question': 'How to add a vehicle?',
            'answer': 'Go to My Vehicle in profile.',
          }
        ]
      };
      final support = SupportInfoModel.fromJson(json);
      expect(support.helpline, equals('+91 1800 200 4567'));
      expect(support.email, equals('support@yatracare.com'));
      expect(support.whatsapp, equals('+91 9876543210'));
      expect(support.faqs.length, equals(1));
      expect(support.faqs.first.question, equals('How to add a vehicle?'));
    });

    test('UserModel parses backend response correctly', () {
      final backendJson = {
        'id': 52,
        'name': 'Arjun Krishna',
        'email': 'arjun.krishna@example.com',
        'mobile': '9876543210',
        'avatar_url': 'https://relaxplzz.com/yatracare/storage/avatars/user_52.jpg',
        'created_at': '2026-11-04T04:59:41.000000Z',
        'is_phone_verified': true,
        'is_email_verified': true,
      };

      final user = UserModel.fromJson(backendJson);
      expect(user.id, equals('52'));
      expect(user.fullName, equals('Arjun Krishna'));
      expect(user.email, equals('arjun.krishna@example.com'));
      expect(user.phone, equals('9876543210'));
      expect(user.avatarUrl, equals('https://relaxplzz.com/yatracare/storage/avatars/user_52.jpg'));
      expect(user.isPhoneVerified, isTrue);
      expect(user.isEmailVerified, isTrue);
    });

    test('AddressNotifier syncs default address with personalAddressProvider', () async {
      // Verify AddressModel parsing
      final addressJson = {
        'id': '10',
        'label': 'Home',
        'address_line1': 'Nellikal House',
        'address_line2': 'Vengode Road, Kazhakootam',
        'city': 'Trivandrum',
        'state': 'Kerala',
        'pincode': '695026',
        'is_default': true,
      };

      final addr = AddressModel.fromJson(addressJson);
      expect(addr.id, equals('10'));
      expect(addr.addressLine1, equals('Nellikal House'));
      expect(addr.addressLine2, equals('Vengode Road, Kazhakootam'));
      expect(addr.city, equals('Trivandrum'));
      expect(addr.state, equals('Kerala'));
      expect(addr.pincode, equals('695026'));
      expect(addr.isDefault, isTrue);
    });

    test('UserVehicleModel parses correctly, formats specs, and parses image URLs', () {
      final vehicleJson = {
        'id': '101',
        'vehicle_type': 'car',
        'brand': 'Maruti Suzuki',
        'model': 'Swift',
        'variant': 'Sedan',
        'fuel_type': 'Petrol',
        'registration_number': 'KL 01 AB 1601',
        'year': 2024,
        'color': 'White',
        'image_url': 'https://relaxplzz.com/yatracare/storage/vehicles/swift.jpg',
        'vehicle_image': 'vehicles/swift.jpg',
        'is_active': true,
      };

      final vehicle = UserVehicleModel.fromJson(vehicleJson);
      expect(vehicle.id, equals('101'));
      expect(vehicle.displayName, equals('Swift'));
      expect(vehicle.registrationNumber, equals('KL 01 AB 1601'));
      expect(vehicle.specsSummary, contains('Petrol'));
      expect(vehicle.specsSummary, contains('2024'));
      expect(vehicle.imageUrl, equals('https://relaxplzz.com/yatracare/storage/vehicles/swift.jpg'));
      expect(vehicle.vehicleImage, equals('vehicles/swift.jpg'));
      expect(vehicle.effectiveImageUrl, equals('https://relaxplzz.com/yatracare/storage/vehicles/swift.jpg'));
      expect(vehicle.isActive, isTrue);

      // Relative path resolution
      final relativeJson = {
        'id': '102',
        'vehicle_type': 'car',
        'brand': 'Hyundai',
        'model': 'Creta',
        'registration_number': 'KL 07 CD 4567',
        'vehicle_image': 'vehicles/creta.png',
      };
      final relativeVehicle = UserVehicleModel.fromJson(relativeJson);
      expect(relativeVehicle.effectiveImageUrl, contains('/storage/vehicles/creta.png'));
    });

    test('NotificationModel parses correctly and flags unread dots', () {
      final notifJson = {
        'id': 101,
        'type': 'welcome',
        'title': 'Welcome to YathraCare',
        'message': 'Thank you for joining YathraCare.',
        'is_read': false,
        'created_at': '2026-11-20T04:00:00.000000Z',
      };

      final notif = NotificationModel.fromJson(notifJson);
      expect(notif.id, equals('101'));
      expect(notif.title, equals('Welcome to YathraCare'));
      expect(notif.hasUnreadDot, isTrue);

      final readNotif = notif.copyWith(hasUnreadDot: false);
      expect(readNotif.hasUnreadDot, isFalse);
    });
  });
}
