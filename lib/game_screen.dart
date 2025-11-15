import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_memorygame/models.dart';

class GameScreen extends StatefulWidget {
  final Difficulty difficulty;
  final GameConfig config;
  const GameScreen({super.key, required this.config, required this.difficulty});
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  List<GameCard> cards = [];
  List<int> flippedCards = [];
  int moves = 0;
  int matches = 0;
  bool canFlip = true;
  bool gameStarted = false;
  DateTime? gameStartTime;
  late AnimationController _flipController;
  late AnimationController _matchController;
  late AnimationController _wrongController;
  final List<String> symbols = [
    // Mind & Science
    '🧠', '💡', '🔬', '🔭', '⚗️', '📚', '🧪', '🧮',

    // Space & Tech
    '🚀', '🛸', '🌌', '🪐', '👾', '💻', '📱', '🛰️',

    // Animals
    '🐍', '🐱', '🐶', '🐸', '🦋', '🐢', '🐙', '🦊',

    // Nature
    '🌈', '🌙', '☀️', '🌻', '🌊', '🌳', '🌋', '🍀',

    // Food
    '🍎', '🍉', '🍓', '🍌', '🍕', '🍩', '🍔', '🥕',

    // Fun & Magic
    '🎩', '🎲', '🎮', '🪄', '🎯', '🎨', '🎵', '🎁',

    // Emotions & Faces
    '😀', '😎', '🥳', '🤖', '👻', '😺', '😇', '🤩',

    // Symbols & Energy
    '⚡', '🔥', '💎', '🔑', '❤️', '⭐', '🪙', '☯️',
  ];

  @override
  void initState() {
    _initControllers();
    _initGame();
    super.initState();
  }

  void _initControllers() {
    _flipController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
    );
    _matchController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 400),
    );
    _wrongController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 100),
    );
  }

  @override
  void dispose() {
    _wrongController.dispose();
    _flipController.dispose();
    _matchController.dispose();
    super.dispose();
  }

  void _initGame() {
    setState(() {
      cards.clear();
      flippedCards.clear();
      moves = 0;
      matches = 0;
      canFlip = true;
      gameStarted = false;
      gameStartTime = null;
      List<String> gamesymbols = symbols.take(widget.config.pairs).toList();
      List<String> cardpairs = [...gamesymbols, ...gamesymbols];
      int totalCards = widget.config.gridSize * widget.config.gridSize;
      while (cardpairs.length < totalCards) {
        cardpairs.add('⭐');
      }
      cardpairs.shuffle(Random());
      for (int i = 0; i < totalCards; i++) {
        cards.add(GameCard(id: i, symbol: cardpairs[i]));
      }
    });
  }

  void _flipCard(int index) {
    if (!canFlip ||
        cards[index].isFlipped ||
        cards[index].isMatched ||
        cards[index].isAnimating ||
        flippedCards.length >= 2) {
      return;
    }
    if (!gameStarted) {
      gameStarted = true;
      gameStartTime = DateTime.now();
    }
    setState(() {
      cards[index].isFlipped = true;
      cards[index].isAnimating = true;
      _flipController.forward().then((_) {
        _flipController.reset();
        cards[index].isAnimating = false;
      });
    });

    flippedCards.add(index);

    if (flippedCards.length == 2) {
      moves++;
      _checkForMatch();
    }
  }

  void _checkForMatch() {
    canFlip = false;
    Future.delayed(Duration(milliseconds: 600), () {
      if (!mounted) {
        return;
      }
      int firstIndex = flippedCards[0];
      int secondIndex = flippedCards[1];

      if (cards[firstIndex].symbol == cards[secondIndex].symbol) {
        // Match found
        setState(() {
          cards[firstIndex].isMatched = true;
          cards[secondIndex].isMatched = true;
          matches++;
        });
        _matchController.forward().then((_) {
          _matchController.reset();
          if (matches == widget.config.pairs) {
            // Game Over
            _showWinDialog();
          }
          flippedCards.clear();
          canFlip = true;
        });
      } else {
        // No match - flip cards back
        _wrongController.forward().then((_) {
          _wrongController.reset();
          setState(() {
            cards[firstIndex].isFlipped = false;
            cards[secondIndex].isFlipped = false;
          });
          flippedCards.clear();
          canFlip = true;
        });
      }
    });
  }

  String getGameTime() {
    if (gameStartTime == null) return '00:00';
    Duration duration = DateTime.now().difference(gameStartTime!);
    int minutes = duration.inMinutes;
    int seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _showWinDialog() {
    final String gameTime = getGameTime();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: 20),
          child: SingleChildScrollView(
            child: Container(
              constraints: BoxConstraints(maxWidth: 400),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.all(25),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Celebration Icon
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 15,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.celebration,
                        size: 35,
                        color: Color(0xFF667eea),
                      ),
                    ),
                    SizedBox(height: 15),

                    // Title
                    Text(
                      'Victory!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    SizedBox(height: 8),

                    // Subtitle
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        'You mastered the memory challenge!',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(height: 25),

                    // Stats Container
                    Container(
                      padding: EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                        ),
                      ),
                      child: Column(
                        children: [
                          _buildModernStatRow(
                            'Difficulty',
                            widget.config.name,
                            widget.config.color,
                            Icons.flag,
                          ),
                          SizedBox(height: 12),
                          _buildModernStatRow(
                            'Time',
                            gameTime,
                            Colors.cyan,
                            Icons.timer,
                          ),
                          SizedBox(height: 12),
                          _buildModernStatRow(
                            'Moves',
                            moves.toString(),
                            Colors.orange,
                            Icons.touch_app,
                          ),
                          SizedBox(height: 12),
                          _buildModernStatRow(
                            'Matches',
                            '$matches/${widget.config.pairs}',
                            Colors.green,
                            Icons.check_circle,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 25),

                    // Buttons
                    Column(
                      children: [
                        Row(
                          children: [
                            // Menu Button
                            Expanded(
                              child: Container(
                                height: 50,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.3),
                                  ),
                                ),
                                child: TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                    Navigator.of(context).pop();
                                  },
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.white,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.home, size: 18),
                                      SizedBox(width: 6),
                                      Text(
                                        'Menu',
                                        style: TextStyle(fontSize: 14),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 12),

                            // Play Again Button
                            Expanded(
                              child: Container(
                                height: 50,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [Colors.white, Colors.white70],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 10,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                    _initGame();
                                  },
                                  style: TextButton.styleFrom(
                                    foregroundColor: Color(0xFF667eea),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.refresh, size: 18),
                                      SizedBox(width: 6),
                                      Text(
                                        'Play Again',
                                        style: TextStyle(fontSize: 14),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        // Signature
                        SizedBox(height: 15),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Crafted by Aniour Ilyas ✨',
                            style: TextStyle(
                              color: Colors.white60,
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              letterSpacing: 1.1,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildModernStatRow(
    String label,
    String value,
    Color color,
    IconData icon,
  ) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, Color color, Icon icon) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.2), color.withOpacity(0.1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: icon,
          ),
          SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF334155)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                padding: EdgeInsets.all(20),
                child: Row(
                  children: [
                    // Back Button
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                        ),
                      ),
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(width: 15),

                    // Title
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Memory Game',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            '${widget.config.name} Mode',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Restart Button
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFF667eea).withOpacity(0.3),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: IconButton(
                        onPressed: _initGame,
                        icon: Icon(Icons.refresh_rounded, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),

              // Stats Cards
              Container(
                margin: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatCard(
                      'Time',
                      getGameTime(),
                      Colors.cyan,
                      Icon(Icons.timer_rounded, color: Colors.cyan),
                    ),
                    _buildStatCard(
                      'Moves',
                      moves.toString(),
                      Colors.orange,
                      Icon(Icons.touch_app_rounded, color: Colors.orange),
                    ),
                    _buildStatCard(
                      'Matches',
                      '$matches/${widget.config.pairs}',
                      Colors.green,
                      Icon(Icons.check_circle_rounded, color: Colors.green),
                    ),
                  ],
                ),
              ),

              // Game Grid
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: widget.config.gridSize,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: cards.length,
                    itemBuilder: (context, index) {
                      return AnimatedContainer(
                        duration: Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors:
                                cards[index].isFlipped || cards[index].isMatched
                                ? [Colors.white, Colors.white70]
                                : [
                                    Colors.white.withOpacity(0.15),
                                    Colors.white.withOpacity(0.05),
                                  ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            if (cards[index].isFlipped ||
                                cards[index].isMatched)
                              BoxShadow(
                                color: Colors.white.withOpacity(0.3),
                                blurRadius: 15,
                                spreadRadius: 2,
                              )
                            else
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 10,
                                spreadRadius: 1,
                              ),
                          ],
                          border: Border.all(
                            color: cards[index].isMatched
                                ? Colors.green.withOpacity(0.8)
                                : cards[index].isFlipped
                                ? Colors.white.withOpacity(0.8)
                                : Colors.white.withOpacity(0.1),
                            width: cards[index].isMatched ? 3 : 2,
                          ),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => _flipCard(index),
                            borderRadius: BorderRadius.circular(16),
                            child: AnimatedSwitcher(
                              duration: Duration(milliseconds: 300),
                              child:
                                  cards[index].isFlipped ||
                                      cards[index].isMatched
                                  ? Center(
                                      child: Text(
                                        cards[index].symbol,
                                        style: TextStyle(
                                          fontSize: widget.config.gridSize <= 4
                                              ? 32
                                              : 24,
                                          shadows: [
                                            Shadow(
                                              color: Colors.black.withOpacity(
                                                0.2,
                                              ),
                                              blurRadius: 5,
                                              offset: Offset(1, 1),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                  : Center(
                                      child: Container(
                                        width: 20,
                                        height: 20,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.3),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Footer with Signature
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                child: Text(
                  'Designed with ❤️ by Aniour Ilyas',
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    letterSpacing: 1.1,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
