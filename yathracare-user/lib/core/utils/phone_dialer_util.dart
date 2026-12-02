import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class PhoneDialerUtil {
  static const MethodChannel _channel = MethodChannel('com.example.yathra_care/dialer');

  /// Opens the device phone dialer with [phoneNumber] prefilled.
  /// Uses Android native Intent.ACTION_DIAL to directly open the phone dial pad
  /// without triggering the system "Add to contacts" intent resolver.
  static Future<bool> launchDialer(BuildContext? context, String? phoneNumber) async {
    if (phoneNumber == null) {
      _showWarning(context, 'No phone number provided');
      return false;
    }
    final trimmed = phoneNumber.trim();
    if (trimmed.isEmpty) {
      _showWarning(context, 'No phone number provided');
      return false;
    }

    final cleaned = trimmed.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleaned.isEmpty) {
      _showWarning(context, 'Invalid phone number');
      return false;
    }

    // Try native Android Intent.ACTION_DIAL first for direct dial pad opening
    try {
      final bool? nativeSuccess = await _channel.invokeMethod<bool>('openDialer', {'number': cleaned});
      if (nativeSuccess == true) {
        return true;
      }
    } catch (e) {
      debugPrint('ℹ️ [PhoneDialerUtil] Native dialer channel error: $e, falling back to url_launcher');
    }

    // Fallback to url_launcher with explicit tel scheme and non-browser external application mode
    final uri = Uri(scheme: 'tel', path: cleaned);
    try {
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri, mode: LaunchMode.externalNonBrowserApplication);
      } else {
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Error launching phone dialer: $e');
      _showWarning(context, 'Could not open phone dialer for $cleaned');
      return false;
    }
  }

  static void _showWarning(BuildContext? context, String message) {
    if (context != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}
