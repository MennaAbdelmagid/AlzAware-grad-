import 'package:flutter/material.dart';
import 'package:grad3/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

class SimonSays extends StatefulWidget {
  @override
  _SimonSaysState createState() => _SimonSaysState();
}

class _SimonSaysState extends State<SimonSays> {
  List<Color> colors = [Colors.red, Colors.green, Colors.blue, Colors.yellow];
  List<int> sequence = [];
  List<int> userInput = [];
  int score = 0;
  int? highlightedIndex; // Which button is currently "lit up"
  bool isPlayingSequence = false;

  @override
  void initState() {
    super.initState();
    _loadScore();
    _startNewGame();
  }

  void _loadScore() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      score = prefs.getInt('simon_says_score') ?? 0;
    });
  }

  void _saveScore() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('simon_says_score', score);
  }

  void _startNewGame() {
    sequence = [];
    score = 0;
    _nextRound();
  }

  void _nextRound() {
    userInput = [];
    sequence.add(Random().nextInt(4));
    _animateSequence();
  }

  // Plays the sequence visually for the user
  Future<void> _animateSequence() async {
    setState(() => isPlayingSequence = true);
    await Future.delayed(Duration(milliseconds: 600));

    for (int index in sequence) {
      if (!mounted) return;
      setState(() => highlightedIndex = index);
      await Future.delayed(Duration(milliseconds: 500));
      setState(() => highlightedIndex = null);
      await Future.delayed(Duration(milliseconds: 200));
    }

    if (mounted) setState(() => isPlayingSequence = false);
  }

  void _handleTap(int index) {
    if (isPlayingSequence) return;

    setState(() {
      userInput.add(index);

      // Check the most recent tap against the sequence
      if (userInput[userInput.length - 1] != sequence[userInput.length - 1]) {
        _gameOver();
        return;
      }

      // If they finished the whole sequence correctly
      if (userInput.length == sequence.length) {
        score += 10;
        _saveScore();
        _nextRound();
      }
    });
  }

  void _gameOver() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('Game Over!'),
        content: Text('You tapped the wrong color. Score: $score'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _startNewGame());
            },
            child: Text('Try Again'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Simon Says'), centerTitle: true),
      body: Column(
        children: [
          SizedBox(height: 40),
          Text('Score: $score', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          SizedBox(height: 10),
          Text(
            isPlayingSequence ? 'WATCH...' : 'YOUR TURN!',
            style: TextStyle(
              fontSize: 20, 
              color:
                  isPlayingSequence ? kTextPrimary : kTextSecondary,
              fontWeight: FontWeight.bold
            ),
          ),
          SizedBox(height: 40),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(30),
              physics: NeverScrollableScrollPhysics(),
              itemCount: 4,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 20,
                crossAxisSpacing: 20,
              ),
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTapDown: (_) => _handleTap(index),
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 150),
                    decoration: BoxDecoration(
                      color: colors[index].withOpacity(highlightedIndex == index ? 1.0 : 0.3),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: highlightedIndex == index
                          ? [BoxShadow(color: colors[index], blurRadius: 20, spreadRadius: 5)]
                          : [],
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}