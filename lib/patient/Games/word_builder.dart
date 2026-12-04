import 'package:flutter/material.dart';
import 'package:grad3/constants.dart';
import 'package:english_words/english_words.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

class WordBuilder extends StatefulWidget {
  const WordBuilder({Key? key}) : super(key: key);
  @override
  _WordBuilderState createState() => _WordBuilderState();
}

class _WordBuilderState extends State<WordBuilder> {
  late String target;
  String userInput = '';
  int score = 0;
  final Random _random = Random();
  bool isRoundComplete = false;
  String? revealedAnswer;
  
  // List of maps to track the letter and whether it's been "tapped"
  List<Map<String, dynamic>> letterButtons = [];

  @override
  void initState() {
    super.initState();
    _loadScore();
    _startNewLevel();
  }

  void _loadScore() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      score = prefs.getInt('word_builder_score') ?? 0;
    });
  }

  void _saveScore() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('word_builder_score', score);
  }

  void _startNewLevel() {
    target = _generateRandomWord();
    userInput = '';
    isRoundComplete = false;
    revealedAnswer = null;
    
    // Create button objects: { 'char': 'F', 'used': false }
    List<String> chars = target.split('')..shuffle();
    letterButtons = chars.map((c) => {'char': c, 'used': false}).toList();
    
    setState(() {});
  }

  String _generateRandomWord() {
    // Keep words playable: alphabetic only, 4-8 letters.
    while (true) {
      final pair = WordPair.random();
      final candidate =
          (_random.nextBool() ? pair.first : pair.second).toUpperCase();

      if (RegExp(r'^[A-Z]{4,8}$').hasMatch(candidate)) {
        return candidate;
      }
    }
  }

  void _onLetterTap(int index) {
    if (isRoundComplete) return;
    if (letterButtons[index]['used']) return;

    setState(() {
      userInput += letterButtons[index]['char'];
      letterButtons[index]['used'] = true;

      // Check if word is complete
      if (userInput.length == target.length) {
        if (userInput == target) {
          score += 10;
          _saveScore();
          _showFeedback(true);
        } else {
          _showFeedback(false);
        }
      }
    });
  }

  void _resetInput() {
    if (isRoundComplete) return;
    setState(() {
      userInput = '';
      for (var btn in letterButtons) {
        btn['used'] = false;
      }
    });
  }

  void _showFeedback(bool success) {
    setState(() {
      isRoundComplete = true;
      revealedAnswer = success ? null : target;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? "Correct! +10" : "Wrong! Correct word shown."),
        backgroundColor: success ? kTextSecondary : Colors.red,
        duration: const Duration(milliseconds: 800),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Word Builder'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text('Score: $score', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Spacer(),
            
            // Display User Input with underscores for remaining letters
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(target.length, (index) {
                bool hasLetter = index < userInput.length;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  width: 35,
                  decoration: BoxDecoration(
                    border:
                        Border(bottom: BorderSide(width: 2, color: kAccent)),
                  ),
                  child: Text(
                    hasLetter ? userInput[index] : '',
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                );
              }),
            ),
            if (revealedAnswer != null) ...[
              const SizedBox(height: 12),
              Text(
                'Correct word: $revealedAnswer',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: kTextSecondary,
                ),
              ),
            ],
            
            const SizedBox(height: 50),
            
            // Shuffled Letter Grid
            Wrap(
              spacing: 15,
              runSpacing: 15,
              alignment: WrapAlignment.center,
              children: List.generate(letterButtons.length, (index) {
                bool isUsed = letterButtons[index]['used'];
                return ElevatedButton(
                  onPressed: isUsed ? null : () => _onLetterTap(index),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(20),
                    backgroundColor: isUsed ? kSecondary : kSecondary.withOpacity(0.55),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(
                    letterButtons[index]['char'],
                    style: TextStyle(
                      fontSize: 24,
                      color: isUsed ? Colors.transparent : kTextPrimary,
                    ),
                  ),
                );
              }),
            ),
            
            const Spacer(),
            
            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton.icon(
                  onPressed: _resetInput,
                  icon: Icon(Icons.refresh, color: kTextSecondary),
                  label: Text('Reset', style: TextStyle(color: kTextSecondary)),
                ),
                ElevatedButton(
                  onPressed: _startNewLevel,
                  child: Text(isRoundComplete ? 'Next Word' : 'Skip Word'),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}