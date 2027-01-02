// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get account => 'Cuenta';

  @override
  String get actionFlip => 'Voltear';

  @override
  String get actionKnock => 'Tocar';

  @override
  String get actionStay => 'Plantarse';

  @override
  String get addAnotherPlayer => 'Anadir otro jugador';

  @override
  String get appleSignInFailed => 'Fallo el inicio de sesion con Apple.';

  @override
  String get appTitle => 'VTeam Cards';

  @override
  String get backendUnreachable =>
      'No se puede conectar con el servidor del juego. Se muestra lo disponible sin conexión.';

  @override
  String get cancel => 'Cancelar';

  @override
  String cardCountTooltip(int count) {
    return '$count\\ncartas';
  }

  @override
  String get cardFlipThree => 'Voltea tres';

  @override
  String get cardFreeze => 'Congelar';

  @override
  String get cardSecondChance => 'Segunda oportunidad';

  @override
  String get cardsTitle => 'Cards';

  @override
  String get chooseTableHint =>
      'Vuelve a abrir una mesa para jugar con el mismo grupo, o empieza una nueva.';

  @override
  String get chooseTableTitle => '¿Dónde jugáis?';

  @override
  String get clearScores => 'Borrar puntuaciones';

  @override
  String get closeGame => 'Cerrar partida';

  @override
  String get closeGameHint =>
      'El ganador se guarda en la clasificación y empieza una nueva partida.';

  @override
  String get closeGameNeedsScores =>
      'Anota puntos de al menos 2 jugadores antes de cerrar la partida.';

  @override
  String get closeGamePickWinner =>
      'Empate en la puntuación más baja. Toca al ganador.';

  @override
  String get closeGameTitle => '¿Cerrar esta partida?';

  @override
  String columnsByRows(int columns, int rows) {
    return '$columns x $rows';
  }

  @override
  String get confirm => 'Confirmar';

  @override
  String confirmDeleteRound(int round) {
    return 'Seguro que quieres eliminar la ronda $round?';
  }

  @override
  String get confirmNewGame =>
      'Seguro que quieres empezar una nueva partida? Se perderan todas las puntuaciones.';

  @override
  String get continueSheet => 'Continuar la hoja actual';

  @override
  String get corrections => 'Correcciones';

  @override
  String get correctionsAll => 'Todo';

  @override
  String get correctionsApprove => 'Aprobar';

  @override
  String get correctionsApproved => 'Aprobada';

  @override
  String get correctionsBackendRequired =>
      'La revision de correcciones requiere conexion con el backend.';

  @override
  String get correctionsCorrectedValue => 'Valor corregido';

  @override
  String get correctionsDecisionSaved => 'Decision de revision guardada';

  @override
  String get correctionsDetectedValue => 'Valor detectado';

  @override
  String get correctionsNoApproved =>
      'No se encontraron correcciones aprobadas.';

  @override
  String get correctionsNoData => 'No se encontraron correcciones.';

  @override
  String get correctionsNoPending =>
      'No hay correcciones pendientes de revision.';

  @override
  String get correctionsNoRejected =>
      'No se encontraron correcciones rechazadas.';

  @override
  String get correctionsPending => 'Pendientes';

  @override
  String get correctionsReject => 'Rechazar';

  @override
  String get correctionsRejected => 'Rechazada';

  @override
  String get correctionsReviewerOnly =>
      'Solo los usuarios del grupo reviewer pueden acceder a esta pantalla.';

  @override
  String get correctionsReviewStatus => 'Estado de la revision';

  @override
  String get correctionsSubmittedAt => 'Enviado';

  @override
  String get correctionsSubmittedBy => 'Enviado por';

  @override
  String get correctionsTitle => 'Correcciones de entrenamiento';

  @override
  String get correctionsWebOnly =>
      'La revision de correcciones esta disponible actualmente en la web.';

  @override
  String get deleteLastRow => 'Eliminar ultima fila';

  @override
  String get done => 'Hecho';

  @override
  String get editInitials => 'Editar iniciales';

  @override
  String get editName => 'Cambiar nombre';

  @override
  String get editPlayers => 'Editar jugadores';

  @override
  String get email => 'Correo electronico';

  @override
  String errorLoadingScores(String error) {
    return 'Error al cargar las puntuaciones: $error';
  }

  @override
  String eventBusted(String player) {
    return '$player se pasó';
  }

  @override
  String eventDrew(String player) {
    return '$player robó una carta';
  }

  @override
  String eventFlipped(String player, String cards) {
    return '$player volteó $cards';
  }

  @override
  String eventFlippedSeven(String player) {
    return '¡$player volteó 7 números!';
  }

  @override
  String eventFroze(String player, String target) {
    return '$player jugó Congelar contra $target';
  }

  @override
  String eventGaveSecondChance(String player, String target) {
    return '$player dio a $target una segunda oportunidad';
  }

  @override
  String eventHas31(String player) {
    return '¡$player tiene 31!';
  }

  @override
  String eventKnocked(String player) {
    return '$player tocó';
  }

  @override
  String eventMadeFlipThree(String player, String target) {
    return '$player jugó Voltea tres contra $target';
  }

  @override
  String eventSaved(String player) {
    return 'Una segunda oportunidad salvó a $player';
  }

  @override
  String eventStayed(String player) {
    return '$player se plantó';
  }

  @override
  String eventTookDiscard(String player, String cards) {
    return '$player tomó $cards';
  }

  @override
  String get exit => 'Salir';

  @override
  String get finalRound => 'Ronda final';

  @override
  String finalRoundBeat(String player) {
    return 'Ronda final: vence a $player';
  }

  @override
  String finalRoundYouHaveToBeat(String turnText, String attacker) {
    return 'Ronda final. $turnText. Tienes que vencer a $attacker';
  }

  @override
  String get findTableByName => 'Buscar una mesa por nombre';

  @override
  String get flip7 => 'Flip 7';

  @override
  String get flip7Hint => '7 números distintos, sin repetir';

  @override
  String get fullName => 'Nombre completo';

  @override
  String get gameClosed => 'Partida cerrada';

  @override
  String gameClosedWinner(String name) {
    return '¡$name gana!';
  }

  @override
  String get gameOver => 'Fin de la partida';

  @override
  String get gameOverTitle => 'FIN DE LA PARTIDA';

  @override
  String get gameRules => 'Reglas del juego';

  @override
  String get gamesWon => 'Partidas ganadas';

  @override
  String get golf9Cards => '9 Cartas';

  @override
  String get golf9CardsFull => 'Golf 9 Cartas';

  @override
  String get googleSignInFailed => 'Fallo el inicio de sesion con Google.';

  @override
  String get guest => 'Invitado';

  @override
  String get guestNamePrompt =>
      'Los demás verán este nombre en la mesa y puede quedar en su historial. Elige uno que nadie más use allí.';

  @override
  String get guestNameTitle => '¿Cómo te llamas?';

  @override
  String get guestStatsNote =>
      'Los invitados no tienen estadísticas ni puesto en la clasificación, y nada pasa a una cuenta más adelante. Tu nombre puede quedar en el historial de las mesas donde juegas. Este dispositivo lo recuerda para la próxima vez.';

  @override
  String get guestTablesNote =>
      'Los invitados no tienen lista de mesas. Inicia sesión para conservar las tuyas.';

  @override
  String get guideDiscard => 'Toca la carta que quieres descartar.';

  @override
  String get guideDraw => 'Roba una carta de uno de los montones';

  @override
  String get guideDrawOrKnock => 'Roba una carta de cualquier pila, o toca.';

  @override
  String get guideFlip => 'Da la vuelta a una de tus cartas ocultas';

  @override
  String get guideFlipFirst => 'Voltea tu primera carta.';

  @override
  String get guideFlipOrStay =>
      'Voltea otra carta, o plántate y guarda tus puntos.';

  @override
  String get guideFlipThree => '¿Quién tiene que voltear tres cartas?';

  @override
  String get guideFreeze => '¿Quién tiene que parar ahora?';

  @override
  String guideLastTurn(String player) {
    return '$player ha tocado. Es tu último turno.';
  }

  @override
  String get guideSecondChance =>
      'Ya tienes una. ¿Quién recibe esta segunda oportunidad?';

  @override
  String get guideSwap => 'Cámbiala por una de tus cartas';

  @override
  String get guideSwapOrDiscard =>
      'Cámbiala por una de tus cartas o descártala';

  @override
  String handPoints(int points) {
    return 'Tu mano: $points';
  }

  @override
  String get identityChangeableLater => 'Puedes cambiar esto mas tarde';

  @override
  String get identityFirstSubtitle => 'Los demas veran este nombre en la mesa.';

  @override
  String get identityFirstTitle => 'Quien eres?';

  @override
  String get identityHostHint => 'Eres el anfitrion.';

  @override
  String get identityJoinHint => 'Tienes un enlace o el nombre de la mesa.';

  @override
  String get identitySignInWithApple => 'Iniciar sesion con Apple';

  @override
  String get identitySignInWithGoogle => 'Iniciar sesion con Google';

  @override
  String get instructionsFlip7 =>
      '- Consigue la mayor cantidad de puntos. La primera ronda que termine con alguien en 200 decide la partida.\n- En tu turno, voltea una carta o plántate. Si te plantas, guardas los puntos que tienes delante.\n- Si volteas un número que ya tienes, te pasas: cero puntos en esta ronda.\n- Siete números distintos terminan la ronda al instante y dan 15 puntos más.\n- Hay un 1, dos 2, y así hasta doce 12, y un solo 0.\n- **x2** duplica tus números. **+2** a **+10** se suman después.\n- **Congelar**: el jugador que elijas para y guarda sus puntos.\n- **Voltea tres**: el jugador que elijas voltea tres cartas.\n- **Segunda oportunidad**: te salva una vez de un número repetido.\n\n\nMás información [Flip 7](https://www.geekyhobbies.com/flip-7-rules/)';

  @override
  String get instructionsFrenchCards9 =>
      '- Intenta conseguir la puntuacion mas baja.\n- Elige una carta del mazo o del descarte.\n- Intercambia la carta elegida con una carta de tu cuadrícula de 3x3, o descartala y da la vuelta a una de tus cartas boca abajo.\n- Tres cartas del mismo valor en una fila o columna valen cero.\n- El primer jugador que revele sus nueve cartas desafia al resto y afirma tener la puntuacion mas baja.\n- Si otra persona consigue una puntuacion igual o menor, el retador duplica sus puntos.\n- Los jugadores quedan eliminados al superar 100 puntos.\n\n\nMas informacion [Wikipedia](https://en.wikipedia.org/wiki/Golf_(card_game))';

  @override
  String get instructionsSkyjo =>
      '- Intenta conseguir la puntuacion mas baja.\n- Elige una carta del mazo o del descarte.\n- Intercambia la carta elegida con una carta de tu cuadrícula de 4x3, o descartala y da la vuelta a una de tus cartas boca abajo.\n- Cuando 3 cartas del mismo valor se alinean en una columna, se mueven a la pila de descarte.\n- El primer jugador que revele todas sus cartas desafia al resto y afirma tener la puntuacion mas baja.\n- Si otra persona consigue una puntuacion igual o menor, el retador duplica sus puntos.\n\n\nMas informacion [Skyjo](https://www.geekyhobbies.com/how-to-play-skyjo-card-game-rules-and-instructions/)';

  @override
  String get instructionsThirtyOne =>
      '- Cada uno tiene 3 cartas. Solo cuenta tu mejor palo: el as vale 11, las figuras 10 y las demás su número.\n- En tu turno, roba una carta de cualquier pila y descarta una. Una carta tomada del descarte no puede volver enseguida.\n- En lugar de robar, puedes tocar. Los demás tienen entonces un turno más.\n- La mano más baja pierde una vida; si varias empatan, cada una la pierde.\n- Si quien tocó tiene sola la mano más baja, pierde 2 vidas. Si empata, se salva.\n- Exactamente 31 termina la ronda al instante y los demás pierden una vida.\n- Empiezas con 3 vidas. Sin vidas te queda una última oportunidad. Gana el último que quede.\n\n\nMás información [31](https://www.pagat.com/draw/scat.html)';

  @override
  String get invitePlayerWithQr => 'Invitar a un jugador con QR';

  @override
  String itsPlayersTurn(String player) {
    return 'Es el turno de $player';
  }

  @override
  String itsYourTurn(String player) {
    return 'Es tu turno $player';
  }

  @override
  String get join => 'Unirse';

  @override
  String get joinExistingGame => 'Unirse a una partida';

  @override
  String get joinGameTitle => 'Unirse a la partida';

  @override
  String get joinScoreSheet => 'Unirse a una hoja';

  @override
  String get joinScoreSheetHint =>
      'Escanea el QR o escribe el nombre de la mesa';

  @override
  String get joinScoreSheetPrompt =>
      'Escanea el codigo QR del anfitrion con tu camara, o escribe el nombre de la mesa que aparece en su hoja.';

  @override
  String get language => 'Idioma';

  @override
  String get languageEnglish => '🇬🇧\nEN';

  @override
  String get languageFrench => '🇫🇷\nFR';

  @override
  String get languagePortuguesePortugal => '🇵🇹\nPT';

  @override
  String get languageSpanish => '🇪🇸\nES';

  @override
  String get last => 'ULTIMO';

  @override
  String get lastChance => 'Última';

  @override
  String get leaderboard => 'Clasificación';

  @override
  String leaderboardAverage(String score) {
    return 'Prom. $score';
  }

  @override
  String leaderboardBest(int score) {
    return 'Mejor $score';
  }

  @override
  String get leaderboardChooseTable => 'Elegir una mesa';

  @override
  String get leaderboardEmpty =>
      'Aún no hay partidas. Termina una partida para entrar en la clasificación.';

  @override
  String leaderboardGamesPlayed(int count) {
    return '$count jugadas';
  }

  @override
  String get leaderboardGlobal => 'Mundial';

  @override
  String get leaderboardHint => 'Mira quién gana más';

  @override
  String get leaderboardMyStats => 'Mis estadísticas';

  @override
  String get leaderboardNoStats =>
      'Termina una partida para empezar tus estadísticas.';

  @override
  String get leaderboardNoTables =>
      'Tus mesas aparecen aquí cuando terminas una partida.';

  @override
  String leaderboardRank(int rank) {
    return 'Puesto #$rank';
  }

  @override
  String get leaderboardTables => 'Mis mesas';

  @override
  String leaderboardWinRate(int percent) {
    return '$percent % ganadas';
  }

  @override
  String get leaderboardWins => 'Victorias';

  @override
  String livesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vidas',
      one: '$count vida',
    );
    return '$_temp0';
  }

  @override
  String get livesLeft => 'Vidas';

  @override
  String get lobbyAddPlayer => 'Añadir un jugador';

  @override
  String get lobbyInviteHint =>
      'Tus amigos también pueden unirse con el nombre de la mesa o un enlace compartido.';

  @override
  String get newGame => 'Nueva partida';

  @override
  String get newTable => 'Mesa nueva';

  @override
  String get newTableForThisGroup =>
      'Mesa nueva para este grupo. Puedes cambiarle el nombre.';

  @override
  String get nextRound => 'Siguiente ronda';

  @override
  String get noCardsAvailableToDraw => 'No hay cartas disponibles para robar.';

  @override
  String get noOne => 'Nadie';

  @override
  String get noOpenTables => 'No hay mesas abiertas ahora mismo.';

  @override
  String get noTablesYet => 'Aún no tienes mesas para este juego.';

  @override
  String get notAllowed => 'No permitido!';

  @override
  String get notYourTurn => 'No es tu turno!';

  @override
  String get pileDiscard => 'Descarte';

  @override
  String get pileDraw => 'Mazo';

  @override
  String get play => 'Jugar';

  @override
  String get playAgain => 'Jugar de nuevo';

  @override
  String get playAsGuest => 'Jugar como invitado';

  @override
  String get playAsGuestHint => 'Solo un nombre. Sin estadísticas.';

  @override
  String get player => 'Jugador';

  @override
  String playerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jugadores',
      one: '1 jugador',
    );
    return '$_temp0';
  }

  @override
  String playerIsPlaying(String player) {
    return 'Juega $player';
  }

  @override
  String get players => 'Jugadores';

  @override
  String playerWonTimesAtTable(String player, int count, String table) {
    return '$player gano $count veces en la mesa $table';
  }

  @override
  String playForAction(String player) {
    return 'Jugar por $player';
  }

  @override
  String get playForConfirm => 'Jugar';

  @override
  String get playForHint =>
      'Hazlo solo si no está o necesita ayuda. Sus cartas se muestran aquí hasta que termine este turno.';

  @override
  String get playForStop => 'Parar';

  @override
  String playForTitle(String player) {
    return '¿Jugar por $player?';
  }

  @override
  String playingAs(String name) {
    return 'Juegas como $name';
  }

  @override
  String get playingAsGuestHint =>
      'Sin estadísticas. Mira por qué iniciar sesión.';

  @override
  String playingFor(String player) {
    return 'Juegas por $player';
  }

  @override
  String get playInPerson => 'Jugar en persona';

  @override
  String get playInPersonDescription =>
      'Jueguen con cartas reales. Una persona anota, o todos actualizan la misma hoja.';

  @override
  String get playInPersonHint => 'Cartas reales, la app lleva los puntos';

  @override
  String get playModeTitle => 'Como van a jugar?';

  @override
  String get playOnline => 'Jugar en linea';

  @override
  String get playOnlineDescription =>
      'Cada uno ve cartas virtuales en su dispositivo. Los puntos se cuentan solos.';

  @override
  String get playOnlineHint => 'Cartas virtuales, puntuacion automatica';

  @override
  String readyToPlayPlayersAtTable(int count) {
    return 'Todo listo para jugar. $count jugadores en la mesa.';
  }

  @override
  String get remove => 'Eliminar';

  @override
  String get removePlayer => 'Eliminar jugador';

  @override
  String removePlayerConfirmation(String playerName) {
    return 'Seguro que quieres eliminar a \"$playerName\"?';
  }

  @override
  String get retry => 'Reintentar';

  @override
  String get roundOver => 'Fin de la ronda';

  @override
  String roundPoints(int points) {
    return 'Esta ronda: $points';
  }

  @override
  String rounds(int count) {
    return '$count Rondas';
  }

  @override
  String get save => 'Guardar';

  @override
  String get saveResultAndNewGame => 'Cerrar y guardar resultado';

  @override
  String get scanCameraError => 'Error de camara: ';

  @override
  String get scanCard => 'Contar cartas';

  @override
  String get scanCardHint => 'Suma una mano con la camara';

  @override
  String get scanCardTitle => 'Contar cartas';

  @override
  String get scanCorrectCardValueTitle => 'Corregir valor de la carta';

  @override
  String get scanCorrectionRequiresSignIn =>
      'Inicia sesion con una cuenta para corregir los valores de las cartas.';

  @override
  String get scanCorrectionSaved =>
      'Correccion guardada para el reentrenamiento del modelo';

  @override
  String get scanFailedDecode => 'No se pudo decodificar la imagen capturada.';

  @override
  String get scanMacosPhotoHint =>
      'En macOS, elige una foto de una carta de tu biblioteca para escanearla.';

  @override
  String get scanModelError => 'No se pudo cargar el modelo: ';

  @override
  String get scanModelLoading =>
      'El modelo aun se esta cargando. Espera un momento.';

  @override
  String get scanNoCameraFound =>
      'No se encontro ninguna camara en este dispositivo.';

  @override
  String get scanQrToJoin => 'Escanea para unirte a esta mesa.';

  @override
  String get scanRankAce => 'As (1)';

  @override
  String get scanRankAceTitle => 'As (1)';

  @override
  String get scanRankJack => 'S (11)';

  @override
  String get scanRankJackTitle => 'Sota (11)';

  @override
  String get scanRankJoker => 'Joker (-2)';

  @override
  String get scanRankKing => 'R (0)';

  @override
  String get scanRankKingTitle => 'Rey (0)';

  @override
  String get scanRankQueen => 'D (12)';

  @override
  String get scanRankQueenTitle => 'Reina (12)';

  @override
  String get scanTapToCorrect =>
      'Toca una burbuja de valor de carta para corregirla';

  @override
  String get scanWebPhotoHint =>
      'Elige una foto de una carta de tu dispositivo para escanearla.';

  @override
  String get scoreSheetNotFound =>
      'No se encontro ninguna hoja con ese nombre de mesa.';

  @override
  String get selectTableToJoin => 'Selecciona una mesa';

  @override
  String get signIn => 'Iniciar sesion';

  @override
  String get signInBenefitProfile => 'Tu foto en la clasificación';

  @override
  String get signInBenefitStats => 'Tus estadísticas en todas partes';

  @override
  String get signInBenefitsTitle => '¿Por qué iniciar sesión?';

  @override
  String get signInBenefitTables => 'Reabre tus mesas donde sea';

  @override
  String get signOut => 'Cerrar sesion';

  @override
  String get signOutFailed => 'Fallo al cerrar sesion.';

  @override
  String get skyjo => 'Skyjo';

  @override
  String get startGame => 'Iniciar partida';

  @override
  String get starting => 'Iniciando';

  @override
  String get startNewGameWithQr => 'Iniciar con QR';

  @override
  String get startScoreSheet => 'Nueva hoja de puntos';

  @override
  String get startScoreSheetHint => 'Anota solo o comparte un codigo QR';

  @override
  String get startTable => 'Crear mesa';

  @override
  String get statusBrb => 'Ahora vuelvo';

  @override
  String get statusBusted => 'Pasado';

  @override
  String get statusFeelingGood => 'Todo bien!';

  @override
  String get statusFrozen => 'Congelado';

  @override
  String get statusKnocked => 'Tocó';

  @override
  String get statusLabel => 'Estado';

  @override
  String get statusOhNo => 'Ay no!';

  @override
  String get statusOut => 'Fuera';

  @override
  String get statusStayed => 'Plantado';

  @override
  String get statusThinking => 'Pensando...';

  @override
  String get statusVoila => 'Listo!';

  @override
  String get table => 'Mesa';

  @override
  String get tableForThisGroup => 'Este grupo ya juega en esta mesa.';

  @override
  String tableLabel(String table) {
    return 'Mesa: \"$table\"';
  }

  @override
  String get tableNameTaken => 'Otra mesa ya usa ese nombre.';

  @override
  String get tableNotFound => 'No hay ninguna mesa con ese nombre.';

  @override
  String get tableRename => 'Renombrar mesa';

  @override
  String get thirtyOne => '31';

  @override
  String get thirtyOneHint => '3 cartas, lo más cerca de 31 en un palo';

  @override
  String get thisGame => 'Esta partida';

  @override
  String get typeOfOAuthUsed => 'Tipo de OAuth usado';

  @override
  String get waitForYourTurnSmiley => 'Espera tu turno :)';

  @override
  String waitingDiscard(String player) {
    return 'Esperando a que $player descarte una carta.';
  }

  @override
  String waitingDrawOrKnock(String player) {
    return 'Esperando a que $player robe o toque.';
  }

  @override
  String waitingFlipOrStay(String player) {
    return 'Esperando a que $player voltee o se plante.';
  }

  @override
  String waitingLastTurn(String player) {
    return 'Esperando a que $player juegue su último turno.';
  }

  @override
  String waitingTarget(String player, String card) {
    return 'Esperando a que $player elija quién recibe $card.';
  }

  @override
  String get waitingForMorePlayers =>
      'Esperando a que se unan mas jugadores...';

  @override
  String get waitYourTurn => 'Espera tu turno!';

  @override
  String get whatTypeOfGame => 'Que tipo de juego?';

  @override
  String get whoIsPlayingHint =>
      'Añade a todos los jugadores. Buscaremos vuestra mesa para este juego o crearemos una nueva.';

  @override
  String get whoIsPlayingQrHint =>
      'Quien escanee se une a esta hoja. También puedes escribir nombres abajo.';

  @override
  String get whoIsPlayingTitle => '¿Quién juega?';

  @override
  String get you => 'Tú';

  @override
  String get youAreDone => 'Has terminado.';

  @override
  String get yourTurn => 'Tu turno';
}
