import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/teacher_stats_service.dart';

class TeacherStatsProvider extends ChangeNotifier {
  final TeacherStatsService _service = TeacherStatsService();

  StreamSubscription? _coursesSubscription;
  StreamSubscription<User?>? _authSubscription;

  bool _isLoading = true;
  String? _error;

  int _totalStudents = 0;
  int _totalCourses = 0;
  int _publishedCourses = 0;
  int _totalLessons = 0;
  double _totalEarnings = 0.0;

  bool get isLoading => _isLoading;
  String? get error => _error;

  int get totalStudents => _totalStudents;
  int get totalCourses => _totalCourses;
  int get publishedCourses => _publishedCourses;
  int get totalLessons => _totalLessons;
  double get totalEarnings => _totalEarnings;

  TeacherStatsProvider() {
    _authSubscription = FirebaseAuth.instance
        .authStateChanges()
        .listen((user) {
          if (user != null) {
            startListening();
          } else {
            _coursesSubscription?.cancel();
            _isLoading = false;
            _error = 'No logged-in user found.';
            notifyListeners();
          }
        });
  }

  Future<void> startListening() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      _isLoading = false;
      _error = 'No logged-in user found.';
      notifyListeners();
      return;
    }

    await _coursesSubscription?.cancel();

    _isLoading = true;
    _error = null;
    notifyListeners();

    _coursesSubscription = _service
        .watchTeacherCourses(user.uid)
        .listen(
          (_) {
            refreshStats(user.uid);
          },
          onError: (e) {
            _error = e.toString();
            _isLoading = false;
            notifyListeners();
          },
        );
  }

  Future<void> refreshStats(String instructorId) async {
    try {
      final stats = await _service.getTeacherStats(instructorId);

      _totalStudents = (stats['totalStudents'] as num?)?.toInt() ?? 0;
      _totalCourses = (stats['totalCourses'] as num?)?.toInt() ?? 0;
      _publishedCourses =
          (stats['publishedCourses'] as num?)?.toInt() ?? 0;
      _totalLessons = (stats['totalLessons'] as num?)?.toInt() ?? 0;
      _totalEarnings =
          (stats['totalEarnings'] as num?)?.toDouble() ?? 0.0;

      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _coursesSubscription?.cancel();
    super.dispose();
  }
}
