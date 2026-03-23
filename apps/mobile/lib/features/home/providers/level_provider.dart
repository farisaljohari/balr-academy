import 'package:flutter/material.dart';

class LevelProvider extends ChangeNotifier {
  String _selectedLevel = 'Beginner';

  String get selectedLevel => _selectedLevel;

  void setLevel(String level) {
    if (_selectedLevel != level) {
      _selectedLevel = level;
      notifyListeners();
    }
  }

  void toggleLevel() {
    _selectedLevel = _selectedLevel == 'Beginner' ? 'Advanced' : 'Beginner';
    notifyListeners();
  }
}
