import 'package:flutter/material.dart';
import 'package:grad3/constants.dart';
import 'package:grad3/patient/Games/card_matching.dart';
import 'package:grad3/patient/Games/number_memory.dart';
import 'package:grad3/patient/Games/sequence_recall.dart';
import 'package:grad3/patient/Games/simon_says.dart';
import 'package:grad3/patient/Games/word_builder.dart';

class MemoryGamesScreen extends StatefulWidget {
  const MemoryGamesScreen({super.key});

  @override
  State<MemoryGamesScreen> createState() => _MemoryGamesScreenState();
}

class _MemoryGamesScreenState extends State<MemoryGamesScreen> {
  String selectedFilter = "All";

  final List<String> filters = const [
    "All",
    "Memory Loss",
    "Difficulty Planning",
    "Confusion",
    "Attention Problems",
    "Language Issues",
  ];

  final List<Map<String, dynamic>> games = [
    {
      "title": "Card Matching",
      "description": "Enhances short-term visual memory.",
      "category": "Memory Loss",
      "color": kTextPrimary,
    },
    {
      "title": "Sequence Recall",
      "description": "Improves planning + pattern memory.",
      "category": "Difficulty Planning",
      "color": kTextSecondary,
    },
    {
      "title": "Simon Says",
      "description": "Boosts focus + reduces confusion.",
      "category": "Confusion",
      "color": kAccent,
    },
    {
      "title": "Number Memory",
      "description": "Improves attention span.",
      "category": "Attention Problems",
      "color": kTextSecondary,
    },
    {
      "title": "Word Builder",
      "description": "Strengthens language recall.",
      "category": "Language Issues",
      "color": kTextPrimary,
    },
  ];

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> filteredGames = selectedFilter == "All"
        ? games
        : [
            ...games.where((g) => g["category"] == selectedFilter),
            ...games.where((g) => g["category"] != selectedFilter)
          ];

    return Scaffold(
      backgroundColor: kPrimary,
      appBar: AppBar(
        backgroundColor: kTextPrimary,
        title: const Text(
          "Memory Games",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),

          /// FILTER ROW
          SizedBox(
            height: 45,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                final filter = filters[index];
                final bool isSelected = selectedFilter == filter;

                return GestureDetector(
                  onTap: () {
                    setState(() => selectedFilter = filter);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? kTextPrimary
                          : kSecondary,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Center(
                      child: Text(
                        filter,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : kTextPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              },
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemCount: filters.length,
            ),
          ),

          const SizedBox(height: 15),

          /// GAMES LIST
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
              itemCount: filteredGames.length,
              itemBuilder: (context, index) {
                final game = filteredGames[index];

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  margin: const EdgeInsets.only(bottom: 15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      )
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(18),
                    leading: CircleAvatar(
                      radius: 26,
                      backgroundColor: game["color"].withOpacity(0.2),
                      child: Icon(
                        Icons.videogame_asset,
                        color: game["color"],
                      ),
                    ),
                    title: Text(
                      game["title"],
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: kTextPrimary,
                      ),
                    ),
                    subtitle: Text(
                      game["description"],
                      style: TextStyle(color: kTextSecondary.withOpacity(0.95)),
                    ),
                    onTap: () {
  if (game["title"] == "Card Matching") {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CardMatching()),
    );
  } else if (game["title"] == "Sequence Recall") {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SequenceRecall()),
    );
  } else if (game["title"] == "Simon Says") {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SimonSays()),
    );
  } else if (game["title"] == "Number Memory") {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NumberMemory()),
    );
  } else if (game["title"] == "Word Builder") {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => WordBuilder()),
    );
  }
                     
                    },
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}