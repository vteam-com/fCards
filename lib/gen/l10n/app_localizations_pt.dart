// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get account => 'Conta';

  @override
  String get actionFlip => 'Virar';

  @override
  String get actionKnock => 'Bater';

  @override
  String get actionStay => 'Parar';

  @override
  String get addAnotherPlayer => 'Adicionar outro jogador';

  @override
  String get appleSignInFailed => 'Falha ao iniciar sessao com Apple.';

  @override
  String get appTitle => 'VTeam Cards';

  @override
  String get backendUnreachable =>
      'Não foi possível ligar ao servidor do jogo. A mostrar o que está disponível offline.';

  @override
  String get cancel => 'Cancelar';

  @override
  String cardCountTooltip(int count) {
    return '$count\\ncartas';
  }

  @override
  String get cardFlipThree => 'Vire três';

  @override
  String get cardFreeze => 'Congelar';

  @override
  String get cardSecondChance => 'Segunda chance';

  @override
  String get cardsTitle => 'Cards';

  @override
  String get chooseTableHint =>
      'Reabra uma mesa para jogar com o mesmo grupo ou comece uma nova.';

  @override
  String get chooseTableTitle => 'Onde estão a jogar?';

  @override
  String get clearScores => 'Limpar pontuacoes';

  @override
  String get closeGame => 'Terminar jogo';

  @override
  String get closeGameHint =>
      'O vencedor é salvo na classificação e começa um novo jogo.';

  @override
  String get closeGameNeedsScores =>
      'Insira pontuações de pelo menos 2 jogadores antes de terminar o jogo.';

  @override
  String get closeGamePickWinner =>
      'Empate na pontuação mais baixa. Toque no vencedor.';

  @override
  String get closeGameTitle => 'Terminar este jogo?';

  @override
  String columnsByRows(int columns, int rows) {
    return '$columns x $rows';
  }

  @override
  String get confirm => 'Confirmar';

  @override
  String confirmDeleteRound(int round) {
    return 'Tem a certeza de que quer apagar a ronda $round?';
  }

  @override
  String get confirmNewGame =>
      'Tem a certeza de que quer comecar um novo jogo? Todas as pontuacoes serao perdidas.';

  @override
  String get continueSheet => 'Continuar a folha atual';

  @override
  String get corrections => 'Correcoes';

  @override
  String get correctionsAll => 'Todas';

  @override
  String get correctionsApprove => 'Aprovar';

  @override
  String get correctionsApproved => 'Aprovada';

  @override
  String get correctionsBackendRequired =>
      'A revisao de correcoes requer ligacao ao backend.';

  @override
  String get correctionsCorrectedValue => 'Valor corrigido';

  @override
  String get correctionsDecisionSaved => 'Decisao de revisao guardada';

  @override
  String get correctionsDetectedValue => 'Valor detetado';

  @override
  String get correctionsNoApproved =>
      'Nao foram encontradas correcoes aprovadas.';

  @override
  String get correctionsNoData => 'Nao foram encontradas correcoes.';

  @override
  String get correctionsNoPending => 'Nao ha correcoes pendentes para rever.';

  @override
  String get correctionsNoRejected =>
      'Nao foram encontradas correcoes rejeitadas.';

  @override
  String get correctionsPending => 'Pendentes';

  @override
  String get correctionsReject => 'Rejeitar';

  @override
  String get correctionsRejected => 'Rejeitada';

  @override
  String get correctionsReviewerOnly =>
      'Apenas os utilizadores do grupo reviewer podem aceder a este ecra.';

  @override
  String get correctionsReviewStatus => 'Estado da revisao';

  @override
  String get correctionsSubmittedAt => 'Enviado em';

  @override
  String get correctionsSubmittedBy => 'Enviado por';

  @override
  String get correctionsTitle => 'Correcoes de treino';

  @override
  String get correctionsWebOnly =>
      'A revisao de correcoes esta atualmente disponivel na web.';

  @override
  String get deleteLastRow => 'Apagar ultima linha';

  @override
  String get done => 'Concluido';

  @override
  String get editInitials => 'Editar iniciais';

  @override
  String get editName => 'Editar nome';

  @override
  String get editPlayers => 'Editar jogadores';

  @override
  String get email => 'E-mail';

  @override
  String errorLoadingScores(String error) {
    return 'Erro ao carregar pontuacoes: $error';
  }

  @override
  String eventBusted(String player) {
    return '$player estourou';
  }

  @override
  String eventDrew(String player) {
    return '$player comprou uma carta';
  }

  @override
  String eventFlipped(String player, String cards) {
    return '$player virou $cards';
  }

  @override
  String eventFlippedSeven(String player) {
    return '$player virou 7 números!';
  }

  @override
  String eventFroze(String player, String target) {
    return '$player jogou Congelar em $target';
  }

  @override
  String eventGaveSecondChance(String player, String target) {
    return '$player deu uma segunda chance a $target';
  }

  @override
  String eventHas31(String player) {
    return '$player tem 31!';
  }

  @override
  String eventKnocked(String player) {
    return '$player bateu';
  }

  @override
  String eventMadeFlipThree(String player, String target) {
    return '$player jogou Vire três em $target';
  }

  @override
  String eventSaved(String player) {
    return 'Uma segunda chance salvou $player';
  }

  @override
  String eventStayed(String player) {
    return '$player parou';
  }

  @override
  String eventTookDiscard(String player, String cards) {
    return '$player pegou $cards';
  }

  @override
  String get exit => 'Sair';

  @override
  String get finalRound => 'Rodada final';

  @override
  String finalRoundBeat(String player) {
    return 'Rodada final: vença $player';
  }

  @override
  String finalRoundYouHaveToBeat(String turnText, String attacker) {
    return 'Ronda final. $turnText. Tem de vencer $attacker';
  }

  @override
  String get findTableByName => 'Procurar uma mesa pelo nome';

  @override
  String get flip7 => 'Flip 7';

  @override
  String get flip7Hint => '7 números diferentes, sem repetir';

  @override
  String get fullName => 'Nome completo';

  @override
  String get gameClosed => 'Jogo terminado';

  @override
  String gameClosedWinner(String name) {
    return '$name ganha!';
  }

  @override
  String get gameOver => 'Fim do jogo';

  @override
  String get gameOverTitle => 'FIM DO JOGO';

  @override
  String get gameRules => 'Regras do jogo';

  @override
  String get gamesWon => 'Jogos ganhos';

  @override
  String get golf9Cards => '9 Cartas';

  @override
  String get golf9CardsFull => 'Golf 9 Cartas';

  @override
  String get googleSignInFailed => 'Falha ao iniciar sessao com Google.';

  @override
  String get guest => 'Convidado';

  @override
  String get guestNamePrompt =>
      'Os outros veem este nome na mesa e ele pode ficar no histórico dela. Escolhe um que mais ninguém lá use.';

  @override
  String get guestNameTitle => 'Como te chamas?';

  @override
  String get guestStatsNote =>
      'Os convidados não têm estatísticas nem lugar na classificação, e nada passa para uma conta mais tarde. O teu nome pode ficar no histórico das mesas onde jogas. Este dispositivo memoriza-o para a próxima vez.';

  @override
  String get guestTablesNote =>
      'Os convidados não têm lista de mesas. Inicia sessão para guardares as tuas.';

  @override
  String get guideDiscard => 'Toque na carta para descartar.';

  @override
  String get guideDraw => 'Tire uma carta de uma das pilhas';

  @override
  String get guideDrawOrKnock => 'Compre uma carta de uma das pilhas, ou bata.';

  @override
  String get guideFlip => 'Vire uma das suas cartas escondidas';

  @override
  String get guideFlipFirst => 'Vire sua primeira carta.';

  @override
  String get guideFlipOrStay =>
      'Vire outra carta, ou pare e guarde seus pontos.';

  @override
  String get guideFlipThree => 'Quem tem que virar três cartas?';

  @override
  String get guideFreeze => 'Quem tem que parar agora?';

  @override
  String guideLastTurn(String player) {
    return '$player bateu. Esta é sua última vez.';
  }

  @override
  String get guideSecondChance =>
      'Você já tem uma. Quem recebe esta segunda chance?';

  @override
  String get guideSwap => 'Troque-a por uma das suas cartas';

  @override
  String get guideSwapOrDiscard =>
      'Troque-a por uma das suas cartas ou descarte-a';

  @override
  String handPoints(int points) {
    return 'Sua mão: $points';
  }

  @override
  String get identityChangeableLater => 'Podes alterar isto mais tarde';

  @override
  String get identityFirstSubtitle => 'Os outros veem este nome na mesa.';

  @override
  String get identityFirstTitle => 'Quem es?';

  @override
  String get identityHostHint => 'Es o anfitriao.';

  @override
  String get identityJoinHint => 'Tens uma ligacao ou o nome da mesa.';

  @override
  String get identitySignInWithApple => 'Iniciar sessao com Apple';

  @override
  String get identitySignInWithGoogle => 'Iniciar sessao com Google';

  @override
  String get instructionsFlip7 =>
      '- Faça o máximo de pontos. A primeira rodada que terminar com alguém em 200 decide o jogo.\n- Na sua vez, vire uma carta ou pare. Parar guarda os pontos à sua frente.\n- Se virar um número que já tem, você estoura: zero pontos nesta rodada.\n- Sete números diferentes terminam a rodada na hora e valem mais 15 pontos.\n- Há um 1, dois 2, e assim por diante até doze 12, e um único 0.\n- **x2** dobra seus números. **+2** a **+10** são somados depois.\n- **Congelar**: o jogador escolhido para e guarda os pontos.\n- **Vire três**: o jogador escolhido vira três cartas.\n- **Segunda chance**: salva você uma vez de um número repetido.\n\n\nSaiba mais [Flip 7](https://www.geekyhobbies.com/flip-7-rules/)';

  @override
  String get instructionsFrenchCards9 =>
      '- Tenta obter a pontuacao mais baixa.\n- Escolhe uma carta do baralho ou do descarte.\n- Troca a carta escolhida por uma carta da tua grelha 3x3, ou descarta-a e vira uma das tuas cartas viradas para baixo.\n- Tres cartas do mesmo valor numa linha ou coluna valem zero.\n- O primeiro jogador a revelar as suas nove cartas desafia os outros e afirma ter a pontuacao mais baixa.\n- Se outra pessoa obtiver uma pontuacao igual ou inferior, o desafiante duplica os seus pontos.\n- Os jogadores sao eliminados ao ultrapassar 100 pontos.\n\n\nSaber mais [Wikipedia](https://en.wikipedia.org/wiki/Golf_(card_game))';

  @override
  String get instructionsSkyjo =>
      '- Tenta obter a pontuacao mais baixa.\n- Escolhe uma carta do baralho ou do descarte.\n- Troca a carta escolhida por uma carta da tua grelha 4x3, ou descarta-a e vira uma das tuas cartas viradas para baixo.\n- Quando 3 cartas do mesmo valor se alinham numa coluna, sao movidas para a pilha de descarte.\n- O primeiro jogador a revelar todas as suas cartas desafia os outros e afirma ter a pontuacao mais baixa.\n- Se outra pessoa obtiver uma pontuacao igual ou inferior, o desafiante duplica os seus pontos.\n\n\nSaber mais [Skyjo](https://www.geekyhobbies.com/how-to-play-skyjo-card-game-rules-and-instructions/)';

  @override
  String get instructionsThirtyOne =>
      '- Cada um tem 3 cartas. Só conta seu melhor naipe: o ás vale 11, as figuras 10 e as outras seu número.\n- Na sua vez, compre uma carta de uma das pilhas e descarte uma. Uma carta tirada do descarte não pode voltar logo.\n- Em vez de comprar, você pode bater. Os outros têm então mais uma vez.\n- A mão mais baixa perde uma vida; se várias empatarem, cada uma perde.\n- Se quem bateu tiver sozinho a mão mais baixa, perde 2 vidas. Se empatar, se salva.\n- Exatamente 31 termina a rodada na hora e todos os outros perdem uma vida.\n- Você começa com 3 vidas. Sem vidas, tem uma última chance. Ganha quem ficar por último.\n\n\nSaiba mais [31](https://www.pagat.com/draw/scat.html)';

  @override
  String get invitePlayerWithQr => 'Convidar jogador com QR';

  @override
  String itsPlayersTurn(String player) {
    return 'E a vez de $player';
  }

  @override
  String itsYourTurn(String player) {
    return 'E a tua vez $player';
  }

  @override
  String get join => 'Entrar';

  @override
  String get joinExistingGame => 'Entrar num jogo';

  @override
  String get joinGameTitle => 'Entrar no jogo';

  @override
  String get joinScoreSheet => 'Entrar numa folha';

  @override
  String get joinScoreSheetHint => 'Leia o QR ou escreva o nome da mesa';

  @override
  String get joinScoreSheetPrompt =>
      'Leia o codigo QR do anfitriao com a camara, ou escreva o nome da mesa mostrado na folha dele.';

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
  String get leaderboard => 'Classificação';

  @override
  String leaderboardAverage(String score) {
    return 'Média $score';
  }

  @override
  String leaderboardBest(int score) {
    return 'Melhor $score';
  }

  @override
  String get leaderboardChooseTable => 'Escolher uma mesa';

  @override
  String get leaderboardEmpty =>
      'Ainda não há jogos registrados. Termine um jogo para entrar na classificação.';

  @override
  String leaderboardGamesPlayed(int count) {
    return '$count jogados';
  }

  @override
  String get leaderboardGlobal => 'Mundial';

  @override
  String get leaderboardHint => 'Veja quem ganha mais';

  @override
  String get leaderboardMyStats => 'Minhas estatísticas';

  @override
  String get leaderboardNoStats =>
      'Termine um jogo para começar suas estatísticas.';

  @override
  String get leaderboardNoTables =>
      'Suas mesas aparecem aqui depois de terminar um jogo.';

  @override
  String leaderboardRank(int rank) {
    return 'Posição #$rank';
  }

  @override
  String get leaderboardTables => 'Minhas mesas';

  @override
  String leaderboardWinRate(int percent) {
    return '$percent% ganhos';
  }

  @override
  String get leaderboardWins => 'Vitórias';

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
  String get lobbyAddPlayer => 'Adicionar um jogador';

  @override
  String get lobbyInviteHint =>
      'Seus amigos também podem entrar com o nome da mesa ou um link compartilhado.';

  @override
  String get newGame => 'Novo jogo';

  @override
  String get newTable => 'Mesa nova';

  @override
  String get newTableForThisGroup =>
      'Mesa nova para este grupo. Você pode mudar o nome dela.';

  @override
  String get nextRound => 'Próxima rodada';

  @override
  String get noCardsAvailableToDraw => 'Nao ha cartas disponiveis para tirar.';

  @override
  String get noOne => 'Ninguem';

  @override
  String get noOpenTables => 'Não há mesas abertas neste momento.';

  @override
  String get noTablesYet => 'Você ainda não tem mesas para este jogo.';

  @override
  String get notAllowed => 'Nao permitido!';

  @override
  String get notYourTurn => 'Nao e a tua vez!';

  @override
  String get pileDiscard => 'Descarte';

  @override
  String get pileDraw => 'Baralho';

  @override
  String get play => 'Jogar';

  @override
  String get playAgain => 'Jogar novamente';

  @override
  String get playAsGuest => 'Jogar como convidado';

  @override
  String get playAsGuestHint => 'Só um nome. Sem estatísticas.';

  @override
  String get player => 'Jogador';

  @override
  String playerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jogadores',
      one: '1 jogador',
    );
    return '$_temp0';
  }

  @override
  String playerIsPlaying(String player) {
    return '$player está a jogar';
  }

  @override
  String get players => 'Jogadores';

  @override
  String playerWonTimesAtTable(String player, int count, String table) {
    return '$player ganhou $count vezes na mesa $table';
  }

  @override
  String playForAction(String player) {
    return 'Jogar por $player';
  }

  @override
  String get playForConfirm => 'Jogar';

  @override
  String get playForHint =>
      'Faça isso só em caso de ausência ou se precisar de ajuda. As cartas aparecem aqui até o fim desta vez.';

  @override
  String get playForStop => 'Parar';

  @override
  String playForTitle(String player) {
    return 'Jogar por $player?';
  }

  @override
  String playingAs(String name) {
    return 'A jogar como $name';
  }

  @override
  String get playingAsGuestHint =>
      'Sem estatísticas. Vê porquê iniciar sessão.';

  @override
  String playingFor(String player) {
    return 'Jogando por $player';
  }

  @override
  String get playInPerson => 'Jogar presencialmente';

  @override
  String get playInPersonDescription =>
      'Joguem com cartas reais. Uma pessoa regista os pontos, ou todos atualizam a mesma folha.';

  @override
  String get playInPersonHint => 'Cartas reais, a app regista os pontos';

  @override
  String get playModeTitle => 'Como vao jogar?';

  @override
  String get playOnline => 'Jogar online';

  @override
  String get playOnlineDescription =>
      'Cada um ve cartas virtuais no seu dispositivo. Os pontos sao contados por si.';

  @override
  String get playOnlineHint => 'Cartas virtuais, pontuacao automatica';

  @override
  String readyToPlayPlayersAtTable(int count) {
    return 'Pronto para jogar. $count jogadores na mesa.';
  }

  @override
  String get remove => 'Remover';

  @override
  String get removePlayer => 'Remover jogador';

  @override
  String removePlayerConfirmation(String playerName) {
    return 'Tem a certeza de que quer remover \"$playerName\"?';
  }

  @override
  String get retry => 'Tentar novamente';

  @override
  String get roundOver => 'Fim da rodada';

  @override
  String roundPoints(int points) {
    return 'Esta rodada: $points';
  }

  @override
  String rounds(int count) {
    return '$count Rondas';
  }

  @override
  String get save => 'Salvar';

  @override
  String get saveResultAndNewGame => 'Terminar e salvar resultado';

  @override
  String get scanCameraError => 'Erro da camara: ';

  @override
  String get scanCard => 'Contar cartas';

  @override
  String get scanCardHint => 'Some uma mao com a camara';

  @override
  String get scanCardTitle => 'Contar cartas';

  @override
  String get scanCorrectCardValueTitle => 'Corrigir valor da carta';

  @override
  String get scanCorrectionRequiresSignIn =>
      'Inicia sessao com uma conta para corrigir os valores das cartas.';

  @override
  String get scanCorrectionSaved =>
      'Correcao guardada para novo treino do modelo';

  @override
  String get scanFailedDecode => 'Falha ao descodificar a imagem capturada.';

  @override
  String get scanMacosPhotoHint =>
      'No macOS, escolhe uma fotografia de uma carta da tua biblioteca para a analisar.';

  @override
  String get scanModelError => 'Nao foi possivel carregar o modelo: ';

  @override
  String get scanModelLoading => 'O modelo ainda esta a carregar. Aguarda.';

  @override
  String get scanNoCameraFound =>
      'Nao foi encontrada nenhuma camara neste dispositivo.';

  @override
  String get scanQrToJoin => 'Lê o código para entrar nesta mesa.';

  @override
  String get scanRankAce => 'As (1)';

  @override
  String get scanRankAceTitle => 'As (1)';

  @override
  String get scanRankJack => 'V (11)';

  @override
  String get scanRankJackTitle => 'Valete (11)';

  @override
  String get scanRankJoker => 'Joker (-2)';

  @override
  String get scanRankKing => 'R (0)';

  @override
  String get scanRankKingTitle => 'Rei (0)';

  @override
  String get scanRankQueen => 'D (12)';

  @override
  String get scanRankQueenTitle => 'Dama (12)';

  @override
  String get scanTapToCorrect =>
      'Toca numa bolha de valor da carta para a corrigir';

  @override
  String get scanWebPhotoHint =>
      'Escolhe uma fotografia de uma carta do teu dispositivo para a analisar.';

  @override
  String get scoreSheetNotFound =>
      'Nenhuma folha encontrada com esse nome de mesa.';

  @override
  String get selectTableToJoin => 'Seleciona uma mesa';

  @override
  String get signIn => 'Iniciar sessao';

  @override
  String get signInBenefitProfile => 'A tua foto na classificação';

  @override
  String get signInBenefitStats => 'As tuas estatísticas em todo o lado';

  @override
  String get signInBenefitsTitle => 'Porquê iniciar sessão?';

  @override
  String get signInBenefitTables => 'Reabre as tuas mesas onde for';

  @override
  String get signOut => 'Terminar sessao';

  @override
  String get signOutFailed => 'Falha ao terminar sessao.';

  @override
  String get skyjo => 'Skyjo';

  @override
  String get startGame => 'Iniciar jogo';

  @override
  String get starting => 'A iniciar';

  @override
  String get startNewGameWithQr => 'Iniciar com QR';

  @override
  String get startScoreSheet => 'Nova folha de pontos';

  @override
  String get startScoreSheetHint => 'Registe sozinho ou partilhe um codigo QR';

  @override
  String get startTable => 'Criar mesa';

  @override
  String get statusBrb => 'Ja volto';

  @override
  String get statusBusted => 'Estourou';

  @override
  String get statusFeelingGood => 'A sentir-me bem!';

  @override
  String get statusFrozen => 'Congelado';

  @override
  String get statusKnocked => 'Bateu';

  @override
  String get statusLabel => 'Estado';

  @override
  String get statusOhNo => 'Oh nao!';

  @override
  String get statusOut => 'Fora';

  @override
  String get statusStayed => 'Parou';

  @override
  String get statusThinking => 'A pensar...';

  @override
  String get statusVoila => 'Ja esta!';

  @override
  String get table => 'Mesa';

  @override
  String get tableForThisGroup => 'Este grupo já joga nesta mesa.';

  @override
  String tableLabel(String table) {
    return 'Mesa: \"$table\"';
  }

  @override
  String get tableNameTaken => 'Outra mesa já usa esse nome.';

  @override
  String get tableNotFound => 'Não existe nenhuma mesa com esse nome.';

  @override
  String get tableRename => 'Renomear mesa';

  @override
  String get thirtyOne => '31';

  @override
  String get thirtyOneHint => '3 cartas, o mais perto de 31 em um naipe';

  @override
  String get thisGame => 'Este jogo';

  @override
  String get typeOfOAuthUsed => 'Tipo de OAuth utilizado';

  @override
  String get waitForYourTurnSmiley => 'Espera pela tua vez :)';

  @override
  String waitingDiscard(String player) {
    return 'Esperando $player descartar uma carta.';
  }

  @override
  String waitingDrawOrKnock(String player) {
    return 'Esperando $player comprar ou bater.';
  }

  @override
  String waitingFlipOrStay(String player) {
    return 'Esperando $player virar ou parar.';
  }

  @override
  String waitingLastTurn(String player) {
    return 'Esperando $player jogar a última vez.';
  }

  @override
  String waitingTarget(String player, String card) {
    return 'Esperando $player escolher quem recebe $card.';
  }

  @override
  String get waitingForMorePlayers => 'A espera de mais jogadores...';

  @override
  String get waitYourTurn => 'Espera pela tua vez!';

  @override
  String get whatTypeOfGame => 'Que tipo de jogo?';

  @override
  String get whoIsPlayingHint =>
      'Adicione todos os jogadores. Vamos encontrar a mesa de vocês para este jogo ou criar uma nova.';

  @override
  String get whoIsPlayingQrHint =>
      'Quem escanear entra nesta folha. Você também pode digitar nomes abaixo.';

  @override
  String get whoIsPlayingTitle => 'Quem está jogando?';

  @override
  String get you => 'Tu';

  @override
  String get youAreDone => 'Terminaste.';

  @override
  String get yourTurn => 'Sua vez';
}

/// The translations for Portuguese, as used in Portugal (`pt_PT`).
class AppLocalizationsPtPt extends AppLocalizationsPt {
  AppLocalizationsPtPt() : super('pt_PT');

  @override
  String get account => 'Conta';

  @override
  String get actionFlip => 'Virar';

  @override
  String get actionKnock => 'Bater';

  @override
  String get actionStay => 'Parar';

  @override
  String get addAnotherPlayer => 'Adicionar outro jogador';

  @override
  String get appleSignInFailed => 'Falha ao iniciar sessao com Apple.';

  @override
  String get appTitle => 'VTeam Cards';

  @override
  String get backendUnreachable =>
      'Não foi possível ligar ao servidor do jogo. A mostrar o que está disponível offline.';

  @override
  String get cancel => 'Cancelar';

  @override
  String cardCountTooltip(int count) {
    return '$count\\ncartas';
  }

  @override
  String get cardFlipThree => 'Vira três';

  @override
  String get cardFreeze => 'Congelar';

  @override
  String get cardSecondChance => 'Segunda oportunidade';

  @override
  String get cardsTitle => 'Cards';

  @override
  String get chooseTableHint =>
      'Reabra uma mesa para jogar com o mesmo grupo, ou comece uma nova.';

  @override
  String get chooseTableTitle => 'Onde estão a jogar?';

  @override
  String get clearScores => 'Limpar pontuacoes';

  @override
  String get closeGame => 'Terminar jogo';

  @override
  String get closeGameHint =>
      'O vencedor é guardado na classificação e começa um novo jogo.';

  @override
  String get closeGameNeedsScores =>
      'Introduza pontuações de pelo menos 2 jogadores antes de terminar o jogo.';

  @override
  String get closeGamePickWinner =>
      'Empate na pontuação mais baixa. Toque no vencedor.';

  @override
  String get closeGameTitle => 'Terminar este jogo?';

  @override
  String columnsByRows(int columns, int rows) {
    return '$columns x $rows';
  }

  @override
  String get confirm => 'Confirmar';

  @override
  String confirmDeleteRound(int round) {
    return 'Tem a certeza de que quer apagar a ronda $round?';
  }

  @override
  String get confirmNewGame =>
      'Tem a certeza de que quer comecar um novo jogo? Todas as pontuacoes serao perdidas.';

  @override
  String get continueSheet => 'Continuar a folha atual';

  @override
  String get corrections => 'Correcoes';

  @override
  String get correctionsAll => 'Todas';

  @override
  String get correctionsApprove => 'Aprovar';

  @override
  String get correctionsApproved => 'Aprovada';

  @override
  String get correctionsBackendRequired =>
      'A revisao de correcoes requer ligacao ao backend.';

  @override
  String get correctionsCorrectedValue => 'Valor corrigido';

  @override
  String get correctionsDecisionSaved => 'Decisao de revisao guardada';

  @override
  String get correctionsDetectedValue => 'Valor detetado';

  @override
  String get correctionsNoApproved =>
      'Nao foram encontradas correcoes aprovadas.';

  @override
  String get correctionsNoData => 'Nao foram encontradas correcoes.';

  @override
  String get correctionsNoPending => 'Nao ha correcoes pendentes para rever.';

  @override
  String get correctionsNoRejected =>
      'Nao foram encontradas correcoes rejeitadas.';

  @override
  String get correctionsPending => 'Pendentes';

  @override
  String get correctionsReject => 'Rejeitar';

  @override
  String get correctionsRejected => 'Rejeitada';

  @override
  String get correctionsReviewerOnly =>
      'Apenas os utilizadores do grupo reviewer podem aceder a este ecra.';

  @override
  String get correctionsReviewStatus => 'Estado da revisao';

  @override
  String get correctionsSubmittedAt => 'Enviado em';

  @override
  String get correctionsSubmittedBy => 'Enviado por';

  @override
  String get correctionsTitle => 'Correcoes de treino';

  @override
  String get correctionsWebOnly =>
      'A revisao de correcoes esta atualmente disponivel na web.';

  @override
  String get deleteLastRow => 'Apagar ultima linha';

  @override
  String get done => 'Concluido';

  @override
  String get editInitials => 'Editar iniciais';

  @override
  String get editName => 'Editar nome';

  @override
  String get editPlayers => 'Editar jogadores';

  @override
  String get email => 'E-mail';

  @override
  String errorLoadingScores(String error) {
    return 'Erro ao carregar pontuacoes: $error';
  }

  @override
  String eventBusted(String player) {
    return '$player rebentou';
  }

  @override
  String eventDrew(String player) {
    return '$player tirou uma carta';
  }

  @override
  String eventFlipped(String player, String cards) {
    return '$player virou $cards';
  }

  @override
  String eventFlippedSeven(String player) {
    return '$player virou 7 números!';
  }

  @override
  String eventFroze(String player, String target) {
    return '$player jogou Congelar em $target';
  }

  @override
  String eventGaveSecondChance(String player, String target) {
    return '$player deu uma segunda oportunidade a $target';
  }

  @override
  String eventHas31(String player) {
    return '$player tem 31!';
  }

  @override
  String eventKnocked(String player) {
    return '$player bateu';
  }

  @override
  String eventMadeFlipThree(String player, String target) {
    return '$player jogou Vira três em $target';
  }

  @override
  String eventSaved(String player) {
    return 'Uma segunda oportunidade salvou $player';
  }

  @override
  String eventStayed(String player) {
    return '$player parou';
  }

  @override
  String eventTookDiscard(String player, String cards) {
    return '$player levou $cards';
  }

  @override
  String get exit => 'Sair';

  @override
  String get finalRound => 'Ronda final';

  @override
  String finalRoundBeat(String player) {
    return 'Ronda final: vence $player';
  }

  @override
  String finalRoundYouHaveToBeat(String turnText, String attacker) {
    return 'Ronda final. $turnText. Tem de vencer $attacker';
  }

  @override
  String get findTableByName => 'Procurar uma mesa pelo nome';

  @override
  String get flip7 => 'Flip 7';

  @override
  String get flip7Hint => '7 números diferentes, sem repetir';

  @override
  String get fullName => 'Nome completo';

  @override
  String get gameClosed => 'Jogo terminado';

  @override
  String gameClosedWinner(String name) {
    return '$name ganha!';
  }

  @override
  String get gameOver => 'Fim do jogo';

  @override
  String get gameOverTitle => 'FIM DO JOGO';

  @override
  String get gameRules => 'Regras do jogo';

  @override
  String get gamesWon => 'Jogos ganhos';

  @override
  String get golf9Cards => '9 Cartas';

  @override
  String get golf9CardsFull => 'Golf 9 Cartas';

  @override
  String get googleSignInFailed => 'Falha ao iniciar sessao com Google.';

  @override
  String get guest => 'Convidado';

  @override
  String get guestNamePrompt =>
      'Os outros veem este nome na mesa e ele pode ficar no histórico dela. Escolhe um que mais ninguém lá use.';

  @override
  String get guestNameTitle => 'Como te chamas?';

  @override
  String get guestStatsNote =>
      'Os convidados não têm estatísticas nem lugar na classificação, e nada passa para uma conta mais tarde. O teu nome pode ficar no histórico das mesas onde jogas. Este dispositivo memoriza-o para a próxima vez.';

  @override
  String get guestTablesNote =>
      'Os convidados não têm lista de mesas. Inicia sessão para guardares as tuas.';

  @override
  String get guideDiscard => 'Toca na carta para descartar.';

  @override
  String get guideDraw => 'Tira uma carta de um dos montes';

  @override
  String get guideDrawOrKnock => 'Tira uma carta de uma das pilhas, ou bate.';

  @override
  String get guideFlip => 'Vira uma das tuas cartas escondidas';

  @override
  String get guideFlipFirst => 'Vira a tua primeira carta.';

  @override
  String get guideFlipOrStay =>
      'Vira outra carta, ou para e guarda os teus pontos.';

  @override
  String get guideFlipThree => 'Quem tem de virar três cartas?';

  @override
  String get guideFreeze => 'Quem tem de parar agora?';

  @override
  String guideLastTurn(String player) {
    return '$player bateu. Esta é a tua última vez.';
  }

  @override
  String get guideSecondChance =>
      'Já tens uma. Quem recebe esta segunda oportunidade?';

  @override
  String get guideSwap => 'Troca-a por uma das tuas cartas';

  @override
  String get guideSwapOrDiscard =>
      'Troca-a por uma das tuas cartas ou descarta-a';

  @override
  String handPoints(int points) {
    return 'A tua mão: $points';
  }

  @override
  String get identityChangeableLater => 'Podes alterar isto mais tarde';

  @override
  String get identityFirstSubtitle => 'Os outros veem este nome na mesa.';

  @override
  String get identityFirstTitle => 'Quem es?';

  @override
  String get identityHostHint => 'Es o anfitriao.';

  @override
  String get identityJoinHint => 'Tens uma ligacao ou o nome da mesa.';

  @override
  String get identitySignInWithApple => 'Iniciar sessao com Apple';

  @override
  String get identitySignInWithGoogle => 'Iniciar sessao com Google';

  @override
  String get instructionsFlip7 =>
      '- Faz o máximo de pontos. A primeira ronda que terminar com alguém em 200 decide o jogo.\n- Na tua vez, vira uma carta ou para. Parar guarda os pontos à tua frente.\n- Se virares um número que já tens, rebentas: zero pontos nesta ronda.\n- Sete números diferentes terminam logo a ronda e valem mais 15 pontos.\n- Há um 1, dois 2, e assim por diante até doze 12, e um único 0.\n- **x2** duplica os teus números. **+2** a **+10** somam-se depois.\n- **Congelar**: o jogador escolhido para e guarda os pontos.\n- **Vira três**: o jogador escolhido vira três cartas.\n- **Segunda oportunidade**: salva-te uma vez de um número repetido.\n\n\nSaber mais [Flip 7](https://www.geekyhobbies.com/flip-7-rules/)';

  @override
  String get instructionsFrenchCards9 =>
      '- Tenta obter a pontuacao mais baixa.\n- Escolhe uma carta do baralho ou do descarte.\n- Troca a carta escolhida por uma carta da tua grelha 3x3, ou descarta-a e vira uma das tuas cartas viradas para baixo.\n- Tres cartas do mesmo valor numa linha ou coluna valem zero.\n- O primeiro jogador a revelar as suas nove cartas desafia os outros e afirma ter a pontuacao mais baixa.\n- Se outra pessoa obtiver uma pontuacao igual ou inferior, o desafiante duplica os seus pontos.\n- Os jogadores sao eliminados ao ultrapassar 100 pontos.\n\n\nSaber mais [Wikipedia](https://en.wikipedia.org/wiki/Golf_(card_game))';

  @override
  String get instructionsSkyjo =>
      '- Tenta obter a pontuacao mais baixa.\n- Escolhe uma carta do baralho ou do descarte.\n- Troca a carta escolhida por uma carta da tua grelha 4x3, ou descarta-a e vira uma das tuas cartas viradas para baixo.\n- Quando 3 cartas do mesmo valor se alinham numa coluna, sao movidas para a pilha de descarte.\n- O primeiro jogador a revelar todas as suas cartas desafia os outros e afirma ter a pontuacao mais baixa.\n- Se outra pessoa obtiver uma pontuacao igual ou inferior, o desafiante duplica os seus pontos.\n\n\nSaber mais [Skyjo](https://www.geekyhobbies.com/how-to-play-skyjo-card-game-rules-and-instructions/)';

  @override
  String get instructionsThirtyOne =>
      '- Cada um tem 3 cartas. Só conta o teu melhor naipe: o ás vale 11, as figuras 10 e as outras o seu número.\n- Na tua vez, tira uma carta de uma das pilhas e descarta uma. Uma carta tirada do descarte não pode voltar logo.\n- Em vez de tirar, podes bater. Os outros têm então mais uma vez.\n- A mão mais baixa perde uma vida; se várias empatarem, cada uma perde.\n- Se quem bateu tiver sozinho a mão mais baixa, perde 2 vidas. Se empatar, salva-se.\n- Exatamente 31 termina logo a ronda e todos os outros perdem uma vida.\n- Começas com 3 vidas. Sem vidas, tens uma última oportunidade. Ganha quem ficar por último.\n\n\nSaber mais [31](https://www.pagat.com/draw/scat.html)';

  @override
  String get invitePlayerWithQr => 'Convidar jogador com QR';

  @override
  String itsPlayersTurn(String player) {
    return 'E a vez de $player';
  }

  @override
  String itsYourTurn(String player) {
    return 'E a tua vez $player';
  }

  @override
  String get join => 'Entrar';

  @override
  String get joinExistingGame => 'Entrar num jogo';

  @override
  String get joinGameTitle => 'Entrar no jogo';

  @override
  String get joinScoreSheet => 'Entrar numa folha';

  @override
  String get joinScoreSheetHint => 'Leia o QR ou escreva o nome da mesa';

  @override
  String get joinScoreSheetPrompt =>
      'Leia o codigo QR do anfitriao com a camara, ou escreva o nome da mesa mostrado na folha dele.';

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
  String get leaderboard => 'Classificação';

  @override
  String leaderboardAverage(String score) {
    return 'Média $score';
  }

  @override
  String leaderboardBest(int score) {
    return 'Melhor $score';
  }

  @override
  String get leaderboardChooseTable => 'Escolher uma mesa';

  @override
  String get leaderboardEmpty =>
      'Ainda não há jogos registados. Termine um jogo para entrar na classificação.';

  @override
  String leaderboardGamesPlayed(int count) {
    return '$count jogados';
  }

  @override
  String get leaderboardGlobal => 'Mundial';

  @override
  String get leaderboardHint => 'Veja quem ganha mais';

  @override
  String get leaderboardMyStats => 'As minhas estatísticas';

  @override
  String get leaderboardNoStats =>
      'Termine um jogo para começar as suas estatísticas.';

  @override
  String get leaderboardNoTables =>
      'As suas mesas aparecem aqui depois de terminar um jogo.';

  @override
  String leaderboardRank(int rank) {
    return 'Posição #$rank';
  }

  @override
  String get leaderboardTables => 'As minhas mesas';

  @override
  String leaderboardWinRate(int percent) {
    return '$percent% ganhos';
  }

  @override
  String get leaderboardWins => 'Vitórias';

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
  String get lobbyAddPlayer => 'Adicionar um jogador';

  @override
  String get lobbyInviteHint =>
      'Os seus amigos também podem entrar com o nome da mesa ou uma ligação partilhada.';

  @override
  String get newGame => 'Novo jogo';

  @override
  String get newTable => 'Mesa nova';

  @override
  String get newTableForThisGroup =>
      'Mesa nova para este grupo. Pode mudar-lhe o nome.';

  @override
  String get nextRound => 'Próxima ronda';

  @override
  String get noCardsAvailableToDraw => 'Nao ha cartas disponiveis para tirar.';

  @override
  String get noOne => 'Ninguem';

  @override
  String get noOpenTables => 'Não há mesas abertas neste momento.';

  @override
  String get noTablesYet => 'Ainda não tem mesas para este jogo.';

  @override
  String get notAllowed => 'Nao permitido!';

  @override
  String get notYourTurn => 'Nao e a tua vez!';

  @override
  String get pileDiscard => 'Descarte';

  @override
  String get pileDraw => 'Baralho';

  @override
  String get play => 'Jogar';

  @override
  String get playAgain => 'Jogar novamente';

  @override
  String get playAsGuest => 'Jogar como convidado';

  @override
  String get playAsGuestHint => 'Só um nome. Sem estatísticas.';

  @override
  String get player => 'Jogador';

  @override
  String playerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jogadores',
      one: '1 jogador',
    );
    return '$_temp0';
  }

  @override
  String playerIsPlaying(String player) {
    return '$player está a jogar';
  }

  @override
  String get players => 'Jogadores';

  @override
  String playerWonTimesAtTable(String player, int count, String table) {
    return '$player ganhou $count vezes na mesa $table';
  }

  @override
  String playForAction(String player) {
    return 'Jogar por $player';
  }

  @override
  String get playForConfirm => 'Jogar';

  @override
  String get playForHint =>
      'Faz isto só em caso de ausência ou se precisar de ajuda. As cartas aparecem aqui até ao fim desta vez.';

  @override
  String get playForStop => 'Parar';

  @override
  String playForTitle(String player) {
    return 'Jogar por $player?';
  }

  @override
  String playingAs(String name) {
    return 'A jogar como $name';
  }

  @override
  String get playingAsGuestHint =>
      'Sem estatísticas. Vê porquê iniciar sessão.';

  @override
  String playingFor(String player) {
    return 'A jogar por $player';
  }

  @override
  String get playInPerson => 'Jogar presencialmente';

  @override
  String get playInPersonDescription =>
      'Joguem com cartas reais. Uma pessoa regista os pontos, ou todos atualizam a mesma folha.';

  @override
  String get playInPersonHint => 'Cartas reais, a app regista os pontos';

  @override
  String get playModeTitle => 'Como vao jogar?';

  @override
  String get playOnline => 'Jogar online';

  @override
  String get playOnlineDescription =>
      'Cada um ve cartas virtuais no seu dispositivo. Os pontos sao contados por si.';

  @override
  String get playOnlineHint => 'Cartas virtuais, pontuacao automatica';

  @override
  String readyToPlayPlayersAtTable(int count) {
    return 'Pronto para jogar. $count jogadores na mesa.';
  }

  @override
  String get remove => 'Remover';

  @override
  String get removePlayer => 'Remover jogador';

  @override
  String removePlayerConfirmation(String playerName) {
    return 'Tem a certeza de que quer remover \"$playerName\"?';
  }

  @override
  String get retry => 'Tentar novamente';

  @override
  String get roundOver => 'Fim da ronda';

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
  String get saveResultAndNewGame => 'Terminar e guardar resultado';

  @override
  String get scanCameraError => 'Erro da camara: ';

  @override
  String get scanCard => 'Contar cartas';

  @override
  String get scanCardHint => 'Some uma mao com a camara';

  @override
  String get scanCardTitle => 'Contar cartas';

  @override
  String get scanCorrectCardValueTitle => 'Corrigir valor da carta';

  @override
  String get scanCorrectionRequiresSignIn =>
      'Inicia sessao com uma conta para corrigir os valores das cartas.';

  @override
  String get scanCorrectionSaved =>
      'Correcao guardada para novo treino do modelo';

  @override
  String get scanFailedDecode => 'Falha ao descodificar a imagem capturada.';

  @override
  String get scanMacosPhotoHint =>
      'No macOS, escolhe uma fotografia de uma carta da tua biblioteca para a analisar.';

  @override
  String get scanModelError => 'Nao foi possivel carregar o modelo: ';

  @override
  String get scanModelLoading => 'O modelo ainda esta a carregar. Aguarda.';

  @override
  String get scanNoCameraFound =>
      'Nao foi encontrada nenhuma camara neste dispositivo.';

  @override
  String get scanQrToJoin => 'Lê o código para entrar nesta mesa.';

  @override
  String get scanRankAce => 'As (1)';

  @override
  String get scanRankAceTitle => 'As (1)';

  @override
  String get scanRankJack => 'V (11)';

  @override
  String get scanRankJackTitle => 'Valete (11)';

  @override
  String get scanRankJoker => 'Joker (-2)';

  @override
  String get scanRankKing => 'R (0)';

  @override
  String get scanRankKingTitle => 'Rei (0)';

  @override
  String get scanRankQueen => 'D (12)';

  @override
  String get scanRankQueenTitle => 'Dama (12)';

  @override
  String get scanTapToCorrect =>
      'Toca numa bolha de valor da carta para a corrigir';

  @override
  String get scanWebPhotoHint =>
      'Escolhe uma fotografia de uma carta do teu dispositivo para a analisar.';

  @override
  String get scoreSheetNotFound =>
      'Nenhuma folha encontrada com esse nome de mesa.';

  @override
  String get selectTableToJoin => 'Seleciona uma mesa';

  @override
  String get signIn => 'Iniciar sessao';

  @override
  String get signInBenefitProfile => 'A tua foto na classificação';

  @override
  String get signInBenefitStats => 'As tuas estatísticas em todo o lado';

  @override
  String get signInBenefitsTitle => 'Porquê iniciar sessão?';

  @override
  String get signInBenefitTables => 'Reabre as tuas mesas onde for';

  @override
  String get signOut => 'Terminar sessao';

  @override
  String get signOutFailed => 'Falha ao terminar sessao.';

  @override
  String get skyjo => 'Skyjo';

  @override
  String get startGame => 'Iniciar jogo';

  @override
  String get starting => 'A iniciar';

  @override
  String get startNewGameWithQr => 'Iniciar com QR';

  @override
  String get startScoreSheet => 'Nova folha de pontos';

  @override
  String get startScoreSheetHint => 'Registe sozinho ou partilhe um codigo QR';

  @override
  String get startTable => 'Criar mesa';

  @override
  String get statusBrb => 'Ja volto';

  @override
  String get statusBusted => 'Rebentou';

  @override
  String get statusFeelingGood => 'A sentir-me bem!';

  @override
  String get statusFrozen => 'Congelado';

  @override
  String get statusKnocked => 'Bateu';

  @override
  String get statusLabel => 'Estado';

  @override
  String get statusOhNo => 'Oh nao!';

  @override
  String get statusOut => 'Fora';

  @override
  String get statusStayed => 'Parou';

  @override
  String get statusThinking => 'A pensar...';

  @override
  String get statusVoila => 'Ja esta!';

  @override
  String get table => 'Mesa';

  @override
  String get tableForThisGroup => 'Este grupo já joga nesta mesa.';

  @override
  String tableLabel(String table) {
    return 'Mesa: \"$table\"';
  }

  @override
  String get tableNameTaken => 'Outra mesa já usa esse nome.';

  @override
  String get tableNotFound => 'Não existe nenhuma mesa com esse nome.';

  @override
  String get tableRename => 'Mudar o nome da mesa';

  @override
  String get thirtyOne => '31';

  @override
  String get thirtyOneHint => '3 cartas, o mais perto de 31 num naipe';

  @override
  String get thisGame => 'Este jogo';

  @override
  String get typeOfOAuthUsed => 'Tipo de OAuth utilizado';

  @override
  String get waitForYourTurnSmiley => 'Espera pela tua vez :)';

  @override
  String waitingDiscard(String player) {
    return 'À espera que $player descarte uma carta.';
  }

  @override
  String waitingDrawOrKnock(String player) {
    return 'À espera que $player tire uma carta ou bata.';
  }

  @override
  String waitingFlipOrStay(String player) {
    return 'À espera que $player vire ou pare.';
  }

  @override
  String waitingLastTurn(String player) {
    return 'À espera que $player jogue a última vez.';
  }

  @override
  String waitingTarget(String player, String card) {
    return 'À espera que $player escolha quem recebe $card.';
  }

  @override
  String get waitingForMorePlayers => 'A espera de mais jogadores...';

  @override
  String get waitYourTurn => 'Espera pela tua vez!';

  @override
  String get whatTypeOfGame => 'Que tipo de jogo?';

  @override
  String get whoIsPlayingHint =>
      'Adicione todos os jogadores. Vamos encontrar a vossa mesa para este jogo ou criar uma nova.';

  @override
  String get whoIsPlayingQrHint =>
      'Quem digitalizar junta-se a esta folha. Também pode escrever nomes abaixo.';

  @override
  String get whoIsPlayingTitle => 'Quem está a jogar?';

  @override
  String get you => 'Tu';

  @override
  String get youAreDone => 'Terminaste.';

  @override
  String get yourTurn => 'A tua vez';
}
