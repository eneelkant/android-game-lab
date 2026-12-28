// ignore_for_file: library_private_types_in_public_api

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tac_toe/common/enums.dart';
import 'package:tic_tac_toe/common/extensions/game_board_extension.dart';
import 'package:tic_tac_toe/constants/settings.dart';
import 'package:tic_tac_toe/core/game_logic/dora_ai.dart';
import 'package:tic_tac_toe/core/game_logic/game.dart';
import 'package:tic_tac_toe/data/models/game/game_position_model.dart';
import 'package:tic_tac_toe/data/models/game/game_setting_model.dart';
import 'package:tic_tac_toe/data/models/game/player_model.dart';

// ---------------------------------------------------------------------------
// Test-only Game subclass: bypasses Firebase, BLoC, and UI dependencies.
// addEvent() is a no-op when _context is null, so win/draw detection still
// returns its bool result without needing a live Flutter widget tree.
// ---------------------------------------------------------------------------
class _TestGame extends Game {
  _TestGame(int boardSize)
      : super(settings: GameSettings(boardSize: boardSize));

  @override
  bool get restrictedMoves => false;

  @override
  FutureOr<void> onUpdate(int row, int column, Player player) {}
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

Player _makePlayer(String id, String skinType) => Player(
      playerId: id,
      name: id == '0' ? 'You' : 'Tiko',
      skinX: 'default_cross',
      skinO: 'default_circle',
      activeSkinType: skinType,
      playerProfile: '',
    );

/// Converts the live game board to the string format expected by TicTacToeAI
/// (Tiko = 'X', human = 'O', empty = '').  Mirrors the mapping in
/// OfflineGame._playDoraMove().
List<List<String>> _boardToAiFormat(
    List<List<GamePosition>> board, String humanPlayerId) {
  return board
      .map((row) => row
          .map((p) => p.isBlank
              ? ''
              : (p.playerId == humanPlayerId ? 'O' : 'X'))
          .toList())
      .toList();
}

/// Independent win checker used to verify the terminal state after the game
/// loop ends — intentionally reimplements the same logic as Game.checkWin()
/// so that a discrepancy would surface as a test failure.
bool _checkPlayerWin(
    List<List<GamePosition>> board, String playerId, int size) {
  // Rows
  for (int r = 0; r < size; r++) {
    if (board[r].every((p) => p.playerId == playerId)) {
      return true;
    }
  }
  // Columns
  for (int c = 0; c < size; c++) {
    if (List.generate(size, (r) => board[r][c])
        .every((p) => p.playerId == playerId)) {
      return true;
    }
  }
  // Main diagonal (top-left → bottom-right)
  if (List.generate(size, (i) => board[i][i])
      .every((p) => p.playerId == playerId)) {
    return true;
  }
  // Anti-diagonal (top-right → bottom-left)
  if (List.generate(size, (i) => board[i][size - 1 - i])
      .every((p) => p.playerId == playerId)) {
    return true;
  }
  return false;
}

void main() {
  // -------------------------------------------------------------------------
  // 1. Branding: Markline / Bloopiverse
  // -------------------------------------------------------------------------
  group('AppSettings branding', () {
    test('app name is Markline', () {
      expect(AppSettings.appName, equals('Markline'));
    });

    test('privacy policy URL is hosted for the Markline / Bloopiverse game', () {
      // The URL slug "si-004-markline" identifies this Markline game inside
      // the shared Bloopiverse android-game-lab host.
      expect(
        AppSettings.privacyPolicyUrl.toLowerCase(),
        contains('markline'),
        reason: 'privacyPolicyUrl should reference the Markline game slug',
      );
      expect(
        AppSettings.privacyPolicyUrl,
        startsWith('https://'),
        reason: 'Privacy policy must be served over HTTPS',
      );
    });

    test('skin names reference the Bloop (Bloopiverse) family', () {
      expect(
        AppSettings.skins.any((s) => s.name.toLowerCase().contains('bloop')),
        isTrue,
        reason: 'At least one skin should carry the Bloop/Bloopiverse brand',
      );
    });

    test('matrix sizes include a 3x3 classic mode', () {
      expect(AppSettings.matrixSizes.any((m) => m.size == 3), isTrue);
    });
  });

  // -------------------------------------------------------------------------
  // 2. TicTacToeAI unit tests
  // -------------------------------------------------------------------------
  group('TicTacToeAI', () {
    late TicTacToeAI ai;

    setUp(() => ai = TicTacToeAI());

    List<List<String>> emptyBoard(int n) =>
        List.generate(n, (_) => List.filled(n, ''));

    test('easy mode picks a valid empty cell on a partially filled board', () {
      final b = emptyBoard(3);
      b[0][0] = 'X';
      b[1][1] = 'O';
      final pos = ai.getBestMove(b, 3, difficulty: Difficulty.easy);
      final r = pos ~/ 3, c = pos % 3;
      expect(b[r][c], equals(''), reason: 'Easy AI must pick an empty cell');
    });

    test('medium mode takes an immediate win (complete own line)', () {
      // X owns (0,0) and (0,1); medium AI should complete the row at (0,2).
      final b = emptyBoard(3);
      b[0][0] = 'X';
      b[0][1] = 'X';
      final pos = ai.getBestMove(b, 3, difficulty: Difficulty.medium);
      expect(pos, equals(0 * 3 + 2),
          reason: 'Medium AI should take the winning cell (0,2)');
    });

    test('medium mode blocks opponent from winning', () {
      // O owns (0,0) and (0,1); medium AI must block at (0,2).
      final b = emptyBoard(3);
      b[0][0] = 'O';
      b[0][1] = 'O';
      final pos = ai.getBestMove(b, 3, difficulty: Difficulty.medium);
      expect(pos, equals(0 * 3 + 2),
          reason: 'Medium AI should block the opponent at (0,2)');
    });

    test('hard mode always picks an empty cell', () {
      final b = emptyBoard(3);
      b[0][0] = 'X';
      b[0][2] = 'O';
      b[1][1] = 'X';
      final pos = ai.getBestMove(b, 3, difficulty: Difficulty.hard);
      final r = pos ~/ 3, c = pos % 3;
      expect(b[r][c], equals(''), reason: 'Hard AI must pick an empty cell');
    });

    test('hard mode takes an immediate column win', () {
      // X owns (0,0) and (1,0); hard AI should complete column 0 at (2,0).
      final b = emptyBoard(3);
      b[0][0] = 'X';
      b[1][0] = 'X';
      b[2][2] = 'O';
      b[1][2] = 'O';
      final pos = ai.getBestMove(b, 3, difficulty: Difficulty.hard);
      expect(pos, equals(2 * 3 + 0),
          reason: 'Hard AI should take the winning cell (2,0)');
    });

    test('getBestMove returns a valid cell index on a 4x4 board', () {
      final b = emptyBoard(4);
      b[0][0] = 'X';
      b[1][1] = 'O';
      final pos = ai.getBestMove(b, 4, difficulty: Difficulty.hard);
      final r = pos ~/ 4, c = pos % 4;
      expect(r, inInclusiveRange(0, 3));
      expect(c, inInclusiveRange(0, 3));
      expect(b[r][c], equals(''));
    });
  });

  // -------------------------------------------------------------------------
  // 3. Game win / draw detection (using _TestGame, no Firebase)
  // -------------------------------------------------------------------------
  group('Game win and draw detection', () {
    late _TestGame game;
    late Player p1, p2;

    setUp(() {
      game = _TestGame(3);
      p1 = _makePlayer('0', 'O'); // human
      p2 = _makePlayer('1', 'X'); // Tiko
      game.player1 = p1;
      game.player2 = p2;
      game.currentPlayer = p1;
      game.initialized = true;
    });

    test('no win on empty board', () {
      expect(game.checkWin(), isFalse);
    });

    test('no win on a partial board with no complete line', () {
      game.board.move(x: 0, y: 0, player: p1);
      game.board.move(x: 0, y: 1, player: p2);
      expect(game.checkWin(), isFalse);
    });

    test('detects row win (top row)', () {
      game.board.move(x: 0, y: 0, player: p1);
      game.board.move(x: 0, y: 1, player: p1);
      game.board.move(x: 0, y: 2, player: p1);
      expect(game.checkWin(), isTrue,
          reason: 'Player filling the entire top row should win');
    });

    test('detects column win (left column)', () {
      game.board.move(x: 0, y: 0, player: p1);
      game.board.move(x: 1, y: 0, player: p1);
      game.board.move(x: 2, y: 0, player: p1);
      expect(game.checkWin(), isTrue,
          reason: 'Player filling the left column should win');
    });

    test('detects main diagonal win (top-left → bottom-right)', () {
      game.board.move(x: 0, y: 0, player: p1);
      game.board.move(x: 1, y: 1, player: p1);
      game.board.move(x: 2, y: 2, player: p1);
      expect(game.checkWin(), isTrue);
    });

    test('detects anti-diagonal win (top-right → bottom-left)', () {
      game.board.move(x: 0, y: 2, player: p1);
      game.board.move(x: 1, y: 1, player: p1);
      game.board.move(x: 2, y: 0, player: p1);
      expect(game.checkWin(), isTrue);
    });

    test('win check is for the current player only, not the opponent', () {
      // p2 fills a row but currentPlayer is still p1 — no win should fire yet.
      game.board.move(x: 0, y: 0, player: p2);
      game.board.move(x: 0, y: 1, player: p2);
      game.board.move(x: 0, y: 2, player: p2);
      // currentPlayer is p1 — checkWin scans p1's cells → false.
      expect(game.checkWin(), isFalse);
      // Now advance to p2 and re-check.
      game.currentPlayer = p2;
      expect(game.checkWin(), isTrue);
    });

    test('detects draw when board is full with no winner', () {
      // Board (no complete line for either player):
      //   O  X  O
      //   X  X  O
      //   X  O  X
      game.board.move(x: 0, y: 0, player: p1); // O
      game.board.move(x: 0, y: 1, player: p2); // X
      game.board.move(x: 0, y: 2, player: p1); // O
      game.board.move(x: 1, y: 0, player: p2); // X
      game.board.move(x: 1, y: 1, player: p2); // X
      game.board.move(x: 1, y: 2, player: p1); // O
      game.board.move(x: 2, y: 0, player: p2); // X
      game.board.move(x: 2, y: 1, player: p1); // O
      game.board.move(x: 2, y: 2, player: p2); // X
      expect(game.isBoardFull(), isTrue);
      // checkWin() returns true for a draw (game-over event dispatched).
      expect(game.checkWin(), isTrue,
          reason: 'A full board with no winner should trigger game-over (draw)');
    });

    test('move() refuses to overwrite an occupied cell', () {
      game.board.move(x: 1, y: 1, player: p1);
      final placed = game.board.move(x: 1, y: 1, player: p2);
      expect(placed, isFalse,
          reason: 'Placing on an occupied cell must return false');
      expect(game.board[1][1].playerId, equals(p1.playerId),
          reason: 'Occupied cell must keep its original owner');
    });
  });

  // -------------------------------------------------------------------------
  // 4. Turn alternation
  // -------------------------------------------------------------------------
  group('Turn alternation via setNextPlayer()', () {
    test('alternates correctly p1 → p2 → p1', () {
      final game = _TestGame(3);
      final p1 = _makePlayer('0', 'O');
      final p2 = _makePlayer('1', 'X');
      game.player1 = p1;
      game.player2 = p2;
      game.currentPlayer = p1;

      expect(game.currentPlayer?.playerId, equals('0'));
      game.setNextPlayer();
      expect(game.currentPlayer?.playerId, equals('1'));
      game.setNextPlayer();
      expect(game.currentPlayer?.playerId, equals('0'));
    });
  });

  // -------------------------------------------------------------------------
  // 5. Full offline match vs Tiko AI
  // -------------------------------------------------------------------------
  group('Full offline match vs Tiko AI', () {
    /// Drives a complete 3x3 game: human always picks the first available
    /// empty cell, Tiko answers via TicTacToeAI at the given difficulty.
    /// Verifies:
    ///   • turn alternation (human/AI alternate correctly)
    ///   • every AI move lands on an empty cell
    ///   • the game reaches a terminal state (win or draw) within 9 moves
    ///   • Game.checkWin() agrees with the independent _checkPlayerWin helper
    void runFullMatch(Difficulty difficulty) {
      final game = _TestGame(3);
      final human = _makePlayer('0', 'O');
      final tiko = _makePlayer('1', 'X');
      game.player1 = human;
      game.player2 = tiko;
      game.currentPlayer = human; // human always goes first in this harness
      game.initialized = true;

      final ai = TicTacToeAI();
      bool gameEndedViaCheckWin = false;
      final List<String> moveLog = [];
      int humanMoveCount = 0;
      int tikoMoveCount = 0;

      for (int turn = 0; turn < 9 && !gameEndedViaCheckWin; turn++) {
        final isHumanTurn =
            game.currentPlayer?.playerId == human.playerId;

        if (isHumanTurn) {
          // --- Human: pick first empty cell ---
          bool placed = false;
          for (int r = 0; r < 3 && !placed; r++) {
            for (int c = 0; c < 3 && !placed; c++) {
              if (game.board[r][c].isBlank) {
                game.board.move(x: r, y: c, player: human);
                moveLog.add('Human($r,$c)');
                humanMoveCount++;
                placed = true;
              }
            }
          }
          expect(placed, isTrue,
              reason:
                  'Human could not find an empty cell on turn $turn (difficulty $difficulty)');
        } else {
          // --- Tiko AI: pick move via TicTacToeAI ---
          final aiBoard = _boardToAiFormat(game.board, human.playerId);
          final pos = ai.getBestMove(aiBoard, 3, difficulty: difficulty);
          final aiRow = pos ~/ 3;
          final aiCol = pos % 3;

          // Core assertion: AI must play into an empty cell.
          expect(game.board[aiRow][aiCol].isBlank, isTrue,
              reason: '[$difficulty] Tiko AI picked a non-empty cell '
                  '($aiRow,$aiCol) on turn $turn.\nAI board: $aiBoard\nMoves so far: $moveLog');

          game.board.move(x: aiRow, y: aiCol, player: tiko);
          moveLog.add('Tiko($aiRow,$aiCol)');
          tikoMoveCount++;
        }

        gameEndedViaCheckWin = game.checkWin();
        if (!gameEndedViaCheckWin) game.setNextPlayer();
      }

      // The loop must have terminated via game-over, not by exhausting turns
      // without a resolution.
      expect(gameEndedViaCheckWin, isTrue,
          reason: '[$difficulty] checkWin() never returned true.\nMoves: $moveLog');

      // Verify the terminal state independently.
      final humanWon = _checkPlayerWin(game.board, human.playerId, 3);
      final tikoWon = _checkPlayerWin(game.board, tiko.playerId, 3);
      final isDraw = game.isBoardFull() && !humanWon && !tikoWon;

      expect(humanWon || tikoWon || isDraw, isTrue,
          reason: '[$difficulty] Board is in an invalid terminal state.\n'
              'humanWon=$humanWon tikoWon=$tikoWon isBoardFull=${game.isBoardFull()}\n'
              'Moves: $moveLog');

      // Turn counts must be consistent: total moves = humanMoves + tikoMoves,
      // and they differ by at most 1 (human always goes first here).
      final totalMoves = humanMoveCount + tikoMoveCount;
      expect(totalMoves, greaterThanOrEqualTo(1));
      expect((humanMoveCount - tikoMoveCount).abs(), lessThanOrEqualTo(1),
          reason:
              '[$difficulty] Turn counts diverged: human=$humanMoveCount tiko=$tikoMoveCount');
    }

    test('easy difficulty: full match to terminal state', () {
      runFullMatch(Difficulty.easy);
    });

    test('medium difficulty: full match to terminal state', () {
      runFullMatch(Difficulty.medium);
    });

    test('hard difficulty: full match to terminal state; hard AI never loses to random human', () {
      // With hard AI and human always picking the first available cell (a
      // suboptimal strategy), the minimax AI on a 3x3 board should either win
      // or draw — it never loses.  This test runs the full game and asserts
      // the AI did not lose.
      final game = _TestGame(3);
      final human = _makePlayer('0', 'O');
      final tiko = _makePlayer('1', 'X');
      game.player1 = human;
      game.player2 = tiko;
      game.currentPlayer = human;
      game.initialized = true;

      final ai = TicTacToeAI();
      bool gameEndedViaCheckWin = false;
      final List<String> moveLog = [];

      for (int turn = 0; turn < 9 && !gameEndedViaCheckWin; turn++) {
        final isHumanTurn = game.currentPlayer?.playerId == human.playerId;

        if (isHumanTurn) {
          bool placed = false;
          for (int r = 0; r < 3 && !placed; r++) {
            for (int c = 0; c < 3 && !placed; c++) {
              if (game.board[r][c].isBlank) {
                game.board.move(x: r, y: c, player: human);
                moveLog.add('Human($r,$c)');
                placed = true;
              }
            }
          }
        } else {
          final aiBoard = _boardToAiFormat(game.board, human.playerId);
          final pos = ai.getBestMove(aiBoard, 3, difficulty: Difficulty.hard);
          final aiRow = pos ~/ 3, aiCol = pos % 3;
          expect(game.board[aiRow][aiCol].isBlank, isTrue);
          game.board.move(x: aiRow, y: aiCol, player: tiko);
          moveLog.add('Tiko($aiRow,$aiCol)');
        }

        gameEndedViaCheckWin = game.checkWin();
        if (!gameEndedViaCheckWin) game.setNextPlayer();
      }

      expect(gameEndedViaCheckWin, isTrue);

      final humanWon = _checkPlayerWin(game.board, human.playerId, 3);
      expect(humanWon, isFalse,
          reason: 'Hard AI should never lose to a first-available-cell human.\n'
              'Moves: $moveLog');
    });

    test('all three difficulties produce a valid terminal board (no double occupancy)', () {
      for (final difficulty in Difficulty.values) {
        final game = _TestGame(3);
        final human = _makePlayer('0', 'O');
        final tiko = _makePlayer('1', 'X');
        game.player1 = human;
        game.player2 = tiko;
        game.currentPlayer = human;
        game.initialized = true;

        final ai = TicTacToeAI();
        bool gameEnded = false;

        for (int turn = 0; turn < 9 && !gameEnded; turn++) {
          final isHumanTurn =
              game.currentPlayer?.playerId == human.playerId;

          if (isHumanTurn) {
            for (int r = 0; r < 3; r++) {
              bool placed = false;
              for (int c = 0; c < 3 && !placed; c++) {
                if (game.board[r][c].isBlank) {
                  game.board.move(x: r, y: c, player: human);
                  placed = true;
                }
              }
              if (placed) break;
            }
          } else {
            final aiBoard = _boardToAiFormat(game.board, human.playerId);
            final pos = ai.getBestMove(aiBoard, 3, difficulty: difficulty);
            final aiRow = pos ~/ 3, aiCol = pos % 3;
            expect(game.board[aiRow][aiCol].isBlank, isTrue,
                reason:
                    '[$difficulty] AI picked an already-occupied cell ($aiRow,$aiCol)');
            game.board.move(x: aiRow, y: aiCol, player: tiko);
          }

          gameEnded = game.checkWin();
          if (!gameEnded) game.setNextPlayer();
        }

        // Each cell must be owned by at most one player.
        for (int r = 0; r < 3; r++) {
          for (int c = 0; c < 3; c++) {
            final pos = game.board[r][c];
            if (!pos.isBlank) {
              expect(
                [human.playerId, tiko.playerId],
                contains(pos.playerId),
                reason:
                    '[$difficulty] Cell ($r,$c) has unexpected owner ${pos.playerId}',
              );
            }
          }
        }

        expect(gameEnded, isTrue,
            reason: '[$difficulty] Game never reached terminal state');
      }
    });
  });
}
