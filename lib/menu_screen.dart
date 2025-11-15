import 'package:flutter/material.dart';
import 'package:flutter_memorygame/models.dart';
import 'game_screen.dart';
class MenuScreen extends StatelessWidget {
  final Map<Difficulty, GameConfig> configs = {
    Difficulty.easy: GameConfig(
      gridSize: 3,
      pairs: 4,
      name: 'Easy',
      color: Colors.green,
      icon: Icons.sentiment_satisfied,
    ),
    Difficulty.medium: GameConfig(
      gridSize: 4,
      pairs: 8,
      name: 'Medium',
      color: Colors.orange,
      icon: Icons.sentiment_dissatisfied,
    ),
    Difficulty.hard: GameConfig(
      gridSize: 5,
      pairs: 12,
      name: 'Hard',
      color: Colors.red,
      icon: Icons.sentiment_very_dissatisfied,
    ),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF16213E), Color(0xFF0F3460), Color(0xFF533483)],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                margin: EdgeInsets.only(bottom: 60),
                child: Column(
                  children: [
                    Text('🧠', style: TextStyle(fontSize: 80)),
                    SizedBox(height: 20),
                    Text(
                      'Memory Master',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Test your memory skills !',
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  children: Difficulty.values.map((difficulty) {
                    final config = configs[difficulty]!;
                    return Container(
                      margin: EdgeInsets.only(bottom: 20),
                      width: double.infinity,
                      child: _buildDifficultyButton(
                        context,
                        difficulty,
                        config,
                      ),
                    );
                  }).toList(),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  'Choose your difficulty level',
                  style: TextStyle(color: Colors.white, fontSize: 20),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDifficultyButton(
    BuildContext context,
    Difficulty difficulty,
    GameConfig config,
  ) {
    String description = '';
    switch (difficulty) {
      case Difficulty.easy:
        description = '3x3 grid with 4 pairs';
        break;
      case Difficulty.medium:
        description = '4x4 grid with 8 pairs';
        '4x4 grid with 8 pairs';
        break;
      case Difficulty.hard:
        description = '5x5 grid with 12 pairs';
        break;
    }

    return ElevatedButton(
      onPressed: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => GameScreen(config: config, difficulty: difficulty)));
      },
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.all(20),
        backgroundColor: config.color.withOpacity(0.2),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(color: config.color,width: 2),
        ),
        elevation: 0,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(config.icon, size: 30),
          SizedBox(width: 30),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                config.name,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              Text(description, style: TextStyle(fontSize: 14)),
            ],
          ),
          SizedBox(width: 40,),
          Icon(Icons.arrow_forward_ios_outlined)
        ],
      ),
    );
  }
}
