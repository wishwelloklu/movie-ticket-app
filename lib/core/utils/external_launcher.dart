import 'dart:io';
import 'package:url_launcher/url_launcher.dart';

class ExternalLauncher {
  ExternalLauncher._();

  static Future<void> openWhatsApp({
    required String phoneNumber,
    String? message,
  }) async {
    // Basic formatting: remove spaces, dashes, etc.
    // Ensure it starts with correct country code if possible.
    // Assuming phoneNumber input is somewhat sanitized or raw (e.g. 23324...)
    final cleanPhone = phoneNumber.replaceAll(RegExp(r'\D'), '');

    // Encode the message
    final encodedMessage = Uri.encodeComponent(
      message ?? 'Hello! I am interested in your property.',
    );

    Uri whatsappUrl;
    if (Platform.isAndroid) {
      // Android supports the whatsapp:// scheme nicely
      whatsappUrl = Uri.parse(
        "whatsapp://send?phone=$cleanPhone&text=$encodedMessage",
      );
    } else {
      // iOS and Web often prefer the universal link
      whatsappUrl = Uri.parse("https://wa.me/$cleanPhone?text=$encodedMessage");
    }

    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } else {
      // Fallback: try the universal link if specific scheme fails
      final fallbackUrl = Uri.parse(
        "https://wa.me/$cleanPhone?text=$encodedMessage",
      );
      if (await canLaunchUrl(fallbackUrl)) {
        await launchUrl(fallbackUrl, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch WhatsApp for $phoneNumber';
      }
    }
  }

  static Future<void> makePhoneCall(String phoneNumber) async {
    final cleanPhone = phoneNumber.replaceAll(RegExp(r'\D'), '');
    final uri = Uri.parse('tel:$cleanPhone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Could not launch $uri';
    }
  }
}
