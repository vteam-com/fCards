import 'package:cards/utils/logger.dart';
import 'package:web/web.dart' as web;

/// Returns the value a guest stored under [key] in this tab, or null.
String? readGuestSession(String key) {
  try {
    return web.window.sessionStorage.getItem(key);
  } catch (error) {
    logger.w('guest session read failed: $error');
    return null;
  }
}

/// Keeps [value] under [key] until this tab closes.
void writeGuestSession(String key, String value) {
  try {
    web.window.sessionStorage.setItem(key, value);
  } catch (error) {
    logger.w('guest session write failed: $error');
  }
}

/// Forgets the value under [key].
void removeGuestSession(String key) {
  try {
    web.window.sessionStorage.removeItem(key);
  } catch (error) {
    logger.w('guest session clean-up failed: $error');
  }
}
