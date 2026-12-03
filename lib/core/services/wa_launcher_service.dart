import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class WaLauncherService {
  static String normalizePhone(String rawPhone) {
    final digits = rawPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '';
    if (digits.startsWith('0')) return '62${digits.substring(1)}';
    if (digits.startsWith('62')) return digits;
    return '62$digits';
  }

  static Future<bool> openWhatsApp({
    String phone = '',
    required String message,
  }) async {
    final normalized = normalizePhone(phone);
    final encoded = Uri.encodeComponent(message);
    final url = normalized.isEmpty
        ? Uri.parse('https://wa.me/?text=$encoded')
        : Uri.parse('https://wa.me/$normalized?text=$encoded');

    try {
      final launched = await launchUrl(url, mode: LaunchMode.externalApplication);
      if (launched) return true;
    } catch (_) {}

    // Fallback: copy message so user can still paste it immediately
    await Clipboard.setData(ClipboardData(text: message));
    return false;
  }
}
