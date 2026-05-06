import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../game/match3_provider.dart';
import '../game/models.dart';
import 'gem_widget.dart';

class GameGrid extends StatefulWidget {
  const GameGrid({super.key});

  @override
  State<GameGrid> createState() => _GameGridState();
}

class _GameGridState extends State<GameGrid> {
  Position? _selectedPos;

  void _onPanUpdate(BuildContext context, int row, int col, DragUpdateDetails details) {
    final provider = context.read<Match3Provider>();
    if (provider.isProcessing || provider.status != GameStatus.playing) return;

    if (details.delta.dx.abs() > 5 || details.delta.dy.abs() > 5) {
      int dr = 0;
      int dc = 0;

      if (details.delta.dx.abs() > details.delta.dy.abs()) {
        dc = details.delta.dx > 0 ? 1 : -1;
      } else {
        dr = details.delta.dy > 0 ? 1 : -1;
      }

      int newRow = row + dr;
      int newCol = col + dc;

      if (newRow >= 0 && newRow < 8 && newCol >= 0 && newCol < 8) {
        Position a = Position(row, col);
        Position b = Position(newRow, newCol);
        
        provider.makeMove(a, b);
        setState(() {
          _selectedPos = null;
        });
      }
    }
  }

  void _onTap(BuildContext context, int row, int col) {
    final provider = context.read<Match3Provider>();
    if (provider.isProcessing || provider.status != GameStatus.playing) return;

    if (_selectedPos == null) {
      setState(() {
        _selectedPos = Position(row, col);
      });
    } else {
      Position pos2 = Position(row, col);
      if (_selectedPos == pos2) {
        setState(() {
          _selectedPos = null; // deselect
        });
      } else {
        provider.makeMove(_selectedPos!, pos2);
        setState(() {
          _selectedPos = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F13), // Very dark background like the screenshot
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12, width: 2),
      ),
      child: AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(
          builder: (context, constraints) {
            double cellWidth = constraints.maxWidth / 8;
            double cellHeight = constraints.maxHeight / 8;

            return Stack(
              clipBehavior: Clip.none,
              children: [
                // Background Highlight Grid
                for (int r = 0; r < 8; r++)
                  for (int c = 0; c < 8; c++)
                    Positioned(
                      top: r * cellHeight,
                      left: c * cellWidth,
                      width: cellWidth,
                      height: cellHeight,
                      child: Container(
                        decoration: BoxDecoration(
                          color: (_selectedPos?.row == r && _selectedPos?.col == c)
                              ? Colors.white24
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),

                // Animated Gems mapped to their absolute positions
                Selector<Match3Provider, List<GemWidgetData>>(
                  selector: (_, provider) {
                    if (provider.board.isEmpty) return [];
                    List<GemWidgetData> activeGems = [];
                    for (int r = 0; r < 8; r++) {
                      for (int c = 0; c < 8; c++) {
                        if (r < provider.board.length && c < provider.board[r].length && provider.board[r][c] != null) {
                          activeGems.add(GemWidgetData(
                            gem: provider.board[r][c]!,
                            row: r,
                            col: c,
                          ));
                        }
                      }
                    }
                    return activeGems;
                  },
                  builder: (context, gems, child) {
                    return Stack(
                      clipBehavior: Clip.none,
                      children: gems.map((gemData) {
                        return AnimatedPositioned(
                          key: ValueKey(gemData.gem.id),
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                          top: gemData.row * cellHeight,
                          left: gemData.col * cellWidth,
                          width: cellWidth,
                          height: cellHeight,
                          child: GestureDetector(
                            onTap: () => _onTap(context, gemData.row, gemData.col),
                            onPanUpdate: (details) => _onPanUpdate(context, gemData.row, gemData.col, details),
                            child: GemWidget(gem: gemData.gem),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class GemWidgetData {
  final Gem gem;
  final int row;
  final int col;

  GemWidgetData({required this.gem, required this.row, required this.col});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GemWidgetData &&
          runtimeType == other.runtimeType &&
          gem == other.gem &&
          row == other.row &&
          col == other.col;

  @override
  int get hashCode => gem.hashCode ^ row.hashCode ^ col.hashCode;
}
