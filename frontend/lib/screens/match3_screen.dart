import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../game/match3_provider.dart';
import '../game/models.dart';
import '../widgets/game_grid.dart';
import '../widgets/game_dialogs.dart';

class Match3Screen extends StatelessWidget {
  final String gameId;

  const Match3Screen({super.key, required this.gameId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => Match3Provider(),
      child: _Match3ScreenContent(gameId: gameId),
    );
  }
}

class _Match3ScreenContent extends StatefulWidget {
  final String gameId;

  const _Match3ScreenContent({required this.gameId});

  @override
  State<_Match3ScreenContent> createState() => _Match3ScreenContentState();
}

class _Match3ScreenContentState extends State<_Match3ScreenContent> {
  late NavigatorState _navigator;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _navigator = Navigator.of(context);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<Match3Provider>().addListener(_onGameStateChanged);
    });
  }

  void _onGameStateChanged() {
    if (!mounted) return;
    final provider = context.read<Match3Provider>();
    if (provider.status == GameStatus.paused) {
      GameDialogs.showPauseMenu(context, provider, _navigator);
    } else if (provider.status == GameStatus.lose) {
      GameDialogs.showGameOver(context, provider, provider.score, _navigator);
    } else if (provider.status == GameStatus.win) {
      GameDialogs.showWinDialog(context, provider, provider.score, _navigator);
    } else if (provider.status == GameStatus.outOfLives) {
      GameDialogs.showOutOfLives(context, provider, _navigator);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2E2A3A), // Dark purple/grey background
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.white24,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const Spacer(),
                  
                  Selector<Match3Provider, GravityDirection>(
                    selector: (_, provider) => provider.currentGravity,
                    builder: (context, gravity, _) {
                      IconData icon;
                      switch (gravity) {
                        case GravityDirection.up: icon = Icons.arrow_upward; break;
                        case GravityDirection.down: icon = Icons.arrow_downward; break;
                        case GravityDirection.left: icon = Icons.arrow_back; break;
                        case GravityDirection.right: icon = Icons.arrow_forward; break;
                      }
                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, anim) => RotationTransition(turns: anim, child: child),
                        child: Container(
                          key: ValueKey(gravity),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.purpleAccent.withOpacity(0.2),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.purpleAccent, width: 2),
                          ),
                          child: Icon(icon, color: Colors.purpleAccent, size: 24),
                        ),
                      );
                    },
                  ),
                  
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.emoji_events, color: Colors.yellow, size: 16),
                        const SizedBox(width: 4),
                        Selector<Match3Provider, int>(
                          selector: (_, provider) => provider.score,
                          builder: (context, score, _) => Text(
                            '$score',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Icon(Icons.timer, color: Color(0xFF4ADE80), size: 16),
                        const SizedBox(width: 4),
                        Selector<Match3Provider, int>(
                          selector: (_, provider) => provider.timeRemaining,
                          builder: (context, time, _) {
                            int minutes = time ~/ 60;
                            int seconds = time % 60;
                            String formattedTime = '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
                            return Text(formattedTime, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold));
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Status Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F0F13),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        const Text('MOVES', style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
                        Selector<Match3Provider, int>(
                          selector: (_, provider) => provider.movesLeft,
                          builder: (context, moves, _) => Text(
                            '$moves',
                            style: const TextStyle(color: Color(0xFF4ADE80), fontSize: 24, fontWeight: FontWeight.w900),
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Column(
                          children: [
                            const Text('TARGET', style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Selector<Match3Provider, (int, int, int)>(
                              selector: (_, p) => (p.score, p.cumulativeTarget, p.targetScore),
                              builder: (context, data, _) {
                                final (score, cumulative, target) = data;
                                double progress = ((score - cumulative) / target).clamp(0.0, 1.0);
                                return LinearProgressIndicator(
                                  value: progress,
                                  backgroundColor: Colors.white12,
                                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4ADE80)),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    Column(
                      children: [
                        const Text('LEVEL', style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
                        Selector<Match3Provider, int>(
                          selector: (_, provider) => provider.currentLevel,
                          builder: (context, level, _) {
                            String label = 'EASY';
                            Color color = Colors.green;
                            bool pulse = false;
                            
                            if (level >= 13) { label = 'EXTREME'; color = Colors.purpleAccent; pulse = true; }
                            else if (level >= 8) { label = 'HARD'; color = Colors.red; }
                            else if (level >= 4) { label = 'MEDIUM'; color = Colors.orange; }
                            
                            Widget textWidget = Column(
                              children: [
                                Text(
                                  '$level',
                                  style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.w900, height: 1.0),
                                ),
                                Text(
                                  label,
                                  style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.bold),
                                ),
                              ],
                            );

                            if (pulse) {
                              return _PulseWidget(child: textWidget);
                            }
                            return textWidget;
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
            
            // Grid & Bonus Overlay
            Stack(
              alignment: Alignment.center,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: GameGrid(),
                ),
                Selector<Match3Provider, bool>(
                  selector: (_, provider) => provider.showBonusMessage,
                  builder: (context, showBonus, _) {
                    return IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: showBonus ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 300),
                        child: AnimatedScale(
                          scale: showBonus ? 1.2 : 0.5,
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.elasticOut,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Colors.purpleAccent, Colors.pinkAccent]),
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(color: Colors.purpleAccent.withOpacity(0.5), blurRadius: 20, spreadRadius: 5)
                              ],
                            ),
                            child: const Text(
                              '+ANTIGRAVITY BONUS!',
                              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),

            const Spacer(),

            // Bottom Bar
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.pause, color: Color(0xFF4ADE80)),
                      onPressed: () => context.read<Match3Provider>().togglePause(),
                    ),
                    IconButton(
                      icon: const Icon(Icons.generating_tokens, color: Colors.pinkAccent),
                      onPressed: () {}, // Optional power-up
                    ),
                    IconButton(
                      icon: const Icon(Icons.home, color: Color(0xFF4ADE80)),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PulseWidget extends StatefulWidget {
  final Widget child;
  const _PulseWidget({required this.child});

  @override
  State<_PulseWidget> createState() => _PulseWidgetState();
}

class _PulseWidgetState extends State<_PulseWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 1.0, end: 1.2).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _animation,
      child: widget.child,
    );
  }
}
