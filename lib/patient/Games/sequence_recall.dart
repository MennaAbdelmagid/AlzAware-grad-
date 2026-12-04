import 'package:flutter/material.dart';
import 'package:grad3/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

class SequenceRecall extends StatefulWidget {
  @override
  _SequenceRecallState createState() => _SequenceRecallState();
}

class _SequenceRecallState extends State<SequenceRecall> {
  List<int> sequence = [];
  List<int> userInput = [];
  int score = 0;
  int? activeIndex; // To highlight the button during playback
  bool isPlaying = false; // To disable buttons during playback

  @override
  void initState() {
    super.initState();
    _loadScore();
    _startNextLevel();
  }

  void _loadScore() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      score = prefs.getInt('sequence_recall_score') ?? 0;
    });
  }

  void _saveScore() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('sequence_recall_score', score);
  }

  void _startNextLevel() {
    setState(() {
      sequence.add(Random().nextInt(9) + 1);
      userInput = [];
    });
    _playSequence();
  }

  Future<void> _playSequence() async {
    setState(() => isPlaying = true);
    await Future.delayed(Duration(milliseconds: 500));

    for (int step in sequence) {
      if (!mounted) return;
      setState(() => activeIndex = step);
      await Future.delayed(Duration(milliseconds: 600));
      setState(() => activeIndex = null);
      await Future.delayed(Duration(milliseconds: 200));
    }

    if (mounted) setState(() => isPlaying = false);
  }

  void _checkInput(int number) {
    if (isPlaying) return;

    setState(() {
      userInput.add(number);
      int currentStep = userInput.length - 1;

      // Check if the tap matches the specific index in the sequence
      if (userInput[currentStep] == sequence[currentStep]) {
        // Correct so far! Did they finish the whole sequence?
        if (userInput.length == sequence.length) {
          score += 10;
          _saveScore();
          _startNextLevel();
        }
      } else {
        // WRONG INPUT - Game Over
        _showGameOver();
      }
    });
  }

  void _showGameOver() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('Game Over'),
        content: Text('Wrong sequence! Your final score was $score'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                sequence = [];
                score = 0;
                _startNextLevel();
              });
            },
            child: Text('Restart'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sequence Recall'),
        backgroundColor: kTextPrimary,
      ),
      body: Column(
        children: [
          SizedBox(height: 30),
          Text('Score: $score', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          SizedBox(height: 10),
          Text(
            isPlaying ? 'Watch the pattern...' : 'Your turn: ${userInput.length}/${sequence.length}',
            style: TextStyle(
              fontSize: 18,
              color: isPlaying ? kAccent : kTextSecondary,
            ),
          ),
          SizedBox(height: 20),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(30),
              itemCount: 9,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 15,
                crossAxisSpacing: 15,
              ),
              itemBuilder: (context, index) {
                int buttonNumber = index + 1;
                bool isActive = activeIndex == buttonNumber;

                return GestureDetector(
                  onTapDown: (_) => _checkInput(buttonNumber),
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: isActive ? kAccent : kSecondary,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: isActive
                          ? [BoxShadow(color: kAccent.withOpacity(0.65), blurRadius: 20)]
                          : [BoxShadow(color: Colors.black12, blurRadius: 4)],
                    ),
                    child: Center(
                      child: Text(
                        '$buttonNumber',
                        style: TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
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