import 'package:cards/models/app/auth_service.dart';
import 'package:cards/models/app/firebase_request.dart';
import 'package:cards/utils/logger.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _guestNameKey = 'guest_name';
const String _initialsKey = 'guest_initials';
const String _firebaseUsersNode = 'users';
const String _firebaseInitialsNode = 'initials';
const int _maxInitialsLength = 2;

/// Persists and retrieves the player's chosen identity.
///
/// Identity is either the display name of a signed-in account or the name a
/// guest last typed, which this device alone remembers.
class IdentityService {
  /// Longest name a guest can type (Fibonacci), so it fits beside the cards.
  static const int maxGuestNameLength = 13;

  /// Counts identity changes, so open screens can refresh the avatar.
  static final ValueNotifier<int> changes = ValueNotifier<int>(0);

  /// Forgets the guest's name, so the next player is asked who they are.
  static Future<void> clearGuestName() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_guestNameKey);
    changes.value++;
  }

  /// Forgets the guest's name when this device still has one.
  static Future<void> forgetGuest() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey(_guestNameKey)) {
      await clearGuestName();
    }
  }

  /// Returns the name this device's guest plays under, or null if none or if
  /// an account is signed in.
  static Future<String?> getGuestName() async {
    if (AuthService.isSignedInWithAccount) {
      return null;
    }
    final prefs = await SharedPreferences.getInstance();
    final String name = prefs.getString(_guestNameKey)?.trim() ?? '';
    return name.isEmpty ? null : name;
  }

  /// Whether this player has no account, going by this device's [prefs] while
  /// offline.
  static bool isGuestOn(SharedPreferences prefs) =>
      AuthService.currentUser?.isAnonymous ?? prefs.containsKey(_guestNameKey);

  /// Returns up to two initials for [name]: of its first two words, or the
  /// start of its only word.
  static String initialsFromName(String name) {
    final List<String> words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String word) => word.isNotEmpty)
        .toList();
    if (words.length >= _maxInitialsLength) {
      return words
          .take(_maxInitialsLength)
          .map((String word) => word.characters.first)
          .join()
          .toUpperCase();
    }
    return words
        .join()
        .characters
        .take(_maxInitialsLength)
        .toString()
        .toUpperCase();
  }

  /// Saves the [name] a guest plays under on this device.
  static Future<void> saveGuestName(String name) async {
    final String trimmed = name
        .trim()
        .characters
        .take(maxGuestNameLength)
        .toString();
    if (trimmed.isEmpty) {
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_guestNameKey, trimmed);
    changes.value++;
  }

  /// Normalizes user-entered initials to an uppercase, max-two-character token.
  static String _normalizeInitials(String initials) {
    final normalized = initials.trim().toUpperCase();
    if (normalized.isEmpty) {
      return '';
    }
    if (normalized.length <= _maxInitialsLength) {
      return normalized;
    }
    return normalized.substring(0, _maxInitialsLength);
  }

  /// Returns true when [error] represents a Firebase permission denial.
  static bool _isPermissionDeniedError(Object error) {
    final text = error.toString().toLowerCase();
    return text.contains('permission-denied') ||
        text.contains('permission_denied');
  }

  /// Returns the initials shown on the player's avatar, or null if unknown.
  ///
  /// A guest's initials follow the name they typed.
  static Future<String?> getStoredInitials() async {
    if (!AuthService.isSignedInWithAccount) {
      final String? guestName = await getGuestName();
      if (guestName != null) {
        return initialsFromName(guestName);
      }
      if (AuthService.isGuestVisit) {
        // Initials left on the device belong to an account's player.
        return null;
      }
    }

    final prefs = await SharedPreferences.getInstance();
    final String? localInitials = prefs.getString(_initialsKey);
    final String? normalizedLocal = localInitials == null
        ? null
        : _normalizeInitials(localInitials);

    final String? uid = AuthService.currentUser?.uid;
    if (uid != null) {
      try {
        final DataSnapshot snapshot = await withFirebaseRequestTimeout(
          () => FirebaseDatabase.instance
              .ref('$_firebaseUsersNode/$uid/$_firebaseInitialsNode')
              .get(),
        );
        final Object? backendInitials = snapshot.value;
        if (backendInitials is String) {
          final String normalizedBackend = _normalizeInitials(backendInitials);
          if (normalizedBackend.isNotEmpty) {
            if (normalizedLocal != normalizedBackend) {
              await prefs.setString(_initialsKey, normalizedBackend);
            }
            return normalizedBackend;
          }
        }
      } on FirebaseException catch (error) {
        if (!_isPermissionDeniedError(error)) {
          logger.w('getStoredInitials backend lookup failed: $error');
        }
      } catch (error) {
        if (!_isPermissionDeniedError(error)) {
          logger.w('getStoredInitials backend lookup failed: $error');
        }
      }
    }

    return normalizedLocal;
  }

  /// Persists guest initials locally. Normalises to uppercase.
  static Future<void> saveInitials(String initials) async {
    final String normalized = _normalizeInitials(initials);
    if (normalized.isEmpty) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_initialsKey, normalized);

    final String? uid = AuthService.isSignedInWithAccount
        ? AuthService.currentUser?.uid
        : null;
    if (uid == null) {
      return;
    }

    try {
      await withFirebaseRequestTimeout(
        () => FirebaseDatabase.instance
            .ref('$_firebaseUsersNode/$uid/$_firebaseInitialsNode')
            .set(normalized),
      );
    } on FirebaseException catch (error) {
      if (!_isPermissionDeniedError(error)) {
        logger.w('saveInitials backend save failed: $error');
      }
    } catch (error) {
      if (!_isPermissionDeniedError(error)) {
        logger.w('saveInitials backend save failed: $error');
      }
    }
  }

  /// Gives the signed-in account the [name] its player typed.
  static Future<void> saveAccountName(String name) async {
    try {
      await AuthService.saveAccountName(
        name.trim().characters.take(maxGuestNameLength).toString(),
      );
      changes.value++;
    } catch (error) {
      // The player can go on; the next visit asks again.
      logger.w('saveAccountName failed: $error');
    }
  }

  /// Resolves the active identity display name.
  ///
  /// Returns the account's name when signed in, never a guest's; otherwise the
  /// guest's name, or stored initials, or null when no identity has been set.
  static Future<String?> resolveIdentityName() async =>
      AuthService.accountName ??
      await getGuestName() ??
      await getStoredInitials() ??
      AuthService.currentUser?.email?.split('@').first;

  /// Returns [resolveIdentityName] the way players are listed at a table, or
  /// an empty text when unknown.
  static Future<String> resolvePlayerName() async =>
      (await resolveIdentityName() ?? '').trim().toUpperCase();
}
