import 'package:flutter/material.dart';
import 'battle_dialog.dart';

void main() {
  runApp(const ChessApp());
}

class ChessApp extends StatelessWidget {
  const ChessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Battle Chess',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown),
        useMaterial3: true,
        fontFamily: 'serif',
      ),
      debugShowCheckedModeBanner: false,
      home: const ChessGame(),
    );
  }
}

enum PieceType { pawn, rook, knight, bishop, queen, king }

enum PieceColor { white, black }

class ChessPiece {
  final PieceType type;
  final PieceColor color;
  bool hasMoved;
  int currentHp;

  ChessPiece({
    required this.type,
    required this.color,
    this.hasMoved = false,
    int? currentHp,
  }) : currentHp = currentHp ?? _getMaxHp(type);

  static int _getMaxHp(PieceType type) {
    switch (type) {
      case PieceType.pawn:
        return 50;
      case PieceType.knight:
        return 80;
      case PieceType.bishop:
        return 75;
      case PieceType.rook:
        return 100;
      case PieceType.queen:
        return 120;
      case PieceType.king:
        return 150;
    }
  }

  int get maxHp => _getMaxHp(type);

  int get attack {
    switch (type) {
      case PieceType.pawn:
        return 15;
      case PieceType.knight:
        return 25;
      case PieceType.bishop:
        return 22;
      case PieceType.rook:
        return 28;
      case PieceType.queen:
        return 35;
      case PieceType.king:
        return 30;
    }
  }

  int get defense {
    switch (type) {
      case PieceType.pawn:
        return 8;
      case PieceType.knight:
        return 12;
      case PieceType.bishop:
        return 10;
      case PieceType.rook:
        return 15;
      case PieceType.queen:
        return 18;
      case PieceType.king:
        return 20;
    }
  }

  String get symbol {
    const Map<PieceType, String> symbols = {
      PieceType.king: '♔',
      PieceType.queen: '♕',
      PieceType.rook: '♖',
      PieceType.bishop: '♗',
      PieceType.knight: '♘',
      PieceType.pawn: '♙',
    };
    return symbols[type]!;
  }

  Color get pieceColor {
    return color == PieceColor.white ? Colors.white : Colors.black;
  }

  ChessPiece copyWith({bool? hasMoved, int? currentHp}) {
    return ChessPiece(
      type: type,
      color: color,
      hasMoved: hasMoved ?? this.hasMoved,
      currentHp: currentHp ?? this.currentHp,
    );
  }
}

class ChessGame extends StatefulWidget {
  const ChessGame({super.key});

  @override
  State<ChessGame> createState() => _ChessGameState();
}

class _ChessGameState extends State<ChessGame> {
  List<List<ChessPiece?>> board = List.generate(8, (_) => List.filled(8, null));
  PieceColor currentTurn = PieceColor.white;
  int? selectedRow;
  int? selectedCol;
  List<List<int>> validMoves = [];
  String gameStatus = '';
  bool isCheck = false;
  bool isCheckmate = false;

  @override
  void initState() {
    super.initState();
    _initializeBoard();
  }

  void _initializeBoard() {
    // Initialize pawns
    for (int i = 0; i < 8; i++) {
      board[1][i] = ChessPiece(type: PieceType.pawn, color: PieceColor.black);
      board[6][i] = ChessPiece(type: PieceType.pawn, color: PieceColor.white);
    }

    // Initialize rooks
    board[0][0] = ChessPiece(type: PieceType.rook, color: PieceColor.black);
    board[0][7] = ChessPiece(type: PieceType.rook, color: PieceColor.black);
    board[7][0] = ChessPiece(type: PieceType.rook, color: PieceColor.white);
    board[7][7] = ChessPiece(type: PieceType.rook, color: PieceColor.white);

    // Initialize knights
    board[0][1] = ChessPiece(type: PieceType.knight, color: PieceColor.black);
    board[0][6] = ChessPiece(type: PieceType.knight, color: PieceColor.black);
    board[7][1] = ChessPiece(type: PieceType.knight, color: PieceColor.white);
    board[7][6] = ChessPiece(type: PieceType.knight, color: PieceColor.white);

    // Initialize bishops
    board[0][2] = ChessPiece(type: PieceType.bishop, color: PieceColor.black);
    board[0][5] = ChessPiece(type: PieceType.bishop, color: PieceColor.black);
    board[7][2] = ChessPiece(type: PieceType.bishop, color: PieceColor.white);
    board[7][5] = ChessPiece(type: PieceType.bishop, color: PieceColor.white);

    // Initialize queens
    board[0][3] = ChessPiece(type: PieceType.queen, color: PieceColor.black);
    board[7][3] = ChessPiece(type: PieceType.queen, color: PieceColor.white);

    // Initialize kings
    board[0][4] = ChessPiece(type: PieceType.king, color: PieceColor.black);
    board[7][4] = ChessPiece(type: PieceType.king, color: PieceColor.white);
  }

  List<List<int>> _getValidMoves(int row, int col) {
    List<List<int>> moves = [];
    ChessPiece? piece = board[row][col];

    if (piece == null) return moves;

    switch (piece.type) {
      case PieceType.pawn:
        moves = _getPawnMoves(row, col, piece.color);
        break;
      case PieceType.rook:
        moves = _getRookMoves(row, col, piece.color);
        break;
      case PieceType.knight:
        moves = _getKnightMoves(row, col, piece.color);
        break;
      case PieceType.bishop:
        moves = _getBishopMoves(row, col, piece.color);
        break;
      case PieceType.queen:
        moves = _getQueenMoves(row, col, piece.color);
        break;
      case PieceType.king:
        moves = _getKingMoves(row, col, piece.color);
        break;
    }

    // Filter out moves that would put own king in check
    return moves.where((move) {
      return !_wouldBeInCheck(row, col, move[0], move[1], piece.color);
    }).toList();
  }

  List<List<int>> _getPawnMoves(int row, int col, PieceColor color) {
    List<List<int>> moves = [];
    int direction = color == PieceColor.white ? -1 : 1;
    int startRow = color == PieceColor.white ? 6 : 1;

    // Move forward one square
    if (_isValidPosition(row + direction, col) &&
        board[row + direction][col] == null) {
      moves.add([row + direction, col]);

      // Move forward two squares from starting position
      if (row == startRow && board[row + 2 * direction][col] == null) {
        moves.add([row + 2 * direction, col]);
      }
    }

    // Capture diagonally
    for (int dcol in [-1, 1]) {
      int newRow = row + direction;
      int newCol = col + dcol;
      if (_isValidPosition(newRow, newCol) &&
          board[newRow][newCol] != null &&
          board[newRow][newCol]!.color != color) {
        moves.add([newRow, newCol]);
      }
    }

    return moves;
  }

  List<List<int>> _getRookMoves(int row, int col, PieceColor color) {
    List<List<int>> moves = [];

    // Check all four directions
    for (var dir in [
      [-1, 0],
      [1, 0],
      [0, -1],
      [0, 1],
    ]) {
      int newRow = row + dir[0];
      int newCol = col + dir[1];

      while (_isValidPosition(newRow, newCol)) {
        if (board[newRow][newCol] == null) {
          moves.add([newRow, newCol]);
        } else {
          if (board[newRow][newCol]!.color != color) {
            moves.add([newRow, newCol]);
          }
          break;
        }
        newRow += dir[0];
        newCol += dir[1];
      }
    }

    return moves;
  }

  List<List<int>> _getKnightMoves(int row, int col, PieceColor color) {
    List<List<int>> moves = [];
    List<List<int>> knightMoves = [
      [-2, -1],
      [-2, 1],
      [-1, -2],
      [-1, 2],
      [1, -2],
      [1, 2],
      [2, -1],
      [2, 1],
    ];

    for (var move in knightMoves) {
      int newRow = row + move[0];
      int newCol = col + move[1];

      if (_isValidPosition(newRow, newCol)) {
        if (board[newRow][newCol] == null ||
            board[newRow][newCol]!.color != color) {
          moves.add([newRow, newCol]);
        }
      }
    }

    return moves;
  }

  List<List<int>> _getBishopMoves(int row, int col, PieceColor color) {
    List<List<int>> moves = [];

    // Check all four diagonal directions
    for (var dir in [
      [-1, -1],
      [-1, 1],
      [1, -1],
      [1, 1],
    ]) {
      int newRow = row + dir[0];
      int newCol = col + dir[1];

      while (_isValidPosition(newRow, newCol)) {
        if (board[newRow][newCol] == null) {
          moves.add([newRow, newCol]);
        } else {
          if (board[newRow][newCol]!.color != color) {
            moves.add([newRow, newCol]);
          }
          break;
        }
        newRow += dir[0];
        newCol += dir[1];
      }
    }

    return moves;
  }

  List<List<int>> _getQueenMoves(int row, int col, PieceColor color) {
    return [
      ..._getRookMoves(row, col, color),
      ..._getBishopMoves(row, col, color),
    ];
  }

  List<List<int>> _getKingMoves(int row, int col, PieceColor color) {
    List<List<int>> moves = [];

    for (int drow = -1; drow <= 1; drow++) {
      for (int dcol = -1; dcol <= 1; dcol++) {
        if (drow == 0 && dcol == 0) continue;

        int newRow = row + drow;
        int newCol = col + dcol;

        if (_isValidPosition(newRow, newCol)) {
          if (board[newRow][newCol] == null ||
              board[newRow][newCol]!.color != color) {
            moves.add([newRow, newCol]);
          }
        }
      }
    }

    return moves;
  }

  bool _isValidPosition(int row, int col) {
    return row >= 0 && row < 8 && col >= 0 && col < 8;
  }

  bool _wouldBeInCheck(
    int fromRow,
    int fromCol,
    int toRow,
    int toCol,
    PieceColor color,
  ) {
    // Simulate the move
    ChessPiece? movedPiece = board[fromRow][fromCol];
    ChessPiece? capturedPiece = board[toRow][toCol];

    board[toRow][toCol] = movedPiece;
    board[fromRow][fromCol] = null;

    bool inCheck = _isInCheck(color);

    // Undo the move
    board[fromRow][fromCol] = movedPiece;
    board[toRow][toCol] = capturedPiece;

    return inCheck;
  }

  bool _isInCheck(PieceColor color) {
    // Find the king
    int? kingRow, kingCol;
    for (int row = 0; row < 8; row++) {
      for (int col = 0; col < 8; col++) {
        if (board[row][col]?.type == PieceType.king &&
            board[row][col]?.color == color) {
          kingRow = row;
          kingCol = col;
          break;
        }
      }
    }

    if (kingRow == null || kingCol == null) return false;

    // Check if any opponent piece can capture the king
    for (int row = 0; row < 8; row++) {
      for (int col = 0; col < 8; col++) {
        ChessPiece? piece = board[row][col];
        if (piece != null && piece.color != color) {
          List<List<int>> moves = _getRawMoves(row, col, piece);
          for (var move in moves) {
            if (move[0] == kingRow && move[1] == kingCol) {
              return true;
            }
          }
        }
      }
    }

    return false;
  }

  List<List<int>> _getRawMoves(int row, int col, ChessPiece piece) {
    switch (piece.type) {
      case PieceType.pawn:
        return _getPawnMoves(row, col, piece.color);
      case PieceType.rook:
        return _getRookMoves(row, col, piece.color);
      case PieceType.knight:
        return _getKnightMoves(row, col, piece.color);
      case PieceType.bishop:
        return _getBishopMoves(row, col, piece.color);
      case PieceType.queen:
        return _getQueenMoves(row, col, piece.color);
      case PieceType.king:
        return _getKingMoves(row, col, piece.color);
    }
  }

  bool _isCheckmate(PieceColor color) {
    if (!_isInCheck(color)) return false;

    // Check if any piece can make a move that gets out of check
    for (int row = 0; row < 8; row++) {
      for (int col = 0; col < 8; col++) {
        ChessPiece? piece = board[row][col];
        if (piece != null && piece.color == color) {
          List<List<int>> moves = _getValidMoves(row, col);
          if (moves.isNotEmpty) {
            return false;
          }
        }
      }
    }

    return true;
  }

  void _onSquareTapped(int row, int col) async {
    if (isCheckmate) return;

    // If a piece is already selected
    if (selectedRow != null && selectedCol != null) {
      // Check if the tapped square is a valid move
      bool isValidMove = validMoves.any(
        (move) => move[0] == row && move[1] == col,
      );

      if (isValidMove) {
        // Check if this is a capture move
        ChessPiece? attacker = board[selectedRow!][selectedCol!];
        ChessPiece? defender = board[row][col];

        if (defender != null && attacker != null) {
          // Start battle!
          bool attackerWon = await _startBattle(attacker, defender);

          setState(() {
            if (attackerWon) {
              // Attacker wins - move to the square
              board[row][col] = attacker.copyWith(hasMoved: true);
              board[selectedRow!][selectedCol!] = null;
            } else {
              // Defender wins - attacker is removed
              board[selectedRow!][selectedCol!] = null;
            }

            // Switch turns
            currentTurn = currentTurn == PieceColor.white
                ? PieceColor.black
                : PieceColor.white;

            // Check for check/checkmate
            isCheck = _isInCheck(currentTurn);
            isCheckmate = _isCheckmate(currentTurn);

            if (isCheckmate) {
              PieceColor winner = currentTurn == PieceColor.white
                  ? PieceColor.black
                  : PieceColor.white;
              gameStatus =
                  'Checkmate! ${winner == PieceColor.white ? 'White' : 'Black'} wins!';
            } else if (isCheck) {
              gameStatus =
                  '${currentTurn == PieceColor.white ? 'White' : 'Black'} is in check!';
            } else {
              gameStatus = '';
            }

            selectedRow = null;
            selectedCol = null;
            validMoves = [];
          });
        } else {
          // Regular move (no capture)
          setState(() {
            board[row][col] = attacker?.copyWith(hasMoved: true);
            board[selectedRow!][selectedCol!] = null;

            // Switch turns
            currentTurn = currentTurn == PieceColor.white
                ? PieceColor.black
                : PieceColor.white;

            // Check for check/checkmate
            isCheck = _isInCheck(currentTurn);
            isCheckmate = _isCheckmate(currentTurn);

            if (isCheckmate) {
              PieceColor winner = currentTurn == PieceColor.white
                  ? PieceColor.black
                  : PieceColor.white;
              gameStatus =
                  'Checkmate! ${winner == PieceColor.white ? 'White' : 'Black'} wins!';
            } else if (isCheck) {
              gameStatus =
                  '${currentTurn == PieceColor.white ? 'White' : 'Black'} is in check!';
            } else {
              gameStatus = '';
            }

            selectedRow = null;
            selectedCol = null;
            validMoves = [];
          });
        }
      } else {
        // Select a different piece
        setState(() {
          ChessPiece? piece = board[row][col];
          if (piece != null && piece.color == currentTurn) {
            selectedRow = row;
            selectedCol = col;
            validMoves = _getValidMoves(row, col);
          } else {
            selectedRow = null;
            selectedCol = null;
            validMoves = [];
          }
        });
      }
    } else {
      // Select a piece
      setState(() {
        ChessPiece? piece = board[row][col];
        if (piece != null && piece.color == currentTurn) {
          selectedRow = row;
          selectedCol = col;
          validMoves = _getValidMoves(row, col);
        }
      });
    }
  }

  void _resetGame() {
    setState(() {
      board = List.generate(8, (_) => List.filled(8, null));
      _initializeBoard();
      currentTurn = PieceColor.white;
      selectedRow = null;
      selectedCol = null;
      validMoves = [];
      gameStatus = '';
      isCheck = false;
      isCheckmate = false;
    });
  }

  Future<bool> _startBattle(ChessPiece attacker, ChessPiece defender) async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return BattleDialog(attacker: attacker, defender: defender);
          },
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.brown.shade900,
              Colors.brown.shade700,
              Colors.brown.shade800,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header section
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '♚ Battle Chess ♚',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber,
                                  letterSpacing: 1.5,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black54,
                                      offset: Offset(2, 2),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Strategic Warfare on 64 Squares',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.amber,
                                  fontStyle: FontStyle.italic,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: _resetGame,
                          icon: const Icon(Icons.refresh, color: Colors.white),
                          label: const Text(
                            'New Game',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.brown.shade700,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            elevation: 5,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: currentTurn == PieceColor.white
                            ? Colors.white.withOpacity(0.9)
                            : Colors.grey.shade900.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.amber.shade700,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.amber.shade700.withOpacity(0.3),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.circle,
                            color: currentTurn == PieceColor.white
                                ? Colors.white
                                : Colors.black,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Current Turn: ${currentTurn == PieceColor.white ? 'White' : 'Black'}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: currentTurn == PieceColor.white
                                  ? Colors.black
                                  : Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (gameStatus.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 12.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isCheckmate
                                ? Colors.red.shade700
                                : Colors.orange.shade700,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    (isCheckmate ? Colors.red : Colors.orange)
                                        .withOpacity(0.4),
                                blurRadius: 8,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isCheckmate
                                    ? Icons.emoji_events
                                    : Icons.warning_amber,
                                color: Colors.white,
                                size: 24,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  gameStatus,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Chess board section
              Expanded(
                child: Row(
                  children: [
                    // Chess Board
                    Expanded(
                      flex: 3,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.6),
                                    blurRadius: 20,
                                    spreadRadius: 5,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Colors.brown.shade800,
                                        Colors.brown.shade700,
                                      ],
                                    ),
                                  ),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors.amber.shade900,
                                        width: 3,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.4),
                                          blurRadius: 8,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: GridView.builder(
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 8,
                                          ),
                                      itemCount: 64,
                                      itemBuilder: (context, index) {
                                        int row = index ~/ 8;
                                        int col = index % 8;
                                        bool isWhiteSquare =
                                            (row + col) % 2 == 0;
                                        bool isSelected =
                                            selectedRow == row &&
                                            selectedCol == col;
                                        bool isValidMove = validMoves.any(
                                          (move) =>
                                              move[0] == row && move[1] == col,
                                        );

                                        return GestureDetector(
                                          onTap: () =>
                                              _onSquareTapped(row, col),
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 200,
                                            ),
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                                colors: isSelected
                                                    ? [
                                                        Colors.amber.shade400,
                                                        Colors.yellow.shade600,
                                                      ]
                                                    : isValidMove
                                                    ? [
                                                        Colors.green.shade400,
                                                        Colors.green.shade600,
                                                      ]
                                                    : isWhiteSquare
                                                    ? [
                                                        Color(0xFFF0D9B5),
                                                        Color(0xFFE8D1AD),
                                                      ]
                                                    : [
                                                        Color(0xFFB58863),
                                                        Color(0xFFA87D5B),
                                                      ],
                                              ),
                                              border: Border.all(
                                                color: Colors.brown.shade900
                                                    .withOpacity(0.3),
                                                width: 0.5,
                                              ),
                                              boxShadow: isSelected
                                                  ? [
                                                      BoxShadow(
                                                        color: Colors.yellow
                                                            .withOpacity(0.6),
                                                        blurRadius: 8,
                                                        spreadRadius: 2,
                                                      ),
                                                    ]
                                                  : isValidMove
                                                  ? [
                                                      BoxShadow(
                                                        color: Colors.green
                                                            .withOpacity(0.4),
                                                        blurRadius: 6,
                                                        spreadRadius: 1,
                                                      ),
                                                    ]
                                                  : null,
                                            ),
                                            child: Stack(
                                              children: [
                                                // Valid move indicator (dot)
                                                if (isValidMove &&
                                                    board[row][col] == null)
                                                  Center(
                                                    child: Container(
                                                      width: 16,
                                                      height: 16,
                                                      decoration: BoxDecoration(
                                                        color: Colors
                                                            .green
                                                            .shade700
                                                            .withOpacity(0.6),
                                                        shape: BoxShape.circle,
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color: Colors
                                                                .green
                                                                .shade900
                                                                .withOpacity(
                                                                  0.4,
                                                                ),
                                                            blurRadius: 4,
                                                            spreadRadius: 1,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                // Valid capture indicator (ring)
                                                if (isValidMove &&
                                                    board[row][col] != null)
                                                  Center(
                                                    child: Container(
                                                      width: 50,
                                                      height: 50,
                                                      decoration: BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        border: Border.all(
                                                          color: Colors
                                                              .red
                                                              .shade600,
                                                          width: 4,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                // Chess piece
                                                if (board[row][col] != null)
                                                  Center(
                                                    child: AnimatedScale(
                                                      scale: isSelected
                                                          ? 1.1
                                                          : 1.0,
                                                      duration: const Duration(
                                                        milliseconds: 200,
                                                      ),
                                                      child: Text(
                                                        board[row][col]!.symbol,
                                                        style: TextStyle(
                                                          fontSize: 48,
                                                          color:
                                                              board[row][col]!
                                                                  .pieceColor,
                                                          shadows: [
                                                            Shadow(
                                                              color:
                                                                  board[row][col]!
                                                                          .color ==
                                                                      PieceColor
                                                                          .white
                                                                  ? Colors.black
                                                                        .withOpacity(
                                                                          0.5,
                                                                        )
                                                                  : Colors.white
                                                                        .withOpacity(
                                                                          0.3,
                                                                        ),
                                                              offset:
                                                                  const Offset(
                                                                    2,
                                                                    2,
                                                                  ),
                                                              blurRadius: 4,
                                                            ),
                                                            Shadow(
                                                              color:
                                                                  board[row][col]!
                                                                          .color ==
                                                                      PieceColor
                                                                          .white
                                                                  ? Colors.black
                                                                        .withOpacity(
                                                                          0.3,
                                                                        )
                                                                  : Colors.white
                                                                        .withOpacity(
                                                                          0.2,
                                                                        ),
                                                              offset:
                                                                  const Offset(
                                                                    -1,
                                                                    -1,
                                                                  ),
                                                              blurRadius: 2,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Tutorial Panel on the Right
                    Expanded(
                      flex: 2,
                      child: Container(
                        margin: const EdgeInsets.only(
                          right: 16,
                          top: 16,
                          bottom: 16,
                        ),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.brown.shade800.withOpacity(0.9),
                              Colors.brown.shade900.withOpacity(0.9),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.amber.shade900,
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.5),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'How to Play',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _buildTutorialSection(
                                'Chess Basics',
                                'This is traditional chess with all standard rules. Move pieces according to their patterns - pawns forward, knights in L-shapes, bishops diagonally, rooks straight, queens anywhere, and kings one square at a time.',
                              ),
                              const SizedBox(height: 12),
                              _buildTutorialSection(
                                'Battle System',
                                'When you attempt to capture an opponent\'s piece, a turn-based battle begins! Both pieces have HP, Attack, and Defense stats based on their type.',
                              ),
                              const SizedBox(height: 12),
                              _buildTutorialSection(
                                'Combat',
                                'Take turns choosing ATTACK or DEFEND. Attack deals damage based on your ATK minus enemy DEF. Defend doubles your defense for the next attack. Winner takes the square!',
                              ),
                              const SizedBox(height: 12),
                              _buildTutorialSection(
                                'Victory',
                                'Checkmate the enemy king to win the game! The battle system adds strategy - sometimes a weaker piece can win through smart combat choices.',
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.amber.shade800,
                                    width: 1,
                                  ),
                                ),
                                child: const Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Quick Tips:',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.amber,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      '• Green squares = valid moves\n• Yellow highlight = selected piece\n• Red ring = capturable enemy\n• Queens are strongest in battle\n• Defend when low on HP',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.white70,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTutorialSection(String title, String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.amber,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          description,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
