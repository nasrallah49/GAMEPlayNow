import 'package:flutter/foundation.dart';

enum GameStatus {
  playing,
  paused,
  win,
  lose,
  outOfLives
}

enum GravityDirection {
  up,
  down,
  left,
  right
}

enum GemPowerUp {
  none,
  bomb,
  colorBomb
}

class Position {
  final int row;
  final int col;

  const Position(this.row, this.col);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Position && runtimeType == other.runtimeType && row == other.row && col == other.col;

  @override
  int get hashCode => row.hashCode ^ col.hashCode;

  @override
  String toString() => 'Position($row, $col)';
}

class Gem {
  final int id; // Unique ID to keep track of individual gems across rebuilds/animations
  final int type; // Shape/Color type (e.g., 0-5)
  bool isMatched; // Marked for deletion
  GemPowerUp powerUp;

  Gem({
    required this.id,
    required this.type,
    this.isMatched = false,
    this.powerUp = GemPowerUp.none,
  });

  Gem copyWith({
    int? id,
    int? type,
    bool? isMatched,
    GemPowerUp? powerUp,
  }) {
    return Gem(
      id: id ?? this.id,
      type: type ?? this.type,
      isMatched: isMatched ?? this.isMatched,
      powerUp: powerUp ?? this.powerUp,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Gem && runtimeType == other.runtimeType && id == other.id && type == other.type && isMatched == other.isMatched && powerUp == other.powerUp;

  @override
  int get hashCode => id.hashCode ^ type.hashCode ^ isMatched.hashCode ^ powerUp.hashCode;
}
