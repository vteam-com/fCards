// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get account => 'Compte';

  @override
  String get actionFlip => 'Retourner';

  @override
  String get actionKnock => 'Frapper';

  @override
  String get actionStay => 'Rester';

  @override
  String get addAnotherPlayer => 'Ajouter un autre joueur';

  @override
  String get appleSignInFailed => 'Échec de la connexion Apple.';

  @override
  String get appTitle => 'VTeam Cards';

  @override
  String get backendUnreachable =>
      'Impossible de joindre le serveur de jeu. Affichage de ce qui est disponible hors ligne.';

  @override
  String get cancel => 'Annuler';

  @override
  String cardCountTooltip(int count) {
    return '$count\ncartes';
  }

  @override
  String get cardFlipThree => 'Trois cartes';

  @override
  String get cardFreeze => 'Gel';

  @override
  String get cardSecondChance => 'Seconde chance';

  @override
  String get cardsTitle => 'Cards';

  @override
  String get chooseTableHint =>
      'Rouvrez une table pour jouer avec le même groupe, ou créez-en une nouvelle.';

  @override
  String get chooseTableTitle => 'Où jouez-vous ?';

  @override
  String get clearScores => 'Effacer les scores';

  @override
  String get closeGame => 'Terminer';

  @override
  String get closeGameHint =>
      'Le gagnant est enregistré au classement et une nouvelle partie commence.';

  @override
  String get closeGameNeedsScores =>
      'Entrez les scores d\'au moins 2 joueurs avant de terminer la partie.';

  @override
  String get closeGamePickWinner =>
      'Égalité pour le score le plus bas. Touchez le gagnant.';

  @override
  String get closeGameTitle => 'Terminer cette partie ?';

  @override
  String columnsByRows(int columns, int rows) {
    return '$columns x $rows';
  }

  @override
  String get confirm => 'Confirmer';

  @override
  String confirmDeleteRound(int round) {
    return 'Êtes-vous sûr de vouloir supprimer le tour $round ?';
  }

  @override
  String get confirmNewGame =>
      'Êtes-vous sûr de vouloir commencer une nouvelle partie ? Tous les scores seront perdus.';

  @override
  String get continueSheet => 'Reprendre la feuille en cours';

  @override
  String get corrections => 'Révisions';

  @override
  String get correctionsAll => 'Tout';

  @override
  String get correctionsApprove => 'Approuver';

  @override
  String get correctionsApproved => 'Approuvé';

  @override
  String get correctionsBackendRequired =>
      'La revue des corrections nécessite une connexion au backend.';

  @override
  String get correctionsCorrectedValue => 'Valeur corrigée';

  @override
  String get correctionsDecisionSaved => 'Décision de revue enregistrée';

  @override
  String get correctionsDetectedValue => 'Valeur détectée';

  @override
  String get correctionsNoApproved => 'Aucune correction approuvée.';

  @override
  String get correctionsNoData => 'Aucune correction trouvée.';

  @override
  String get correctionsNoPending => 'Aucune correction en attente de revue.';

  @override
  String get correctionsNoRejected => 'Aucune correction rejetée.';

  @override
  String get correctionsPending => 'En attente';

  @override
  String get correctionsReject => 'Rejeter';

  @override
  String get correctionsRejected => 'Rejeté';

  @override
  String get correctionsReviewerOnly =>
      'Seuls les utilisateurs du groupe reviewer peuvent accéder à cet écran.';

  @override
  String get correctionsReviewStatus => 'Statut de revue';

  @override
  String get correctionsSubmittedAt => 'Soumis';

  @override
  String get correctionsSubmittedBy => 'Soumis par';

  @override
  String get correctionsTitle => 'Corrections d\'entraînement';

  @override
  String get correctionsWebOnly =>
      'La revue des corrections est actuellement disponible sur le web.';

  @override
  String get deleteLastRow => 'Supprimer la dernière ligne';

  @override
  String get done => 'Terminé';

  @override
  String get editInitials => 'Modifier les initiales';

  @override
  String get editName => 'Modifier le nom';

  @override
  String get editPlayers => 'Modifier les joueurs';

  @override
  String get email => 'E-mail';

  @override
  String errorLoadingScores(String error) {
    return 'Erreur lors du chargement des scores : $error';
  }

  @override
  String eventBusted(String player) {
    return '$player a sauté';
  }

  @override
  String eventDrew(String player) {
    return '$player a pioché une carte';
  }

  @override
  String eventFlipped(String player, String cards) {
    return '$player a retourné $cards';
  }

  @override
  String eventFlippedSeven(String player) {
    return '$player a retourné 7 nombres !';
  }

  @override
  String eventFroze(String player, String target) {
    return '$player a joué Gel sur $target';
  }

  @override
  String eventGaveSecondChance(String player, String target) {
    return '$player a donné une seconde chance à $target';
  }

  @override
  String eventHas31(String player) {
    return '$player a 31 !';
  }

  @override
  String eventKnocked(String player) {
    return '$player a frappé';
  }

  @override
  String eventMadeFlipThree(String player, String target) {
    return '$player a joué Trois cartes sur $target';
  }

  @override
  String eventSaved(String player) {
    return 'Une seconde chance a sauvé $player';
  }

  @override
  String eventStayed(String player) {
    return '$player est resté';
  }

  @override
  String eventTookDiscard(String player, String cards) {
    return '$player a pris $cards';
  }

  @override
  String get exit => 'Quitter';

  @override
  String get finalRound => 'Dernier tour';

  @override
  String finalRoundBeat(String player) {
    return 'Dernier tour : battez $player';
  }

  @override
  String finalRoundYouHaveToBeat(String turnText, String attacker) {
    return 'Dernier tour. $turnText. Vous devez battre $attacker';
  }

  @override
  String get findTableByName => 'Trouver une table par son nom';

  @override
  String get flip7 => 'Flip 7';

  @override
  String get flip7Hint => '7 nombres différents, sans doublon';

  @override
  String get fullName => 'Nom complet';

  @override
  String get gameClosed => 'Partie terminée';

  @override
  String gameClosedWinner(String name) {
    return '$name gagne !';
  }

  @override
  String get gameOver => 'Fin de partie';

  @override
  String get gameOverTitle => 'FIN DE PARTIE';

  @override
  String get gameRules => 'Règles du jeu';

  @override
  String get gamesWon => 'Parties gagnées';

  @override
  String get golf9Cards => '9 Cartes';

  @override
  String get golf9CardsFull => 'Golf 9 Cartes';

  @override
  String get googleSignInFailed => 'Échec de la connexion Google.';

  @override
  String get guest => 'Invité';

  @override
  String get guestNamePrompt =>
      'Les autres voient ce nom à la table et il peut rester dans son historique. Choisissez-en un que personne d\'autre n\'y utilise.';

  @override
  String get guestNameTitle => 'Comment vous appelez-vous ?';

  @override
  String get guestStatsNote =>
      'Les invités n\'ont ni statistiques ni place au classement, et rien ne passe sur un compte plus tard. Votre nom peut rester dans l\'historique des tables où vous jouez. Cet appareil le retient pour la prochaine fois.';

  @override
  String get guestTablesNote =>
      'Les invités n\'ont pas de liste de tables. Connectez-vous pour garder les vôtres.';

  @override
  String get guideDiscard => 'Touchez la carte à défausser.';

  @override
  String get guideDraw => 'Piochez une carte dans l\'une des piles';

  @override
  String get guideDrawOrKnock => 'Piochez dans une des piles, ou frappez.';

  @override
  String get guideFlip => 'Retournez une de vos cartes cachées';

  @override
  String get guideFlipFirst => 'Retournez votre première carte.';

  @override
  String get guideFlipOrStay =>
      'Retournez une autre carte, ou restez et gardez vos points.';

  @override
  String get guideFlipThree => 'Qui doit retourner trois cartes ?';

  @override
  String get guideFreeze => 'Qui doit s\'arrêter maintenant ?';

  @override
  String guideLastTurn(String player) {
    return '$player a frappé. C\'est votre dernier tour.';
  }

  @override
  String get guideSecondChance =>
      'Vous en avez déjà une. Qui reçoit cette seconde chance ?';

  @override
  String get guideSwap => 'Échangez-la avec une de vos cartes';

  @override
  String get guideSwapOrDiscard =>
      'Échangez-la avec une de vos cartes ou défaussez-la';

  @override
  String handPoints(int points) {
    return 'Votre main : $points';
  }

  @override
  String get identityChangeableLater => 'Vous pouvez changer ça plus tard';

  @override
  String get identityFirstSubtitle => 'Les autres joueurs voient ce nom.';

  @override
  String get identityFirstTitle => 'Qui êtes-vous ?';

  @override
  String get identityHostHint => 'Vous êtes l\'hôte.';

  @override
  String get identityJoinHint => 'Vous avez un lien ou un nom de table.';

  @override
  String get identitySignInWithApple => 'Se connecter avec Apple';

  @override
  String get identitySignInWithGoogle => 'Se connecter avec Google';

  @override
  String get instructionsFlip7 =>
      '- Visez le plus de points. La première manche qui se termine avec quelqu\'un à 200 décide de la partie.\n- À votre tour, retournez une carte ou restez. En restant, vous gardez les points devant vous.\n- Si vous retournez un nombre que vous avez déjà, vous sautez : aucun point pour cette manche.\n- Sept nombres différents terminent aussitôt la manche et rapportent 15 points de plus.\n- Il y a un 1, deux 2, et ainsi de suite jusqu\'à douze 12, et un seul 0.\n- **x2** double vos nombres. **+2** à **+10** s\'ajoutent ensuite.\n- **Gel** : le joueur choisi s\'arrête et garde ses points.\n- **Trois cartes** : le joueur choisi retourne trois cartes.\n- **Seconde chance** : vous sauve une fois d\'un doublon.\n\n\nEn savoir plus [Flip 7](https://www.geekyhobbies.com/flip-7-rules/)';

  @override
  String get instructionsFrenchCards9 =>
      '- Visez le score le plus bas.\n- Choisissez une carte depuis le paquet ou la défausse.\n- Échangez la carte choisie avec une carte de votre grille 3x3, ou défaussez-la et retournez une de vos cartes cachées.\n- Trois cartes de même rang sur une ligne ou une colonne valent zéro.\n- Le premier joueur à révéler ses neuf cartes défie les autres et revendique le meilleur score.\n- Si quelqu\'un obtient un score égal ou inférieur, le challenger double ses points !\n- Les joueurs sont éliminés après 100 points.\n\n\nEn savoir plus [Wikipedia](https://en.wikipedia.org/wiki/Golf_(card_game))';

  @override
  String get instructionsSkyjo =>
      '- Visez le score le plus bas.\n- Choisissez une carte depuis le paquet ou la défausse.\n- Échangez la carte choisie avec une carte de votre grille 4x3, ou défaussez-la et retournez une de vos cartes cachées.\n- Quand 3 cartes de même rang sont alignées dans une colonne, elles sont déplacées vers la défausse.\n- Le premier joueur à révéler toutes ses cartes défie les autres et revendique le meilleur score.\n- Si quelqu\'un obtient un score égal ou inférieur, le challenger double ses points !\n\n\nEn savoir plus [Skyjo](https://www.geekyhobbies.com/how-to-play-skyjo-card-game-rules-and-instructions/)';

  @override
  String get instructionsThirtyOne =>
      '- Chacun a 3 cartes. Seule votre meilleure couleur compte : l\'as vaut 11, les figures 10, les autres leur nombre.\n- À votre tour, piochez dans une des piles, puis défaussez une carte. Une carte prise à la défausse ne peut pas y retourner aussitôt.\n- Au lieu de piocher, vous pouvez frapper. Les autres ont alors encore un tour.\n- La main la plus basse perd une vie ; en cas d\'égalité, chacune en perd une.\n- Si la personne qui a frappé est seule la plus basse, elle perd 2 vies. En cas d\'égalité, elle est épargnée.\n- Exactement 31 termine aussitôt la manche et tous les autres perdent une vie.\n- Vous commencez avec 3 vies. Sans vie, il vous reste une dernière chance. La dernière personne en jeu gagne.\n\n\nEn savoir plus [31](https://www.pagat.com/draw/scat.html)';

  @override
  String get invitePlayerWithQr => 'Inviter un joueur avec QR';

  @override
  String itsPlayersTurn(String player) {
    return 'C\'est au tour de $player';
  }

  @override
  String itsYourTurn(String player) {
    return 'C\'est à vous, $player';
  }

  @override
  String get join => 'Rejoindre';

  @override
  String get joinExistingGame => 'Rejoindre une partie';

  @override
  String get joinGameTitle => 'Rejoindre';

  @override
  String get joinScoreSheet => 'Rejoindre une feuille';

  @override
  String get joinScoreSheetHint =>
      'Scannez le QR ou saisissez le nom de la table';

  @override
  String get joinScoreSheetPrompt =>
      'Scannez le code QR de l\'hôte avec votre caméra, ou saisissez le nom de table affiché sur sa feuille.';

  @override
  String get language => 'Langue';

  @override
  String get languageEnglish => '🇬🇧\nEN';

  @override
  String get languageFrench => '🇫🇷\nFR';

  @override
  String get languagePortuguesePortugal => '🇵🇹\nPT';

  @override
  String get languageSpanish => '🇪🇸\nES';

  @override
  String get last => 'DERNIER';

  @override
  String get lastChance => 'Dernière';

  @override
  String get leaderboard => 'Classement';

  @override
  String leaderboardAverage(String score) {
    return 'Moy. $score';
  }

  @override
  String leaderboardBest(int score) {
    return 'Meilleur $score';
  }

  @override
  String get leaderboardChooseTable => 'Choisir une table';

  @override
  String get leaderboardEmpty =>
      'Aucune partie enregistrée. Terminez une partie pour entrer au classement.';

  @override
  String leaderboardGamesPlayed(int count) {
    return '$count jouées';
  }

  @override
  String get leaderboardGlobal => 'Mondial';

  @override
  String get leaderboardHint => 'Qui gagne le plus ?';

  @override
  String get leaderboardMyStats => 'Mes statistiques';

  @override
  String get leaderboardNoStats =>
      'Terminez une partie pour lancer vos statistiques.';

  @override
  String get leaderboardNoTables =>
      'Vos tables apparaissent ici après une partie terminée.';

  @override
  String leaderboardRank(int rank) {
    return 'Rang n°$rank';
  }

  @override
  String get leaderboardTables => 'Mes tables';

  @override
  String leaderboardWinRate(int percent) {
    return '$percent % gagnées';
  }

  @override
  String get leaderboardWins => 'Victoires';

  @override
  String livesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vies',
      one: '$count vie',
    );
    return '$_temp0';
  }

  @override
  String get livesLeft => 'Vies';

  @override
  String get lobbyAddPlayer => 'Ajouter un joueur';

  @override
  String get lobbyInviteHint =>
      'Vos amis peuvent aussi rejoindre avec le nom de la table ou un lien partagé.';

  @override
  String get newGame => 'Nouvelle partie';

  @override
  String get newTable => 'Nouvelle table';

  @override
  String get newTableForThisGroup =>
      'Nouvelle table pour ce groupe. Vous pouvez changer son nom.';

  @override
  String get nextRound => 'Manche suivante';

  @override
  String get noCardsAvailableToDraw => 'Aucune carte disponible à piocher !';

  @override
  String get noOne => 'Personne';

  @override
  String get noOpenTables => 'Aucune table ouverte pour le moment.';

  @override
  String get noTablesYet => 'Vous n\'avez pas encore de table pour ce jeu.';

  @override
  String get notAllowed => 'Action non autorisée !';

  @override
  String get notYourTurn => 'Ce n\'est pas votre tour !';

  @override
  String get pileDiscard => 'Défausse';

  @override
  String get pileDraw => 'Pioche';

  @override
  String get play => 'Jouer';

  @override
  String get playAgain => 'Rejouer';

  @override
  String get playAsGuest => 'Jouer en tant qu\'invité';

  @override
  String get playAsGuestHint => 'Juste un nom. Sans statistiques.';

  @override
  String get player => 'Joueur';

  @override
  String playerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count joueurs',
      one: '1 joueur',
    );
    return '$_temp0';
  }

  @override
  String playerIsPlaying(String player) {
    return '$player joue';
  }

  @override
  String get players => 'Joueurs';

  @override
  String playerWonTimesAtTable(String player, int count, String table) {
    return '$player a gagné $count fois à la table $table';
  }

  @override
  String playForAction(String player) {
    return 'Jouer pour $player';
  }

  @override
  String get playForConfirm => 'Jouer';

  @override
  String get playForHint =>
      'À faire seulement en cas d\'absence ou de besoin d\'aide. Ses cartes s\'affichent ici jusqu\'à la fin de ce tour.';

  @override
  String get playForStop => 'Arrêter';

  @override
  String playForTitle(String player) {
    return 'Jouer pour $player ?';
  }

  @override
  String playingAs(String name) {
    return 'Vous jouez en tant que $name';
  }

  @override
  String get playingAsGuestHint => 'Sans statistiques. Pourquoi se connecter ?';

  @override
  String playingFor(String player) {
    return 'Vous jouez pour $player';
  }

  @override
  String get playInPerson => 'Jouer en personne';

  @override
  String get playInPersonDescription =>
      'Jouez avec de vraies cartes. Une personne note le score, ou tout le monde met à jour la même feuille.';

  @override
  String get playInPersonHint => 'Vraies cartes, l\'app tient le score';

  @override
  String get playModeTitle => 'Comment jouez-vous ?';

  @override
  String get playOnline => 'Jouer en ligne';

  @override
  String get playOnlineDescription =>
      'Chacun voit des cartes virtuelles sur son appareil. Les points sont comptés pour vous.';

  @override
  String get playOnlineHint => 'Cartes virtuelles, score automatique';

  @override
  String readyToPlayPlayersAtTable(int count) {
    return 'Prêt à jouer ! $count joueurs à la table.';
  }

  @override
  String get remove => 'Supprimer';

  @override
  String get removePlayer => 'Supprimer le joueur';

  @override
  String removePlayerConfirmation(String playerName) {
    return 'Êtes-vous sûr de vouloir supprimer \"$playerName\" ?';
  }

  @override
  String get retry => 'Réessayer';

  @override
  String get roundOver => 'Fin de la manche';

  @override
  String roundPoints(int points) {
    return 'Cette manche : $points';
  }

  @override
  String rounds(int count) {
    return '$count Tours';
  }

  @override
  String get save => 'Enregistrer';

  @override
  String get saveResultAndNewGame => 'Terminer et enregistrer';

  @override
  String get scanCameraError => 'Erreur de caméra : ';

  @override
  String get scanCard => 'Scanner une carte';

  @override
  String get scanCardHint => 'Totalisez une main avec la caméra';

  @override
  String get scanCardTitle => 'Scanner une carte';

  @override
  String get scanCorrectCardValueTitle => 'Corriger la valeur de la carte';

  @override
  String get scanCorrectionRequiresSignIn =>
      'Connectez-vous avec un compte pour corriger les valeurs des cartes.';

  @override
  String get scanCorrectionSaved =>
      'Correction enregistrée pour le réentraînement du modèle';

  @override
  String get scanFailedDecode => 'Impossible de décoder l\'image capturée.';

  @override
  String get scanMacosPhotoHint =>
      'Sur macOS, choisissez une photo de carte depuis votre photothèque pour scanner.';

  @override
  String get scanModelError => 'Impossible de charger le modèle : ';

  @override
  String get scanModelLoading =>
      'Le modèle est en cours de chargement — veuillez patienter.';

  @override
  String get scanNoCameraFound => 'Aucune caméra trouvée sur cet appareil.';

  @override
  String get scanQrToJoin => 'Scannez pour rejoindre cette table.';

  @override
  String get scanRankAce => 'As (1)';

  @override
  String get scanRankAceTitle => 'As (1)';

  @override
  String get scanRankJack => 'V (11)';

  @override
  String get scanRankJackTitle => 'Valet (11)';

  @override
  String get scanRankJoker => 'Joker (-2)';

  @override
  String get scanRankKing => 'R (0)';

  @override
  String get scanRankKingTitle => 'Roi (0)';

  @override
  String get scanRankQueen => 'D (12)';

  @override
  String get scanRankQueenTitle => 'Dame (12)';

  @override
  String get scanTapToCorrect =>
      'Appuyez sur une bulle de valeur de carte pour la corriger';

  @override
  String get scanWebPhotoHint =>
      'Choisissez une photo de carte depuis votre appareil pour scanner.';

  @override
  String get scoreSheetNotFound =>
      'Aucune feuille de score trouvée pour ce nom de table.';

  @override
  String get selectTableToJoin => 'Sélectionnez une table';

  @override
  String get signIn => 'Se connecter';

  @override
  String get signInBenefitProfile => 'Votre photo au classement';

  @override
  String get signInBenefitStats => 'Vos statistiques partout';

  @override
  String get signInBenefitsTitle => 'Pourquoi se connecter ?';

  @override
  String get signInBenefitTables => 'Rouvrez vos tables partout';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get signOutFailed => 'Échec de la déconnexion.';

  @override
  String get skyjo => 'Skyjo';

  @override
  String get startGame => 'Démarrer la partie';

  @override
  String get starting => 'Démarrage';

  @override
  String get startNewGameWithQr => 'Démarrer avec QR';

  @override
  String get startScoreSheet => 'Nouvelle feuille de score';

  @override
  String get startScoreSheetHint => 'Notez seul ou partagez un code QR';

  @override
  String get startTable => 'Créer une table';

  @override
  String get statusBrb => 'Reviens vite';

  @override
  String get statusBusted => 'Sauté';

  @override
  String get statusFeelingGood => 'Ça va !';

  @override
  String get statusFrozen => 'Gelé';

  @override
  String get statusKnocked => 'A frappé';

  @override
  String get statusLabel => 'Statut';

  @override
  String get statusOhNo => 'Oh non !';

  @override
  String get statusOut => 'Éliminé';

  @override
  String get statusStayed => 'Resté';

  @override
  String get statusThinking => 'Je réfléchis...';

  @override
  String get statusVoila => 'Voilà !';

  @override
  String get table => 'Table';

  @override
  String get tableForThisGroup => 'Ce groupe joue déjà à cette table.';

  @override
  String tableLabel(String table) {
    return 'Table : \"$table\"';
  }

  @override
  String get tableNameTaken => 'Une autre table porte déjà ce nom.';

  @override
  String get tableNotFound => 'Aucune table ne porte ce nom.';

  @override
  String get tableRename => 'Renommer la table';

  @override
  String get thirtyOne => '31';

  @override
  String get thirtyOneHint => '3 cartes, au plus près de 31 dans une couleur';

  @override
  String get thisGame => 'Cette partie';

  @override
  String get typeOfOAuthUsed => 'Type d\'OAuth utilise';

  @override
  String get waitForYourTurnSmiley => 'Attendez votre tour :)';

  @override
  String waitingDiscard(String player) {
    return '$player doit défausser une carte.';
  }

  @override
  String waitingDrawOrKnock(String player) {
    return '$player doit piocher ou frapper.';
  }

  @override
  String waitingFlipOrStay(String player) {
    return '$player doit retourner une carte ou rester.';
  }

  @override
  String waitingLastTurn(String player) {
    return '$player doit jouer son dernier tour.';
  }

  @override
  String waitingTarget(String player, String card) {
    return '$player doit choisir qui reçoit $card.';
  }

  @override
  String get waitingForMorePlayers => 'En attente d\'autres joueurs...';

  @override
  String get waitYourTurn => 'Attendez votre tour !';

  @override
  String get whatTypeOfGame => 'Quel type de jeu ?';

  @override
  String get whoIsPlayingHint =>
      'Ajoutez tous les joueurs. Nous retrouverons votre table pour ce jeu, ou en créerons une nouvelle.';

  @override
  String get whoIsPlayingQrHint =>
      'Les joueurs qui scannent rejoignent cette feuille. Vous pouvez aussi saisir des noms ci-dessous.';

  @override
  String get whoIsPlayingTitle => 'Qui joue ?';

  @override
  String get you => 'Vous';

  @override
  String get youAreDone => 'Vous avez terminé.';

  @override
  String get yourTurn => 'À vous';
}
