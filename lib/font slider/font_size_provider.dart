import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FontSizeProvider extends ChangeNotifier {
  double _scale = 1.0;

  double get scale => _scale;

  FontSizeProvider() {
    _loadSavedScale();
  }

  Future<void> _loadSavedScale() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _scale = prefs.getDouble("fontScale") ?? 1.0;
    notifyListeners(); // update UI after loading
  }

  Future<void> updateScale(double newValue) async {
    _scale = newValue;
    notifyListeners();

    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setDouble("fontScale", newValue);
  }
}
