import 'package:flutter/material.dart';
import 'game_page.dart';

class LevelsPage extends StatelessWidget {
  const LevelsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    
    return Scaffold(
      backgroundColor: Colors.lightGreen[100],
      appBar: AppBar(
        toolbarHeight: 80,
        title: Text(
          'PokerPlays',
          style: TextStyle(
            fontSize: screenWidth * 0.035,
            fontWeight: FontWeight.bold,
            fontStyle: FontStyle.italic,
            color: Colors.green[800],
            letterSpacing: 2,
          ),
        ),
        backgroundColor: Colors.lightGreen[300],
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.02,
            vertical: screenWidth * 0.01,
          ),
          child: Column(
            children: [
              SizedBox(height: screenHeight * 0.015),
              Text(
                'Choose Your Challenge',
                style: TextStyle(
                  fontSize: screenWidth * 0.035,
                  fontWeight: FontWeight.bold,
                  color: Colors.green[800],
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: screenHeight * 0.015),
              Text(
                'Keep a straight face while watching the videos. The JOKER is watching!',
                style: TextStyle(
                  fontSize: screenWidth * 0.018,
                  color: Colors.green[600],
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: screenHeight * 0.015),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: screenWidth * 0.02,
                mainAxisSpacing: screenHeight * 0.008,
                childAspectRatio: 3.0,
                children: [
                  for (int i = 1; i <= 4; i++)
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final buttonSize = constraints.maxWidth;
                        return FilledButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => GamePage(level: i))),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.green[800],
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(buttonSize * 0.08),
                            ),
                            padding: EdgeInsets.all(buttonSize * 0.05),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.play_circle_outline,
                                size: buttonSize * 0.08,
                                color: Colors.white,
                              ),
                              SizedBox(height: buttonSize * 0.01),
                              Text(
                                'Level $i',
                                style: TextStyle(
                                  fontSize: buttonSize * 0.04,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                _getLevelDescription(i),
                                style: TextStyle(
                                  fontSize: buttonSize * 0.025,
                                  color: Colors.white70,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getLevelDescription(int level) {
    switch (level) {
      case 1:
        return 'Beginner';
      case 2:
        return 'Easy';
      case 3:
        return 'Medium';
      case 4:
        return 'Hard';
      default:
        return 'Level';
    }
  }
}