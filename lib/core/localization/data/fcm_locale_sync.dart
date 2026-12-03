import 'dart:ui';

import 'package:bicount/core/localization/data/locale_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Reports the app language to `fcm_tokens.locale`, so the server can write
/// push notifications in it: a push is plain text once it has left the server.
class FcmLocaleSync {
  const FcmLocaleSync._();

  /// The language the user picked, else the device language, else English.
  static Future<String> resolveCode({LocalePreferences? preferences}) async {
    final saved = await (preferences ?? LocalePreferences()).readLocaleCode();
    if (saved != null && saved.isNotEmpty) {
      return saved;
    }
    final device = PlatformDispatcher.instance.locale.languageCode;
    return device.isEmpty ? 'en' : device;
  }

  /// Best effort after a language change. The column may not exist yet on an
  /// older backend, and the next token sync reports it again anyway.
  static Future<void> push(SupabaseClient supabase) async {
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) {
      return;
    }
    try {
      await supabase
          .from('fcm_tokens')
          .update({'locale': await resolveCode()})
          .eq('user_uid', uid)
          .timeout(const Duration(seconds: 3));
    } catch (_) {
      // Nothing to recover: the notification language falls back to French.
    }
  }
}
