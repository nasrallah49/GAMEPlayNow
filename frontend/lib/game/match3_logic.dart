import 'dart:math';
import 'models.dart';

class Match3Logic {
  static const int rows = 8;
  static const int cols = 8;
  static const int numTypes = 6;
  static int gemIdCounter = 0;
  static final Random _random = Random();

  /// Generate an initial grid ensuring no matches.
  static List<List<Gem?>> generateGrid() {
    gemIdCounter = 0;
    List<List<Gem?>> grid = List.generate(rows, (_) => List.filled(cols, null));
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        grid[r][c] = _createRandomGem(r, c, grid);
      }
    }
    return grid;
  }

  static Gem _createRandomGem(int r, int c, List<List<Gem?>> grid) {
    int type;
    do {
      type = _random.nextInt(numTypes);
    } while ((r >= 2 && grid[r - 1][c]?.type == type && grid[r - 2][c]?.type == type) ||
             (c >= 2 && grid[r][c - 1]?.type == type && grid[r][c - 2]?.type == type));
    
    return Gem(id: gemIdCounter++, type: type);
  }

  /// Finds all matches (horizontal and vertical) of 3 or more.
  static Set<Position> findMatches(List<List<Gem?>> grid) {
    Set<Position> matchedPositions = {};

    // Horizontal check
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols - 2; c++) {
        if (grid[r][c] == null || grid[r][c]!.isMatched) continue;
        int type = grid[r][c]!.type;
        if (grid[r][c + 1]?.type == type && grid[r][c + 2]?.type == type) {
          matchedPositions.add(Position(r, c));
          matchedPositions.add(Position(r, c + 1));
          matchedPositions.add(Position(r, c + 2));
          int k = c + 3;
          while (k < cols && grid[r][k]?.type == type) {
            matchedPositions.add(Position(r, k));
            k++;
          }
        }
      }
    }

    // Vertical check
    for (int c = 0; c < cols; c++) {
      for (int r = 0; r < rows - 2; r++) {
        if (grid[r][c] == null || grid[r][c]!.isMatched) continue;
        int type = grid[r][c]!.type;
        if (grid[r + 1][c]?.type == type && grid[r + 2][c]?.type == type) {
          matchedPositions.add(Position(r, c));
          matchedPositions.add(Position(r + 1, c));
          matchedPositions.add(Position(r + 2, c));
          int k = r + 3;
          while (k < rows && grid[k][c]?.type == type) {
            matchedPositions.add(Position(k, c));
            k++;
          }
        }
      }
    }

    return matchedPositions;
  }

  /// Applies gravity, making gems fall based on direction.
  static void applyGravity(List<List<Gem?>> grid, GravityDirection direction) {
    if (direction == GravityDirection.down) {
      for (int c = 0; c < cols; c++) {
        int writeRow = rows - 1;
        for (int r = rows - 1; r >= 0; r--) {
          if (grid[r][c] != null && !grid[r][c]!.isMatched) {
            if (writeRow != r) {
              grid[writeRow][c] = grid[r][c];
              grid[r][c] = null;
            }
            writeRow--;
          } else if (grid[r][c]?.isMatched == true) {
            grid[r][c] = null;
          }
        }
      }
    } else if (direction == GravityDirection.up) {
      for (int c = 0; c < cols; c++) {
        int writeRow = 0;
        for (int r = 0; r < rows; r++) {
          if (grid[r][c] != null && !grid[r][c]!.isMatched) {
            if (writeRow != r) {
              grid[writeRow][c] = grid[r][c];
              grid[r][c] = null;
            }
            writeRow++;
          } else if (grid[r][c]?.isMatched == true) {
            grid[r][c] = null;
          }
        }
      }
    } else if (direction == GravityDirection.left) {
      for (int r = 0; r < rows; r++) {
        int writeCol = 0;
        for (int c = 0; c < cols; c++) {
          if (grid[r][c] != null && !grid[r][c]!.isMatched) {
            if (writeCol != c) {
              grid[r][writeCol] = grid[r][c];
              grid[r][c] = null;
            }
            writeCol++;
          } else if (grid[r][c]?.isMatched == true) {
            grid[r][c] = null;
          }
        }
      }
    } else if (direction == GravityDirection.right) {
      for (int r = 0; r < rows; r++) {
        int writeCol = cols - 1;
        for (int c = cols - 1; c >= 0; c--) {
          if (grid[r][c] != null && !grid[r][c]!.isMatched) {
            if (writeCol != c) {
              grid[r][writeCol] = grid[r][c];
              grid[r][c] = null;
            }
            writeCol--;
          } else if (grid[r][c]?.isMatched == true) {
            grid[r][c] = null;
          }
        }
      }
    }
  }

  /// Refills the top empty spaces with new gems.
  static void refillBoard(List<List<Gem?>> grid, GravityDirection direction) {
    if (direction == GravityDirection.down) {
      for (int c = 0; c < cols; c++) {
        for (int r = 0; r < rows; r++) {
          if (grid[r][c] == null) grid[r][c] = Gem(id: gemIdCounter++, type: _random.nextInt(numTypes));
        }
      }
    } else if (direction == GravityDirection.up) {
      for (int c = 0; c < cols; c++) {
        for (int r = rows - 1; r >= 0; r--) {
          if (grid[r][c] == null) grid[r][c] = Gem(id: gemIdCounter++, type: _random.nextInt(numTypes));
        }
      }
    } else if (direction == GravityDirection.left) {
      for (int r = 0; r < rows; r++) {
        for (int c = cols - 1; c >= 0; c--) {
          if (grid[r][c] == null) grid[r][c] = Gem(id: gemIdCounter++, type: _random.nextInt(numTypes));
        }
      }
    } else if (direction == GravityDirection.right) {
      for (int r = 0; r < rows; r++) {
        for (int c = 0; c < cols; c++) {
          if (grid[r][c] == null) grid[r][c] = Gem(id: gemIdCounter++, type: _random.nextInt(numTypes));
        }
      }
    }
  }

  /// Checks if there is at least one valid move left on the board.
  static bool hasValidMoves(List<List<Gem?>> grid) {
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (grid[r][c] == null) continue;

        // Check right swap
        if (c < cols - 1 && grid[r][c + 1] != null) {
          _swap(grid, r, c, r, c + 1);
          bool hasMatch = findMatches(grid).isNotEmpty;
          _swap(grid, r, c, r, c + 1); // swap back
          if (hasMatch) return true;
        }

        // Check bottom swap
        if (r < rows - 1 && grid[r + 1][c] != null) {
          _swap(grid, r, c, r + 1, c);
          bool hasMatch = findMatches(grid).isNotEmpty;
          _swap(grid, r, c, r + 1, c); // swap back
          if (hasMatch) return true;
        }
      }
    }
    return false;
  }

  static void _swap(List<List<Gem?>> grid, int r1, int c1, int r2, int c2) {
    Gem? temp = grid[r1][c1];
    grid[r1][c1] = grid[r2][c2];
    grid[r2][c2] = temp;
  }

  /// Shuffles the board until there are valid moves but no immediate matches.
  static void shuffleBoard(List<List<Gem?>> grid) {
    List<Gem> gems = [];
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (grid[r][c] != null) {
          gems.add(grid[r][c]!);
        }
      }
    }

    do {
      gems.shuffle(_random);
      int index = 0;
      for (int r = 0; r < rows; r++) {
        for (int c = 0; c < cols; c++) {
          if (grid[r][c] != null) {
            grid[r][c] = gems[index++];
          }
        }
      }
    } while (findMatches(grid).isNotEmpty || !hasValidMoves(grid));
  }
}
