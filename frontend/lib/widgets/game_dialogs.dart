import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../game/match3_provider.dart';
import '../game/models.dart';

class GameDialogs {
  static void showPauseMenu(BuildContext context, Match3Provider provider, [NavigatorState? parentNavigator]) {
    final navigator = parentNavigator ?? Navigator.of(context);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ChangeNotifierProvider.value(
        value: provider,
        child: _PauseDialog(navigator: navigator),
      ),
    );
  }

  static void showOutOfLives(BuildContext context, Match3Provider provider, [NavigatorState? parentNavigator]) {
    final navigator = parentNavigator ?? Navigator.of(context);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ChangeNotifierProvider.value(
        value: provider,
        child: _OutOfLivesDialog(navigator: navigator),
      ),
    );
  }

  static void showGameOver(BuildContext context, Match3Provider provider, int score, [NavigatorState? parentNavigator]) {
    final navigator = parentNavigator ?? Navigator.of(context);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ChangeNotifierProvider.value(
        value: provider,
        child: _GameOverDialog(score: score, navigator: navigator),
      ),
    );
  }

  static void showWinDialog(BuildContext context, Match3Provider provider, int score, [NavigatorState? parentNavigator]) {
    final navigator = parentNavigator ?? Navigator.of(context);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ChangeNotifierProvider.value(
        value: provider,
        child: _WinDialog(score: score, navigator: navigator),
      ),
    );
  }
}

class _PauseDialog extends StatelessWidget {
  final NavigatorState navigator;
  const _PauseDialog({required this.navigator});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFFB4F2B1), // Neon green
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('GAME PAUSED', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2)),
            const Text('PAUSE', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900)),
            const SizedBox(height: 20),
            Container(height: 2, width: 40, color: Colors.pinkAccent),
            const SizedBox(height: 30),
            
            // Play Button
            GestureDetector(
              onTap: () {
                context.read<Match3Provider>().togglePause();
                navigator.pop();
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Color(0xFF4ADE80),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.play_arrow, size: 40, color: Colors.black),
              ),
            ),
            const SizedBox(height: 30),
            
            // Toggles
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildToggle(Icons.music_note, () {}),
                const SizedBox(width: 16),
                _buildToggle(Icons.volume_up, () {}),
                const SizedBox(width: 16),
                _buildToggle(Icons.refresh, () {
                  final provider = context.read<Match3Provider>();
                  navigator.pop();
                  provider.resetGame();
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggle(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: const BoxDecoration(
          color: Colors.black87,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: const Color(0xFFB4F2B1)),
      ),
    );
  }
}

class _OutOfLivesDialog extends StatelessWidget {
  final NavigatorState navigator;
  const _OutOfLivesDialog({required this.navigator});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFFB4F2B1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('OUT OF LIVES!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 16),
            const Text('NEED A BOOST? Watch an ad to\njump back in!', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                context.read<Match3Provider>().revive();
                navigator.pop();
              },
              icon: const Icon(Icons.play_arrow, color: Colors.black),
              label: const Text('WATCH AD TO REVIVE', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4ADE80),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                final provider = context.read<Match3Provider>();
                final score = provider.score;
                navigator.pop(); // Close out of lives
                GameDialogs.showGameOver(context, provider, score, navigator);
              },
              child: const Text('NO THANKS, END GAME', style: TextStyle(color: Colors.black54, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}

class _GameOverDialog extends StatelessWidget {
  final int score;
  final NavigatorState navigator;
  const _GameOverDialog({required this.score, required this.navigator});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFFB4F2B1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('GAME\nOVER', textAlign: TextAlign.center, style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, height: 1.0)),
            const SizedBox(height: 20),
            const Text('FINAL SCORE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
            Text('$score', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900)),
            const SizedBox(height: 20),
            
            // Progress Box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('CURRENT PROGRESS', style: TextStyle(color: Colors.white54, fontSize: 10)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Level ${context.read<Match3Provider>().currentLevel}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      Builder(builder: (context) {
                        final provider = context.read<Match3Provider>();
                        double progress = ((provider.score - provider.cumulativeTarget) / 
                                           provider.targetScore).clamp(0.0, 1.0);
                        return Text('${(progress * 100).toInt()}%', style: const TextStyle(color: Color(0xFF4ADE80), fontWeight: FontWeight.bold));
                      }),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Builder(builder: (context) {
                    final provider = context.read<Match3Provider>();
                    double progress = ((provider.score - provider.cumulativeTarget) / 
                                       provider.targetScore).clamp(0.0, 1.0);
                    return LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.white12,
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4ADE80)),
                      borderRadius: BorderRadius.circular(4),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 30),
            
            ElevatedButton(
              onPressed: () {
                final provider = context.read<Match3Provider>();
                navigator.pop(); // close dialog
                provider.resetGame();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4ADE80),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              ),
              child: const Text('REPLAY', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                navigator.pop(); // close dialog
                navigator.pop(); // back to game_details_screen
              },
              child: const Text('BACK TO MENU', style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold)),
            ),

          ],
        ),
      ),
    );
  }
}

class _WinDialog extends StatelessWidget {
  final int score;
  final NavigatorState navigator;
  const _WinDialog({required this.score, required this.navigator});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFFB4F2B1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('LEVEL COMPLETE! 🏆', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, height: 1.2)),
            const SizedBox(height: 20),
            const Text('FINAL SCORE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
            Text('$score', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900)),
            const SizedBox(height: 30),
            
            ElevatedButton(
              onPressed: () {
                context.read<Match3Provider>().nextLevel();
                navigator.pop(); // close dialog
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4ADE80),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              ),
              child: const Text('NEXT LEVEL', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                navigator.pop();       // close dialog
                navigator.pop(score);  // back to game_details_screen
              },
              child: const Text('MAIN MENU', style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
