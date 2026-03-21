import 'package:flutter/material.dart';

class UserProvider with ChangeNotifier {
  // Default umur jika belum ada yang di-set
  String _ageGroup = 'child_4_8';

  String get ageGroup => _ageGroup;

  // Fungsi untuk mengubah umur (akan dipakai di Register dan Profile)
  void setAgeGroup(String newAgeGroup) {
    _ageGroup = newAgeGroup;
    notifyListeners(); // Memberi tahu semua halaman bahwa umur telah berubah
  }
}