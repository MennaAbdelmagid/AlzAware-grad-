import 'package:flutter/material.dart';

/// App-wide palette — prefer these over raw `Color(0x…)` / `Colors.*` except semantics
/// (e.g. destructive actions may stay red).
const Color kPrimary = Colors.white; // Background
const Color kSecondary = Color(0xFFE0E0E0); // Input field/unselected card background (Light Gray)
const Color kTextPrimary = Color(0xFF0D47A1); // Dark Blue (for text and selected elements)
const Color kTextSecondary = Color(0xFF1E88E5); // Medium Blue (for icons/unselected text)
const Color kAccent = Color(0xFF42A5F5); // Lighter Blue (for the "Set Reminder" button)

