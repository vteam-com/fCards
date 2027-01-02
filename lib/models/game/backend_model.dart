import 'dart:async';
import 'dart:core';

import 'package:cards/models/app/auth_service.dart';
import 'package:cards/models/app/firebase_options.dart';
import 'package:cards/models/app/firebase_request.dart';
import 'package:cards/models/app/identity_service.dart';
import 'package:cards/models/game/golf_score_model.dart';
import 'package:cards/utils/logger.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

export 'package:cards/models/app/firebase_request.dart';

const String _firebaseRoomsNode = 'rooms';

/// Longest wait for the Firebase SDK to initialize before going offline.
const int _firebaseInitTimeoutSeconds = 13;

/// Longest wait for the (anonymous) sign-in before going offline.
///
/// Some browsers (e.g. Brave on iOS with strict shields) never settle Firebase
/// Auth's storage, so without a limit the app would wait forever.
const int _signInTimeoutSeconds = 8;

const List<String> _offlineDemoPlayerNames = ['BOB', 'SUE', 'JOHN', 'MARY'];

/// Returns true when [error] represents a Firebase permission denial.
bool _isPermissionDeniedError(Object error) {
  final String text = error.toString().toLowerCase();
  return text.contains('permission-denied') ||
      text.contains('permission_denied');
}

/// Indicates whether the app is running offline or not.
///
/// This flag is used to determine the behavior of the app's backend functionality.
/// If the app is running offline, certain operations may be handled differently
/// or may not be available at all.
bool isRunningOffLine = false;

/// @nodoc
bool _backendReady = isRunningOffLine;

/// Indicates whether the backend is ready for use.
///
/// This property is set to `true` when the backend has been successfully
/// initialized, and `false` otherwise. It is used to determine the availability
/// of the backend functionality in the app.
bool get backendReady => _backendReady;

/// Updates whether the backend has completed initialization.
set backendReady(bool value) {
  _backendReady = value;
}

Future<void>? _firebaseStart;
Future<void>? _backendStart;

/// Runs one startup [step], going offline for this session when it fails.
Future<void> _runStartupStep(Future<void> Function() step) async {
  try {
    await step();
  } catch (e) {
    backendReady = false;
    isRunningOffLine = true;
    logger.w('Firebase startup failed - falling back to offline mode: $e');
  }
}

/// Connects to Firebase, ends a guest visit left over from an earlier tab, and
/// forgets the guest whenever an account is signed in.
Future<void> _initializeFirebase() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await AuthService.endEarlierGuestVisit();
  AuthService.userChanges().listen((User? user) {
    if (user != null && !user.isAnonymous) {
      // An account plays under its own name only.
      unawaited(IdentityService.forgetGuest());
      GolfScoreModel.forgetGuestSheet();
    }
  });
}

/// Starts Firebase once and restores the player's earlier sign-in, if any.
///
/// This never signs anyone in, so the welcome screen can offer account sign-in
/// without an anonymous sign-in finishing late and replacing it.
Future<void> startFirebase() async {
  if (isRunningOffLine) {
    return;
  }
  await (_firebaseStart ??= _runStartupStep(
    () => _initializeFirebase().timeout(
      const Duration(seconds: _firebaseInitTimeoutSeconds),
    ),
  ));
}

/// Starts Firebase and signs in anonymously when nobody is signed in.
///
/// Completes once the backend is ready or the app has gone offline, and never
/// throws.
Future<void> startBackend() async {
  await startFirebase();
  if (isBackendStartSettled) {
    return;
  }
  await (_backendStart ??= _runStartupStep(() async {
    await AuthService.ensureSignedIn().timeout(
      const Duration(seconds: _signInTimeoutSeconds),
    );
    backendReady = true;
  }));
}

/// True once startup has either reached the backend or gone offline.
bool get isBackendStartSettled => backendReady || isRunningOffLine;

/// Initializes the Firebase backend and sets the [backendReady] flag accordingly.
///
/// This function is responsible for setting up the Firebase backend and ensuring
/// that it is ready for use. If the app is running offline, it sets the
/// [backendReady] flag to true without initializing Firebase. Otherwise, it
/// initializes Firebase, signs in anonymously, and sets the [backendReady] flag
/// to true if the initialization is successful. If there is an error during
/// initialization, it sets the [backendReady] flag to false and logs the error.
Future<void> useFirebase() async {
  if (isRunningOffLine) {
    logger.i('---------------------');
    logger.i('RUNNING OFFLINE');
    logger.i('---------------------');

    backendReady = true;
  } else {
    try {
      if (backendReady == false) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );

        if (isRunningOffLine) {
          await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
        }

        await AuthService.ensureSignedIn();
        backendReady = true;
      }
    } catch (e) {
      backendReady = false;
      logger.e('---------------------');
      logger.e(e.toString());
      logger.e('---------------------');
    }
  }
}

/// Retrieves the list of players in the specified room.
///
/// If the app is running offline, this method returns a predefined list of
/// player names. Otherwise, it retrieves the list of players from the Firebase
/// Realtime Database.
///
/// @param roomId The ID of the room to retrieve the player list for.
/// @return A Future that completes with a list of player names in the room.
Future<List<String>> getPlayersInRoom(String roomId) async {
  if (isRunningOffLine) {
    return _offlineDemoPlayerNames;
  }

  await useFirebase();
  if (!backendReady) {
    logger.e('getPlayersInRoom: backend not ready');
    return [];
  }

  try {
    final DataSnapshot dataSnapshot = await withFirebaseRequestTimeout(
      () => FirebaseDatabase.instance
          .ref('$_firebaseRoomsNode/$roomId/invitees')
          .get(),
    );

    final List? players = dataSnapshot.value as List?;

    if (players == null) {
      return [];
    }

    return players.cast<String>().toList();
  } on FirebaseException catch (error) {
    if (!_isPermissionDeniedError(error)) {
      logger.w('getPlayersInRoom failed: $error');
    }
    return [];
  } catch (error) {
    if (!_isPermissionDeniedError(error)) {
      logger.w('getPlayersInRoom failed: $error');
    }
    return [];
  }
}

/// Sets the list of players in the specified room.
///
/// If the app is running offline, this method does nothing.
/// Otherwise, it updates the list of players in the Firebase Realtime Database
/// for the specified room.
///
/// @param room The ID of the room to update the player list for.
/// @param playersNames The set of player names to set in the room.
void setPlayersInRoom(String room, Set<String> playersNames) {
  if (isRunningOffLine) {
    return;
  }

  useFirebase()
      .then((_) async {
        if (!backendReady) {
          return;
        }
        try {
          await withFirebaseRequestTimeout(
            () => FirebaseDatabase.instance
                .ref('$_firebaseRoomsNode/$room/invitees')
                .set(playersNames.toList()),
          );
        } on FirebaseException catch (error) {
          if (!_isPermissionDeniedError(error)) {
            logger.w('setPlayersInRoom failed: $error');
          }
        } catch (error) {
          if (!_isPermissionDeniedError(error)) {
            logger.w('setPlayersInRoom failed: $error');
          }
        }
      })
      .catchError((Object error) {
        if (!_isPermissionDeniedError(error)) {
          logger.w('setPlayersInRoom init failed: $error');
        }
      });
}

/// Sets up a listener for updates to the list of invitees in a room.
///
/// This method returns a [StreamSubscription] that can be used to cancel the
/// listener when it is no longer needed.
///
/// @param roomId The ID of the room to listen for invitee updates in.
/// @param onInviteesNamesChanged A callback function that is called when the
///     list of invitees changes.
/// @return A [StreamSubscription] that can be used to cancel the listener.
StreamSubscription onBackendInviteesUpdated(
  String roomId,
  void Function(List<String>) onInviteesNamesChanged,
) {
  return withFirebaseStreamTimeout(
    () => FirebaseDatabase.instance
        .ref('$_firebaseRoomsNode/$roomId/invitees')
        .onValue,
  ).listen(
    (DatabaseEvent event) {
      onInviteesNamesChanged(getInviteesFromDataSnapshot(event.snapshot));
    },
    onError: (Object error) {
      logger.w('onBackendInviteesUpdated listener error: $error');
    },
  );
}

/// Extracts the list of invitees from a Firebase DataSnapshot scoped to
/// the `rooms/$roomId/invitees` path.
List<String> getInviteesFromDataSnapshot(DataSnapshot snapshot) {
  if (!snapshot.exists) {
    return [];
  }
  final players = snapshot.value as List?;
  if (players == null) {
    return [];
  }
  return players.whereType<String>().toList();
}
