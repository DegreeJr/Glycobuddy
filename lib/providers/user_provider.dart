import 'package:flutter/material.dart';

class UserProvider with ChangeNotifier {
  String _ageGroup = 'child_4_8';
  String _uid = '';
  String _username = '';
  String _email = '';
  int _coins = 0;
  int _streak = 0;
  int _riskScore = -1; // -1 means not taken yet

  final List<String> _completedQuests = [];

  // ──────────────── getters ────────────────
  String get ageGroup => _ageGroup;
  String get uid => _uid;
  String get username => _username;
  String get email => _email;
  int get coins => _coins;
  int get streak => _streak;
  int get riskScore => _riskScore;
  bool get hasRiskScore => _riskScore >= 0;
  List<String> get completedQuests => _completedQuests;

  // ──────────────── setters ────────────────
  void setAgeGroup(String newAgeGroup) {
    _ageGroup = newAgeGroup;
    notifyListeners();
  }

  void setRiskScore(int score) {
    _riskScore = score;
    notifyListeners();
  }

  void addCoins(int amount) {
    _coins += amount;
    notifyListeners();
  }

  void completeQuest(String questId, int xp) {
    if (!_completedQuests.contains(questId)) {
      _completedQuests.add(questId);
      _coins += xp;
      notifyListeners();
    }
  }

  // ──────────────── Mock Auth sync ────────────────

  Future<void> loginMock(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network
    _uid = 'mock_uid_123';
    _email = email;
    _username = 'Demo User';
    _ageGroup = 'child_4_8';
    _coins = 250;
    _streak = 5;
    _riskScore = 12;
    notifyListeners();
  }

  Future<void> registerMock(String name, String email, String password, String ageGroup) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network
    _uid = 'mock_uid_123';
    _email = email;
    _username = name;
    _ageGroup = ageGroup;
    _coins = 0;
    _streak = 0;
    _riskScore = -1;
    notifyListeners();
  }

  void clearUser() {
    _uid = '';
    _username = '';
    _email = '';
    _ageGroup = 'child_4_8';
    _coins = 0;
    _streak = 0;
    _riskScore = -1;
    _completedQuests.clear();
    notifyListeners();
  }
}