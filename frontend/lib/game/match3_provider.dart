import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import 'models.dart';
import 'match3_logic.dart';

class Match3Provider extends ChangeNotifier {
  List<List<Gem?>> board = List.generate(Match3Logic.rows, (_) => List.filled(Match3Logic.cols, null));
  int score = 0;
  int movesLeft = 25;
  int targetScore = 1500;
  int currentLevel = 1;
  int cumulativeTarget = 0;
  int timeRemaining = 290; // 4 minutes and 50 seconds
  Timer? _timer;
  GravityDirection currentGravity = GravityDirection.down;
  bool showBonusMessage = false;
  int lives = 5;
  
  GameStatus status = GameStatus.playing;
  bool isProcessing = true; // Lock until initialized
  int currentCombo = 0;
  bool _isGameEnded = false;

  final AudioPlayer _audioPlayer = AudioPlayer();

  Match3Provider() {
    _initializeGame();
  }

  Future<void> _initializeGame({bool isReplay = false, bool isNextLevel = false}) async {
    _isGameEnded = false;
    final prefs = await SharedPreferences.getInstance();
    
    if (isReplay) {
      score = 0;
      cumulativeTarget = 0;
      currentLevel = 1;
      await prefs.setInt('current_level', 1);
      await prefs.setInt('score', 0);
      await prefs.setInt('cumulative_target', 0);
    } else if (isNextLevel) {
      // Load incremented level and updated score/target saved by _triggerWin
      currentLevel = prefs.getInt('current_level') ?? 1;
      score = prefs.getInt('score') ?? 0;
      cumulativeTarget = prefs.getInt('cumulative_target') ?? 0;
    } else {
      // fresh load
      score = prefs.getInt('score') ?? 0;
      cumulativeTarget = prefs.getInt('cumulative_target') ?? 0;
      currentLevel = prefs.getInt('current_level') ?? 1;
    }
    
    if (!isNextLevel) {
      lives = prefs.getInt('lives') ?? 5;
      if (lives <= 0) {
        status = GameStatus.outOfLives;
        isProcessing = false;
        notifyListeners();
        return;
      }
      
      // Deduct a life ONLY when starting fresh or replaying, not when advancing to next level
      lives--;
      await prefs.setInt('lives', lives);
    }

    print('DEBUG level at init: $currentLevel');

    board = Match3Logic.generateGrid();
    if (!Match3Logic.hasValidMoves(board)) {
      Match3Logic.shuffleBoard(board);
    }
    
    movesLeft = max(10, 25 - (currentLevel - 1));
    targetScore = (1000 * pow(1.3, currentLevel)).toInt();
    
    print('DEBUG: Level=$currentLevel, Target=$targetScore, Score=$score');
    timeRemaining = max(60, 300 - ((currentLevel - 1) * 15));
    currentGravity = GravityDirection.down;
    showBonusMessage = false;
    status = GameStatus.playing;
    isProcessing = false;
    _startTimer();
    notifyListeners();
  }

  void _playSound(String fileName) async {
    // Placeholder for audio. Add actual .mp3 files to assets/sounds/ and uncomment.
    // try {
    //   await _audioPlayer.play(AssetSource('sounds/$fileName'));
    // } catch (e) {
    //   print("Audio error: $e");
    // }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (status == GameStatus.playing && timeRemaining > 0) {
        timeRemaining--;
        notifyListeners();
        if (timeRemaining <= 0) {
          await _checkEndGame();
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('current_level', currentLevel);
    await prefs.setInt('score', score);
    await prefs.setInt('cumulative_target', cumulativeTarget);
    print('DEBUG: Progress saved. Level: $currentLevel, Score: $score, CumulativeTarget: $cumulativeTarget');
  }

  Future<void> _triggerWin() async {
    if (_isGameEnded) return;
    _isGameEnded = true;
    status = GameStatus.win;
    cumulativeTarget += targetScore;
    currentLevel++;
    await saveProgress();
    notifyListeners();
  }

  void resetGame() {
    _isGameEnded = false;
    score = 0;
    cumulativeTarget = 0;
    currentLevel = 1;
    _initializeGame(isReplay: true);
  }

  void nextLevel() async {
    _isGameEnded = false;
    // currentLevel and cumulativeTarget are already updated in _triggerWin
    _playSound('level_up.mp3');
    _initializeGame(isNextLevel: true);
  }

  Future<void> _checkEndGame() async {
    if (_isGameEnded || status == GameStatus.win) return; // Already won

    print('DEBUG checkEndGame: moves=$movesLeft, time=$timeRemaining, score=$score, target=${cumulativeTarget + targetScore}');

    if (movesLeft <= 0 || timeRemaining <= 0) {
      if (score >= (cumulativeTarget + targetScore)) {
        await _triggerWin();
      } else {
        status = GameStatus.lose;
        notifyListeners();
      }
    }
  }

  void togglePause() {
    if (status == GameStatus.playing) {
      status = GameStatus.paused;
    } else if (status == GameStatus.paused) {
      status = GameStatus.playing;
    }
    notifyListeners();
  }

  void revive() {
    movesLeft += 5;
    if (timeRemaining <= 0) timeRemaining = 30;
    status = GameStatus.playing;
    _isGameEnded = false;
    notifyListeners();
  }

  bool _isAdjacent(Position a, Position b) {
    int dr = (a.row - b.row).abs();
    int dc = (a.col - b.col).abs();
    return (dr == 1 && dc == 0) || (dr == 0 && dc == 1);
  }

  Future<void> makeMove(Position a, Position b) async {
    if (isProcessing || status != GameStatus.playing) return;
    if (!_isAdjacent(a, b)) return;

    isProcessing = true;
    notifyListeners();

    // 1. Swap & Deduct Move (Always)
    _swap(a, b);
    movesLeft--;
    HapticFeedback.lightImpact();
    notifyListeners();

    // Wait for swap animation
    await Future.delayed(const Duration(milliseconds: 200));

    // 2. Check match
    Set<Position> matches = Match3Logic.findMatches(board);
    if (matches.isEmpty) {
      // Rollback
      _swap(a, b);
      HapticFeedback.selectionClick();
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 200));
      
      await _checkEndGame();
      isProcessing = false;
      notifyListeners();
      return;
    }

    // Move is valid
    currentCombo = 0;
    
    // Rotate gravity every 5 moves
    if (movesLeft % 5 == 0 && movesLeft > 0 && movesLeft < 25) {
      _rotateGravity();
      showBonusMessage = true;
      notifyListeners();
      
      Future.delayed(const Duration(seconds: 2), () {
        showBonusMessage = false;
        notifyListeners();
      });
    }
    
    // 3. Game Loop
    await _gameLoop();

    // 4. Check End Game condition
    if (_isGameEnded) {
      isProcessing = false;
      notifyListeners();
      return;
    }

    await _checkEndGame();

    isProcessing = false;
    notifyListeners();
  }

  void _swap(Position a, Position b) {
    Gem? temp = board[a.row][a.col];
    board[a.row][a.col] = board[b.row][b.col];
    board[b.row][b.col] = temp;
  }

  void _rotateGravity() {
    int nextIndex = (currentGravity.index + 1) % 4;
    currentGravity = GravityDirection.values[nextIndex];
  }

  Future<void> _gameLoop() async {
    bool hasMatches = true;

    while (hasMatches && status == GameStatus.playing) {
      Set<Position> matches = Match3Logic.findMatches(board);
      if (matches.isEmpty) {
        hasMatches = false;
        continue;
      }

      currentCombo++;
      if (currentCombo > 1) {
        HapticFeedback.mediumImpact(); // Combo
      } else {
        HapticFeedback.lightImpact();
      }

      // Mark matched
      for (var pos in matches) {
        board[pos.row][pos.col] = board[pos.row][pos.col]?.copyWith(isMatched: true);
      }
      
      double multiplier = 1.0;
      if (currentGravity == GravityDirection.up) multiplier = 1.5;
      else if (currentGravity == GravityDirection.left || currentGravity == GravityDirection.right) multiplier = 2.0;

      score += (matches.length * 10 * currentCombo * multiplier).toInt();
      notifyListeners();

      // Instant win condition
      if (!_isGameEnded && score >= (cumulativeTarget + targetScore)) {
        await _triggerWin();
        return; // End loop immediately
      }

      // Wait for remove animation (scale + fade)
      await Future.delayed(const Duration(milliseconds: 300));

      // Remove & Apply Gravity
      Match3Logic.applyGravity(board, currentGravity);
      notifyListeners();

      // Wait for gravity drop
      await Future.delayed(const Duration(milliseconds: 300));

      // Refill
      Match3Logic.refillBoard(board, currentGravity);
      notifyListeners();

      // Wait for drop-in animation
      await Future.delayed(const Duration(milliseconds: 300));
    }

    _playSound('combo_end.mp3');

    // Safety: If board is stable but has no valid moves left
    if (status == GameStatus.playing && !Match3Logic.hasValidMoves(board)) {
      Match3Logic.shuffleBoard(board);
      notifyListeners();
      // Wait for shuffle animation/feedback
      HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 400));
      // Re-run the loop in case the shuffle accidentally created a match 
      // (though our logic prevents this, it's safe to loop).
    }
  }
}
