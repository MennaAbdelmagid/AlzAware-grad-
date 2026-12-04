import 'package:flutter/material.dart';
import 'package:grad3/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

class NumberMemory extends StatefulWidget {
  @override
  _NumberMemoryState createState() => _NumberMemoryState();
}

class _NumberMemoryState extends State<NumberMemory> {
  final TextEditingController _inputController = TextEditingController();
  String number = '';
  int score = 0;
  int currentDigits = 3;
  int correctAnswersAtCurrentLevel = 0;
  static const int _minDigits = 3;
  static const int _maxDigits = 7;
  bool showNumber = true;

  @override
  void initState() {
    super.initState();
    _loadScore();
    _generateNumber();
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _loadScore() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      score = prefs.getInt('number_memory_score') ?? 0;
      // Keep starting difficulty stable; progression happens gradually during play.
      currentDigits = _minDigits;
      correctAnswersAtCurrentLevel = 0;
    });
  }

  void _saveScore() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('number_memory_score', score);
  }

  void _generateNumber() {
    number = '';
    for (int i = 0; i < currentDigits; i++) {
      number += Random().nextInt(10).toString();
    }

    _inputController.clear();
    setState(() {
      showNumber = true;
    });

    // Display time scales with number length
    int displayTime = max(2, (currentDigits * 0.8).toInt());

    Future.delayed(Duration(seconds: displayTime), () {
      if (!mounted) return;
      setState(() {
        showNumber = false;
      });
    });
  }

  void _submit() {
    if (showNumber) return;

    if (_inputController.text == number) {
      setState(() {
        score += 10;
        correctAnswersAtCurrentLevel++;
        // Increase slowly: require 2 correct answers before adding 1 digit.
        if (correctAnswersAtCurrentLevel >= 2 && currentDigits < _maxDigits) {
          currentDigits++;
          correctAnswersAtCurrentLevel = 0;
        }
      });
      _saveScore();
      _showFeedback(true);
    } else {
      setState(() {
        correctAnswersAtCurrentLevel = 0;
        if (currentDigits > _minDigits) currentDigits--;
      });
      _showFeedback(false);
    }
  }

  void _showFeedback(bool isCorrect) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isCorrect 
            ? 'Correct! Keep going: $currentDigits digits.' 
            : 'Wrong! Dropping to $currentDigits digits. The number was $number'),
        backgroundColor: isCorrect ? kTextSecondary : Colors.red,
        duration: Duration(seconds: 2),
      ),
    );
    _generateNumber();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Number Memory Challenge')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              // Ensures the column can scroll but takes full height if possible
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start, // Avoid 'center' squishing
                  children: [
                    const SizedBox(height: 20),
                    Text('Score: $score', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    Text(
                      'Difficulty: $currentDigits Digits',
                      style: TextStyle(color: kTextSecondary.withOpacity(0.95)),
                    ),
                    const SizedBox(height: 40),
                    
                    Container(
                      padding: EdgeInsets.all(20),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color:
                            showNumber ? kAccent.withOpacity(0.12) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: showNumber ? kAccent : kSecondary,
                        ),
                      ),
                      // Use Wrap to handle long numbers without overflowing horizontally
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          Text(
                            showNumber ? number : '????',
                            style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, letterSpacing: 4),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                    
                    TextField(
                      controller: _inputController,
                      enabled: !showNumber,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        labelText: 'What was the number?',
                        border: OutlineInputBorder(),
                        filled: showNumber,
                        fillColor: kSecondary,
                      ),
                      onSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 24),
                    
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: showNumber ? null : _submit,
                        child: Text('SUBMIT'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kAccent,
                          foregroundColor: Colors.white
                        ),
                      ),
                    ),
                    // Large padding at bottom so keyboard doesn't hide the submit button
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          );
        }
      ),
    );
  }
}