// lib/providers/library_provider.dart

import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/auth_model.dart';
import '../models/overview_model.dart';
import '../models/unit1_model.dart';
import '../models/unit2_model.dart';
import '../models/unit3_model.dart';
import '../models/unit4_model.dart';
import '../models/unit5_model.dart';
import '../models/unit6_model.dart';

class LibraryProvider extends ChangeNotifier {
  final ApiService apiService = ApiService();

  // Auth State
  AuthUser? _currentUser;
  bool _isLoggingIn = false;
  String? _loginError;

  AuthUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLibrarian => _currentUser?.isLibrarian ?? false;
  bool get isLoggingIn => _isLoggingIn;
  String? get loginError => _loginError;

  Future<bool> login(String username, String password) async {
    _isLoggingIn = true;
    _loginError = null;
    notifyListeners();
    try {
      final res = await apiService.login(username, password);
      _currentUser = res.user;
      _currentScreenIndex = 0;
      _overview = null;
      _unit1Result = null;
      _unit2Result = null;
      _unit3Result = null;
      _unit4Result = null;
      _unit5Result = null;
      _unit6Result = null;
      return true;
    } catch (e) {
      _loginError = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoggingIn = false;
      notifyListeners();
    }
  }

  void logout() {
    _currentUser = null;
    apiService.authToken = null;
    _currentScreenIndex = 0;
    _overview = null;
    _unit1Result = null;
    _unit2Result = null;
    _unit3Result = null;
    _unit4Result = null;
    _unit5Result = null;
    _unit6Result = null;
    _overviewError = null;
    _loginError = null;
    notifyListeners();
  }

  int _currentScreenIndex = 0;
  int get currentScreenIndex => _currentScreenIndex;

  void setScreenIndex(int index) {
    _currentScreenIndex = index;
    notifyListeners();
  }

  // Dashboard Overview State
  LibraryOverview? _overview;
  bool _isLoadingOverview = false;
  String? _overviewError;
  LibraryOverview? get overview => _overview;
  bool get isLoadingOverview => _isLoadingOverview;
  String? get overviewError => _overviewError;

  Future<void> loadOverview() async {
    _isLoadingOverview = true;
    _overviewError = null;
    notifyListeners();
    try {
      _overview = await apiService.fetchOverview();
    } catch (e) {
      _overviewError = e.toString();
    } finally {
      _isLoadingOverview = false;
      notifyListeners();
    }
  }

  // Book Selection / Return State
  bool _isProcessingBookAction = false;
  bool get isProcessingBookAction => _isProcessingBookAction;

  Future<Map<String, dynamic>> selectBook({required String bookId, String? studentId}) async {
    _isProcessingBookAction = true;
    notifyListeners();
    try {
      final res = await apiService.selectBook(bookId: bookId, studentId: studentId);
      _unit3Result = null;
      _unit5Result = null;
      await loadOverview();
      return res;
    } finally {
      _isProcessingBookAction = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> returnBook({required String bookId, String? studentId}) async {
    _isProcessingBookAction = true;
    notifyListeners();
    try {
      final res = await apiService.returnBook(bookId: bookId, studentId: studentId);
      _unit3Result = null;
      _unit5Result = null;
      await loadOverview();
      return res;
    } finally {
      _isProcessingBookAction = false;
      notifyListeners();
    }
  }

  // Unit 1 State
  Unit1EvaluationResult? _unit1Result;
  bool _isLoadingUnit1 = false;
  String? _unit1Error;
  Unit1EvaluationResult? get unit1Result => _unit1Result;
  bool get isLoadingUnit1 => _isLoadingUnit1;
  String? get unit1Error => _unit1Error;

  Future<void> evaluateUnit1({
    required String studentId,
    required String bookId,
    int maxBorrowLimit = 3,
  }) async {
    _isLoadingUnit1 = true;
    _unit1Error = null;
    notifyListeners();
    try {
      _unit1Result = await apiService.evaluateUnit1(
        studentId: studentId,
        bookId: bookId,
        maxBorrowLimit: maxBorrowLimit,
      );
    } catch (e) {
      _unit1Error = e.toString();
    } finally {
      _isLoadingUnit1 = false;
      notifyListeners();
    }
  }

  // Unit 2 State
  Unit2CombinatoricsResult? _unit2Result;
  bool _isLoadingUnit2 = false;
  String? _unit2Error;
  Unit2CombinatoricsResult? get unit2Result => _unit2Result;
  bool get isLoadingUnit2 => _isLoadingUnit2;
  String? get unit2Error => _unit2Error;

  Future<void> analyzeUnit2({
    int nBooks = 8,
    int kSelect = 3,
    List<int>? categoriesCount,
    int inductionN = 10,
    List<int>? bookedSlots,
  }) async {
    _isLoadingUnit2 = true;
    _unit2Error = null;
    notifyListeners();
    try {
      _unit2Result = await apiService.analyzeUnit2(
        nBooks: nBooks,
        kSelect: kSelect,
        categoriesCount: categoriesCount,
        inductionN: inductionN,
        bookedSlots: bookedSlots,
      );
    } catch (e) {
      _unit2Error = e.toString();
    } finally {
      _isLoadingUnit2 = false;
      notifyListeners();
    }
  }

  // Unit 3 State
  Unit3RelationsResult? _unit3Result;
  bool _isLoadingUnit3 = false;
  String? _unit3Error;
  Unit3RelationsResult? get unit3Result => _unit3Result;
  bool get isLoadingUnit3 => _isLoadingUnit3;
  String? get unit3Error => _unit3Error;

  Future<void> analyzeUnit3() async {
    _isLoadingUnit3 = true;
    _unit3Error = null;
    notifyListeners();
    try {
      _unit3Result = await apiService.analyzeUnit3();
    } catch (e) {
      _unit3Error = e.toString();
    } finally {
      _isLoadingUnit3 = false;
      notifyListeners();
    }
  }

  // Unit 4 State
  Unit4ForecastResult? _unit4Result;
  bool _isLoadingUnit4 = false;
  String? _unit4Error;
  Unit4ForecastResult? get unit4Result => _unit4Result;
  bool get isLoadingUnit4 => _isLoadingUnit4;
  String? get unit4Error => _unit4Error;

  Future<void> forecastUnit4({
    required Map<String, dynamic> firstOrder,
    required Map<String, dynamic> secondOrder,
  }) async {
    _isLoadingUnit4 = true;
    _unit4Error = null;
    notifyListeners();
    try {
      _unit4Result = await apiService.forecastUnit4(
        firstOrder: firstOrder,
        secondOrder: secondOrder,
      );
    } catch (e) {
      _unit4Error = e.toString();
    } finally {
      _isLoadingUnit4 = false;
      notifyListeners();
    }
  }

  // Unit 5 State
  Unit5GraphResult? _unit5Result;
  bool _isLoadingUnit5 = false;
  String? _unit5Error;
  Unit5GraphResult? get unit5Result => _unit5Result;
  bool get isLoadingUnit5 => _isLoadingUnit5;
  String? get unit5Error => _unit5Error;

  Future<void> fetchUnit5Network() async {
    _isLoadingUnit5 = true;
    _unit5Error = null;
    notifyListeners();
    try {
      _unit5Result = await apiService.fetchUnit5Network();
    } catch (e) {
      _unit5Error = e.toString();
    } finally {
      _isLoadingUnit5 = false;
      notifyListeners();
    }
  }

  // Unit 6 State
  Unit6OptimizationResult? _unit6Result;
  bool _isLoadingUnit6 = false;
  String? _unit6Error;
  Unit6OptimizationResult? get unit6Result => _unit6Result;
  bool get isLoadingUnit6 => _isLoadingUnit6;
  String? get unit6Error => _unit6Error;

  Future<void> optimizeUnit6({
    double learningRate = 0.08,
    int iterations = 35,
    double initialX1 = 2.0,
    double initialX2 = 2.0,
    double budgetConstraint = 28.0,
    double targetD1 = 16.0,
    double targetD2 = 12.0,
  }) async {
    _isLoadingUnit6 = true;
    _unit6Error = null;
    notifyListeners();
    try {
      _unit6Result = await apiService.optimizeUnit6(
        learningRate: learningRate,
        iterations: iterations,
        initialX1: initialX1,
        initialX2: initialX2,
        budgetConstraint: budgetConstraint,
        targetD1: targetD1,
        targetD2: targetD2,
      );
    } catch (e) {
      _unit6Error = e.toString();
    } finally {
      _isLoadingUnit6 = false;
      notifyListeners();
    }
  }
}
