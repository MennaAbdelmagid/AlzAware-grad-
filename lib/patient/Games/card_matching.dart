import 'package:flutter/material.dart';
import 'package:grad3/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

class CardMatching extends StatefulWidget {
  @override
  _CardMatchingState createState() => _CardMatchingState();
}

class _CardMatchingState extends State<CardMatching> {
  // List of emojis - doubled for pairs
  List<String> cards = ['🍎', '🍌', '🍇', '🍊', '🍎', '🍌', '🍇', '🍊'];
  List<bool> revealed = [];
  int score = 0;
  int? firstIndex;
  bool _isProcessing = false; // Prevents clicking during the 1-second delay

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    cards.shuffle(Random());
    revealed = List.filled(cards.length, false);
    firstIndex = null;
    _isProcessing = false;
    _loadScore();
  }

  void _loadScore() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      score = prefs.getInt('card_matching_score') ?? 0;
    });
  }

  void _saveScore() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('card_matching_score', score);
  }

  void _revealCard(int index) {
    // If we are waiting for a timer or the card is already flipped, do nothing
    if (_isProcessing || revealed[index]) return;

    setState(() {
      revealed[index] = true;

      if (firstIndex == null) {
        // First card flipped
        firstIndex = index;
      } else {
        // Second card flipped
        if (cards[firstIndex!] == cards[index]) {
          // MATCH FOUND
          score += 10;
          _saveScore();
          firstIndex = null;
          _checkWin();
        } else {
          // MISMATCH
          _isProcessing = true;
          Future.delayed(Duration(seconds: 1), () {
            if (mounted) {
              setState(() {
                revealed[firstIndex!] = false;
                revealed[index] = false;
                firstIndex = null;
                _isProcessing = false;
              });
            }
          });
        }
      }
    });
  }

  void _checkWin() {
    if (revealed.every((element) => element == true)) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Well Done!'),
          content: Text('You matched all pairs! Current Score: $score'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() => _startNewGame());
              },
              child: Text('Play Again'),
            )
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Card Matching Game'),
        backgroundColor: kTextPrimary,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () => setState(() => _startNewGame()),
          )
        ],
      ),
      body: Column(
        children: [
          SizedBox(height: 20),
          Text('Score: $score', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(20),
              itemCount: cards.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4, 
                mainAxisSpacing: 15, 
                crossAxisSpacing: 15,
              ),
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () => _revealCard(index),
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      color: revealed[index] ? Colors.white : kSecondary,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(2, 2))
                      ],
                      border: Border.all(
                        color: revealed[index] ? kTextSecondary : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        revealed[index] ? cards[index] : '❓',
                        style: TextStyle(fontSize: 32),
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