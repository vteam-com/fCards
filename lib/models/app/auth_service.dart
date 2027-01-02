import 'package:cards/models/app/guest_session.dart';
import 'package:cards/utils/logger.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

const String appleSignInFieldEmail = 'email';
const String appleSignInFieldName = 'name';
const String appleOAuthProviderId = 'apple.com';
const String googleSignInFieldEmail = 'email';
const String googleSignInFieldProfile = 'profile';
const String googleSignInPromptSelectAccount = 'select_account';
const String googleOAuthProviderId = 'google.com';
const String anonymousOAuthProviderType = 'Anonymous';

/// Authentication helper for guest mode and Google sign-in flows.
class AuthService {
  static const String _guestVisitKey = 'guest_visit';
  static const String _guestVisitActive = 'active';
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static bool _initialized = false;
  static Future<void>? _pendingGuestSignIn;

  /// Emits auth updates whenever Firebase user state changes.
  static Stream<User?> authStateChanges() => _auth.authStateChanges();

  /// Returns the currently signed-in Firebase user, if available.
  /// Null while Firebase is not initialized (offline demo, tests).
  static User? get currentUser =>
      Firebase.apps.isEmpty ? null : _auth.currentUser;

  /// Returns true when the current auth session belongs to a non-anonymous user.
  static bool get isSignedInWithAccount {
    final user = currentUser;
    return user != null && !user.isAnonymous;
  }

  /// Whether an anonymous guest session is active; false while offline.
  static bool get isGuestVisit => currentUser?.isAnonymous ?? false;

  /// The signed-in account's own name, or null without an account or a name.
  static String? get accountName => nameOf(currentUser);

  /// The name of [user]'s account, or null for guests and nameless accounts.
  ///
  /// Apple often shares no name, and an account linked to a guest keeps its
  /// name with the provider only.
  static String? nameOf(User? user) {
    if (user == null || user.isAnonymous) {
      return null;
    }
    final String ownName = user.displayName?.trim() ?? '';
    if (ownName.isNotEmpty) {
      return ownName;
    }
    for (final UserInfo provider in user.providerData) {
      final String name = provider.displayName?.trim() ?? '';
      if (name.isNotEmpty) {
        return name;
      }
    }
    return null;
  }

  /// Names an account whose provider shared no name.
  static Future<void> saveAccountName(String name) async =>
      await currentUser?.updateDisplayName(name);

  /// Emits at startup, on every sign-in, and when a guest becomes an account.
  static Stream<User?> userChanges() => _auth.userChanges();

  /// Returns the linked OAuth provider type, or [anonymousOAuthProviderType].
  static String get currentOAuthProviderType {
    final Set<String> providerIds =
        _auth.currentUser?.providerData
            .map((provider) => provider.providerId)
            .where((providerId) => providerId.isNotEmpty)
            .toSet() ??
        <String>{};
    if (providerIds.contains(appleOAuthProviderId)) {
      return appleOAuthProviderId;
    }
    if (providerIds.contains(googleOAuthProviderId)) {
      return googleOAuthProviderId;
    }
    return anonymousOAuthProviderType;
  }

  /// Ensures there is at least an anonymous authenticated user session.
  ///
  /// Callers that overlap share one sign-in, so only one guest is created.
  static Future<void> ensureSignedIn() async {
    if (_auth.currentUser != null) {
      return;
    }

    await (_pendingGuestSignIn ??= _signInGuest().whenComplete(
      () => _pendingGuestSignIn = null,
    ));
  }

  /// Signs in a new guest, whose session ends when the browser tab closes.
  static Future<void> _signInGuest() async {
    if (kIsWeb) {
      await _auth.setPersistence(Persistence.SESSION);
    }
    await _auth.signInAnonymously();
    writeGuestSession(_guestVisitKey, _guestVisitActive);
  }

  /// Drops a guest session left over from an earlier visit, so each visit
  /// starts as a new guest. A page reload belongs to the same visit.
  static Future<void> endEarlierGuestVisit() async {
    final bool isGuest = _auth.currentUser?.isAnonymous ?? false;
    if (isGuest && readGuestSession(_guestVisitKey) == null) {
      await _auth.signOut();
    }
  }

  /// Signs in with a popup, then keeps the account signed in after the tab
  /// closes, which a guest session before it would not.
  static Future<UserCredential> _signInWithPopup(AuthProvider provider) async {
    // The popup comes first: browsers block one that does not open right away.
    final UserCredential credential = await _auth.signInWithPopup(provider);
    try {
      await _auth.setPersistence(Persistence.LOCAL);
    } catch (error) {
      logger.w('keeping the account signed in failed: $error');
    }
    return credential;
  }

  static bool get _usesGoogleSignInPluginFlow =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;

  /// Returns true on platforms where this app exposes Apple sign-in.
  static bool get supportsAppleSignIn => true;

  static Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await GoogleSignIn.instance.initialize();
    _initialized = true;
  }

  /// Converts `google_sign_in` failures into app-level auth errors.
  static FirebaseAuthException _googleSignInExceptionToFirebaseAuthException(
    GoogleSignInException error,
  ) {
    if (error.code == GoogleSignInExceptionCode.canceled ||
        error.code == GoogleSignInExceptionCode.interrupted) {
      return FirebaseAuthException(code: 'sign_in_canceled');
    }

    if (error.code == GoogleSignInExceptionCode.clientConfigurationError) {
      return FirebaseAuthException(
        code: 'google_sign_in_failed',
        message: error.description,
      );
    }

    if (error.code == GoogleSignInExceptionCode.uiUnavailable) {
      return FirebaseAuthException(
        code: 'google_sign_in_failed',
        message: error.description,
      );
    }

    return FirebaseAuthException(
      code: 'google_sign_in_failed',
      message: error.description,
    );
  }

  /// Completes Google auth via `google_sign_in` and maps it to Firebase.
  ///
  /// This path is required on macOS because `signInWithProvider` is not
  /// implemented by the current Firebase Auth macOS plugin.
  static Future<UserCredential> _signInWithGooglePlugin() async {
    await _ensureInitialized();

    try {
      final GoogleSignInAccount googleUser = await GoogleSignIn.instance
          .authenticate(
            scopeHint: [googleSignInFieldEmail, googleSignInFieldProfile],
          );

      final String? idToken = googleUser.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw FirebaseAuthException(code: 'google_sign_in_missing_id_token');
      }

      final GoogleSignInClientAuthorization? existingAuthorization =
          await googleUser.authorizationClient.authorizationForScopes([
            googleSignInFieldEmail,
            googleSignInFieldProfile,
          ]);

      final GoogleSignInClientAuthorization authz =
          existingAuthorization ??
          await googleUser.authorizationClient.authorizeScopes([
            googleSignInFieldEmail,
            googleSignInFieldProfile,
          ]);

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: authz.accessToken,
        idToken: idToken,
      );

      final User? user = _auth.currentUser;
      if (user != null && user.isAnonymous) {
        try {
          return await user.linkWithCredential(credential);
        } on FirebaseAuthException catch (error) {
          if (error.code == 'credential-already-in-use' ||
              error.code == 'provider-already-linked') {
            await user.delete();
            return await _auth.signInWithCredential(credential);
          }

          rethrow;
        }
      }

      return await _auth.signInWithCredential(credential);
    } on GoogleSignInException catch (error) {
      throw _googleSignInExceptionToFirebaseAuthException(error);
    } on PlatformException catch (error) {
      throw FirebaseAuthException(
        code: 'google_sign_in_failed',
        message: error.message,
      );
    }
  }

  /// Signs in with a provider, linking the current anonymous user when present.
  static Future<UserCredential> _signInWithFirebaseProvider(
    AuthProvider provider,
  ) async {
    if (kIsWeb) {
      return _signInWithPopup(provider);
    }

    final User? user = _auth.currentUser;
    if (user != null && user.isAnonymous) {
      try {
        return await user.linkWithProvider(provider);
      } on FirebaseAuthException catch (error) {
        if (error.code == 'credential-already-in-use' ||
            error.code == 'provider-already-linked') {
          await user.delete();
          return _auth.signInWithProvider(provider);
        }

        rethrow;
      }
    }

    return _auth.signInWithProvider(provider);
  }

  /// Throws a Firebase auth error when the current Firebase app is unavailable.
  static void _throwIfFirebaseUnavailable() {
    try {
      _auth.app;
    } on FirebaseException catch (error) {
      throw FirebaseAuthException(
        code: 'network-error',
        message: error.message ?? 'Unable to connect to Firebase. Please check your internet connection.',
      );
    } catch (_) {
      throw FirebaseAuthException(
        code: 'network-error',
        message: 'Unable to connect to Firebase. Please check your internet connection.',
      );
    }
  }

  /// Signs in with Google and links anonymous users when possible.
  static Future<UserCredential> signInWithGoogle() async {
    _throwIfFirebaseUnavailable();

    final provider = GoogleAuthProvider();
    provider.addScope(googleSignInFieldEmail);
    provider.addScope(googleSignInFieldProfile);
    provider.setCustomParameters({'prompt': googleSignInPromptSelectAccount});

    if (_usesGoogleSignInPluginFlow) {
      return _signInWithGooglePlugin();
    }

    return _signInWithFirebaseProvider(provider);
  }

  /// Signs in with Apple and links anonymous users when possible.
  static Future<UserCredential> signInWithApple() async {
    _throwIfFirebaseUnavailable();

    if (!supportsAppleSignIn) {
      throw FirebaseAuthException(
        code: 'operation-not-supported',
        message: 'Apple sign-in is not available on this platform.',
      );
    }

    final provider = AppleAuthProvider();
    provider.addScope(appleSignInFieldEmail);
    provider.addScope(appleSignInFieldName);
    return _signInWithFirebaseProvider(provider);
  }

  /// Signs out from Firebase.
  static Future<void> signOut() async {
    try {
      await _auth.signOut();
    } finally {
      if (_usesGoogleSignInPluginFlow) {
        await _ensureInitialized();
        await GoogleSignIn.instance.signOut();
      }
    }
  }
}
