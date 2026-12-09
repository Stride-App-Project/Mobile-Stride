import 'package:flutter/foundation.dart';

/// Target jarak mingguan SEMENTARA di memori. Nanti disambungkan ke backend.
class GoalRepository extends ChangeNotifier {
  GoalRepository._();
  static final GoalRepository instance = GoalRepository._();

  double _weeklyTargetKm = 20;
  double get weeklyTargetKm => _weeklyTargetKm;

  void setTarget(double km) {
    _weeklyTargetKm = km;
    notifyListeners();
  }
}