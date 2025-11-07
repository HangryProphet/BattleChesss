import 'package:flutter/material.dart';
import 'main.dart';

class BattleDialog extends StatefulWidget {
  final ChessPiece attacker;
  final ChessPiece defender;

  const BattleDialog({
    super.key,
    required this.attacker,
    required this.defender,
  });

  @override
  State<BattleDialog> createState() => _BattleDialogState();
}

class _BattleDialogState extends State<BattleDialog> {
  late ChessPiece fighter1;
  late ChessPiece fighter2;
  bool isPlayer1Turn = true;
  String battleLog = '';
  bool isDefending = false;

  @override
  void initState() {
    super.initState();
    fighter1 = widget.attacker.copyWith();
    fighter2 = widget.defender.copyWith();
    battleLog =
        'Battle started!\n${_getPieceName(fighter1)} vs ${_getPieceName(fighter2)}';
  }

  String _getPieceName(ChessPiece piece) {
    String colorName = piece.color == PieceColor.white ? 'White' : 'Black';
    String typeName =
        piece.type.name[0].toUpperCase() + piece.type.name.substring(1);
    return '$colorName $typeName';
  }

  void _attack() {
    setState(() {
      ChessPiece attacker = isPlayer1Turn ? fighter1 : fighter2;
      ChessPiece defender = isPlayer1Turn ? fighter2 : fighter1;

      int damage =
          (attacker.attack -
                  (isDefending ? defender.defense : defender.defense ~/ 2))
              .clamp(5, 100);

      if (isPlayer1Turn) {
        fighter2 = fighter2.copyWith(
          currentHp: (fighter2.currentHp - damage).clamp(0, fighter2.maxHp),
        );
      } else {
        fighter1 = fighter1.copyWith(
          currentHp: (fighter1.currentHp - damage).clamp(0, fighter1.maxHp),
        );
      }

      battleLog += '\n${_getPieceName(attacker)} attacks for $damage damage!';

      if (fighter1.currentHp <= 0 || fighter2.currentHp <= 0) {
        _endBattle();
        return;
      }

      isDefending = false;
      isPlayer1Turn = !isPlayer1Turn;
    });
  }

  void _defend() {
    setState(() {
      ChessPiece defender = isPlayer1Turn ? fighter1 : fighter2;
      battleLog += '\n${_getPieceName(defender)} defends!';
      isDefending = true;
      isPlayer1Turn = !isPlayer1Turn;
    });
  }

  void _endBattle() {
    bool attackerWon = fighter1.currentHp > 0;
    battleLog +=
        '\n\n${attackerWon ? _getPieceName(fighter1) : _getPieceName(fighter2)} wins!';

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.of(context).pop(attackerWon);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    bool battleEnded = fighter1.currentHp <= 0 || fighter2.currentHp <= 0;
    ChessPiece currentFighter = isPlayer1Turn ? fighter1 : fighter2;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.brown.shade800,
              Colors.brown.shade700,
              Colors.brown.shade900,
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.amber.shade900, width: 4),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.8),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title
                const Text(
                  '⚔️ BATTLE! ⚔️',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Colors.black,
                        offset: Offset(2, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),

                // Fighter 1 (Attacker)
                _buildFighterCard(fighter1, 'Attacker', true),

                const SizedBox(height: 8),

                const Text(
                  'VS',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber,
                  ),
                ),

                const SizedBox(height: 8),

                // Fighter 2 (Defender)
                _buildFighterCard(fighter2, 'Defender', false),

                const SizedBox(height: 15),

                // Battle Log
                Container(
                  height: 80,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.amber.shade700),
                  ),
                  child: SingleChildScrollView(
                    reverse: true,
                    child: Text(
                      battleLog,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // Action Buttons
                if (!battleEnded) ...[
                  Text(
                    '${_getPieceName(currentFighter)}\'s Turn',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: ElevatedButton.icon(
                            onPressed: _attack,
                            icon: const Icon(Icons.flash_on, size: 18),
                            label: const Text('ATTACK'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red.shade700,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              textStyle: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: ElevatedButton.icon(
                            onPressed: _defend,
                            icon: const Icon(Icons.shield, size: 18),
                            label: const Text('DEFEND'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade700,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              textStyle: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  const Text(
                    'Battle Ended!',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFighterCard(ChessPiece piece, String role, bool isAttacker) {
    double hpPercentage = piece.currentHp / piece.maxHp;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: piece.color == PieceColor.white
            ? Colors.white.withOpacity(0.2)
            : Colors.grey.shade900.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isPlayer1Turn == isAttacker
              ? Colors.yellow
              : Colors.white.withOpacity(0.3),
          width: isPlayer1Turn == isAttacker ? 3 : 1,
        ),
      ),
      child: Row(
        children: [
          // Piece Icon
          Text(
            piece.symbol,
            style: TextStyle(
              fontSize: 40,
              color: piece.pieceColor,
              shadows: [
                Shadow(
                  color: piece.color == PieceColor.white
                      ? Colors.black.withOpacity(0.5)
                      : Colors.white.withOpacity(0.3),
                  offset: const Offset(2, 2),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Stats
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getPieceName(piece),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                // HP Bar
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'HP: ${piece.currentHp}/${piece.maxHp}',
                      style: const TextStyle(fontSize: 11, color: Colors.white),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade800,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: hpPercentage,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: hpPercentage > 0.5
                                  ? [Colors.green, Colors.lightGreen]
                                  : hpPercentage > 0.25
                                  ? [Colors.orange, Colors.yellow]
                                  : [Colors.red, Colors.redAccent],
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      'ATK: ${piece.attack}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'DEF: ${piece.defense}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.blueAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
