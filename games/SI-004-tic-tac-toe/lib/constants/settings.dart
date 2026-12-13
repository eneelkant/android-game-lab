import 'package:tic_tac_toe/data/models/game/game_round_model.dart';
import 'package:tic_tac_toe/data/models/game/matrix_size_model.dart';
import 'package:tic_tac_toe/data/models/more_game_model.dart';
import 'package:tic_tac_toe/data/models/skin/skin_model.dart';

class AppSettings {
  /// Working Play title chosen after avoiding the close Grid Duel result.
  /// This is not a trademark clearance.
  static const String appName = 'Markline: Tic Tac Toe';

  static const String defaultLanguageCode = 'en';

  /// Contact Us / privacy support (public email). Phone is used only in the
  /// Contact Us legal screen, not in gameplay UI.
  static const String supportPhone = '+91-9663366828';
  static const String supportEmail = 'neelkantone@gmail.com';
  static const String publisherName = 'Neelkant Ekbote';

  /// Public HTTPS privacy policy used in the in-app privacy details.
  static const String privacyPolicyUrl = 'https://eneelkant.github.io/android-game-lab/privacy/si-004-markline.html';

  /// WebView games under "Play More Games". Thumbnails no longer point at the
  /// unverified Firebase Storage bucket; icons fall back in the UI when empty.
  static const List<MoreGame> moreGames = [
    MoreGame(
      name: 'Hextris',
      url: 'https://hextris.io/',
      image: '',
    ),
    MoreGame(
      name: 'Clumsy Bird',
      url: 'https://ellisonleao.github.io/clumsy-bird/',
      image: '',
    ),
    MoreGame(
      name: 'Pacman',
      url: 'https://pacman.platzh1rsch.ch/',
      image: '',
    ),
  ];

  static const List<int> multiplayerFees = [10, 25, 50, 100];
  static final List<MatrixSize> matrixSizes = <MatrixSize>[
    MatrixSize(size: 3, title: 'Classic Mode (3x3)'),
    MatrixSize(size: 4, title: 'Advanced Mode (4x4)'),
    MatrixSize(size: 5, title: 'Expert Mode (5x5)'),
  ];

  static List<GameRound> rounds = [
    GameRound(digit: 1, name: 'One'),
    GameRound(digit: 3, name: 'Three'),
    GameRound(digit: 5, name: 'Five'),
    GameRound(digit: 7, name: 'Seven'),
  ];

  static final Skin defaultSkin = skins.first;

  static const int multiplayerConnectionSearchTime = 60; // in seconds

  /// Leaderboard score awarded per finished match. Applied once per game at
  /// settlement (see [DatabaseService.setGameResult]); `matchplayed` always
  /// increments and `matchwon` increments for the winner. Tune freely.
  static const int scoreForWin = 10;
  static const int scoreForDraw = 5;
  static const int scoreForLoss = 0;

  /// Per-turn countdown (seconds). Larger boards have many more cells to read
  /// and plan over, so each step up in board size adds [_turnTimeStep] seconds
  /// on top of the [_baseTurnTime] used for the 3x3 classic board.
  /// 3x3 -> 20s, 4x4 -> 30s, 5x5 -> 40s.
  static const int _baseTurnTime = 20; // for the smallest (3x3) board
  static const int _turnTimeStep = 10; // extra seconds per size beyond classic

  static int turnDurationFor(int boardSize) {
    final int classicSize = matrixSizes.first.size; // 3
    final int steps = (boardSize - classicSize).clamp(0, 1 << 30);
    return _baseTurnTime + steps * _turnTimeStep;
  }

  /// Coin price charged for every purchasable (non-free) skin.
  static const int skinPrice = 500;

  static List<Skin> skins = [
    Skin(
      id: 'cross',
      name: 'Dora Cross',
      skinX: 'default_cross',
      skinO: 'default_circle',
      selectedStatus: 'active',
      price: 0,
    ),
    Skin(
      id: 'enhance',
      name: 'Dora Enhance',
      skinX: 'enhance_plus',
      skinO: 'default_circle',
      price: skinPrice,
    ),
    Skin(
      id: 'box',
      name: 'Dora Box',
      skinX: 'box',
      skinO: 'default_circle',
      price: skinPrice,
    ),
    Skin(
      id: 'pentagon',
      name: 'Dora Pentagon',
      skinX: 'pentagon',
      skinO: 'default_circle',
      price: skinPrice,
    ),
    Skin(
      id: 'hex',
      name: 'Dora Hex',
      skinX: 'hex',
      skinO: 'default_circle',
      price: skinPrice,
    ),
    Skin(
      id: 'shield',
      name: 'Dora Shield',
      skinX: 'shield',
      skinO: 'default_circle',
      price: skinPrice,
    ),
    Skin(
      id: 'pyramid',
      name: 'Dora Pyramid',
      skinX: 'pyramid',
      skinO: 'default_circle',
      price: skinPrice,
    ),
    Skin(
      id: 'crystal',
      name: 'Dora Crystal',
      skinX: 'crystal',
      skinO: 'default_circle',
      price: skinPrice,
    ),
    Skin(
      id: 'offer',
      name: 'Dora Offer',
      skinX: 'default_cross',
      skinO: 'default_circle',
      price: 0,
    ),
  ];
}
