// lib/services/api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/auth_model.dart';
import '../models/overview_model.dart';
import '../models/unit1_model.dart';
import '../models/unit2_model.dart';
import '../models/unit3_model.dart';
import '../models/unit4_model.dart';
import '../models/unit5_model.dart';
import '../models/unit6_model.dart';

class ApiService {
  String baseUrl;
  String? authToken;

  ApiService({this.baseUrl = 'http://127.0.0.1:8000', this.authToken});

  void updateBaseUrl(String newUrl) {
    baseUrl = newUrl.endsWith('/') ? newUrl.substring(0, newUrl.length - 1) : newUrl;
  }

  Map<String, String> _headers({bool jsonBody = false}) {
    final headers = <String, String>{};
    if (jsonBody) {
      headers['Content-Type'] = 'application/json';
    }
    if (authToken != null && authToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }
    return headers;
  }

  // 0. Authentication
  Future<LoginResponse> login(String username, String password) async {
    final uri = Uri.parse('$baseUrl/api/auth/login');
    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'username': username, 'password': password}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final res = LoginResponse.fromJson(jsonDecode(response.body));
      authToken = res.accessToken;
      return res;
    } else {
      String msg = 'Login failed (${response.statusCode})';
      try {
        final body = jsonDecode(response.body);
        if (body['detail'] != null) msg = body['detail'].toString();
      } catch (_) {}
      throw Exception(msg);
    }
  }

  // 1. Library Overview
  Future<LibraryOverview> fetchOverview() async {
    final uri = Uri.parse('$baseUrl/api/library/overview');
    final response = await http.get(uri, headers: _headers()).timeout(const Duration(seconds: 15));
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return LibraryOverview.fromJson(json);
    } else {
      throw Exception('Failed to fetch library overview: ${response.statusCode} - ${response.body}');
    }
  }

  // 1b. Select / Borrow / Reserve Book
  Future<Map<String, dynamic>> selectBook({required String bookId, String? studentId}) async {
    final uri = Uri.parse('$baseUrl/api/library/books/select');
    final response = await http
        .post(
          uri,
          headers: _headers(jsonBody: true),
          body: jsonEncode({
            'book_id': bookId,
            if (studentId != null) 'student_id': studentId,
          }),
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(jsonDecode(response.body));
    } else {
      throw Exception('Book selection failed: ${response.statusCode} - ${response.body}');
    }
  }

  // 1c. Return Book
  Future<Map<String, dynamic>> returnBook({required String bookId, String? studentId}) async {
    final uri = Uri.parse('$baseUrl/api/library/books/return');
    final response = await http
        .post(
          uri,
          headers: _headers(jsonBody: true),
          body: jsonEncode({
            'book_id': bookId,
            if (studentId != null) 'student_id': studentId,
          }),
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(jsonDecode(response.body));
    } else {
      String msg = 'Book return failed (${response.statusCode})';
      try {
        final b = jsonDecode(response.body);
        if (b['detail'] != null) msg = b['detail'].toString();
      } catch (_) {}
      throw Exception(msg);
    }
  }

  // 2. Unit 1 – Logic Evaluation
  Future<Unit1EvaluationResult> evaluateUnit1({
    required String studentId,
    required String bookId,
    int maxBorrowLimit = 3,
  }) async {
    final uri = Uri.parse('$baseUrl/api/unit1/evaluate');
    final response = await http
        .post(
          uri,
          headers: _headers(jsonBody: true),
          body: jsonEncode({
            'student_id': studentId,
            'book_id': bookId,
            'max_borrow_limit': maxBorrowLimit,
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return Unit1EvaluationResult.fromJson(json);
    } else {
      throw Exception('Failed to evaluate logic: ${response.statusCode} - ${response.body}');
    }
  }

  // 3. Unit 2 – Combinatorics Analysis
  Future<Unit2CombinatoricsResult> analyzeUnit2({
    int nBooks = 8,
    int kSelect = 3,
    List<int>? categoriesCount,
    int inductionN = 10,
    List<int>? bookedSlots,
  }) async {
    final uri = Uri.parse('$baseUrl/api/unit2/analyze');
    final response = await http
        .post(
          uri,
          headers: _headers(jsonBody: true),
          body: jsonEncode({
            'n_books': nBooks,
            'k_select': kSelect,
            'categories_count': categoriesCount ?? [4, 3, 5],
            'induction_n': inductionN,
            'booked_slots': bookedSlots ?? [1, 2, 3, 5, 6, 8],
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return Unit2CombinatoricsResult.fromJson(json);
    } else {
      throw Exception('Failed to analyze combinatorics: ${response.statusCode} - ${response.body}');
    }
  }

  // 4. Unit 3 – Relations & Functions Analysis
  Future<Unit3RelationsResult> analyzeUnit3() async {
    final uri = Uri.parse('$baseUrl/api/unit3/analyze');
    final response = await http.get(uri, headers: _headers()).timeout(const Duration(seconds: 20));
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return Unit3RelationsResult.fromJson(json);
    } else {
      throw Exception('Failed to analyze relations & functions: ${response.statusCode} - ${response.body}');
    }
  }

  // 5. Unit 4 – Recurrence Relations Forecasting
  Future<Unit4ForecastResult> forecastUnit4({
    required Map<String, dynamic> firstOrder,
    required Map<String, dynamic> secondOrder,
  }) async {
    final uri = Uri.parse('$baseUrl/api/unit4/forecast');
    final response = await http
        .post(
          uri,
          headers: _headers(jsonBody: true),
          body: jsonEncode({
            'first_order': firstOrder,
            'second_order': secondOrder,
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return Unit4ForecastResult.fromJson(json);
    } else {
      throw Exception('Failed to forecast recurrence: ${response.statusCode} - ${response.body}');
    }
  }

  // 6. Unit 5 – Graph Network Analysis
  Future<Unit5GraphResult> fetchUnit5Network() async {
    final uri = Uri.parse('$baseUrl/api/unit5/network');
    final response = await http.get(uri, headers: _headers()).timeout(const Duration(seconds: 25));
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return Unit5GraphResult.fromJson(json);
    } else {
      throw Exception('Failed to fetch library network: ${response.statusCode} - ${response.body}');
    }
  }

  // 7. Unit 6 – AI Optimization
  Future<Unit6OptimizationResult> optimizeUnit6({
    double learningRate = 0.08,
    int iterations = 35,
    double initialX1 = 2.0,
    double initialX2 = 2.0,
    double budgetConstraint = 28.0,
    double targetD1 = 16.0,
    double targetD2 = 12.0,
  }) async {
    final uri = Uri.parse('$baseUrl/api/unit6/optimize');
    final response = await http
        .post(
          uri,
          headers: _headers(jsonBody: true),
          body: jsonEncode({
            'learning_rate': learningRate,
            'iterations': iterations,
            'initial_x1': initialX1,
            'initial_x2': initialX2,
            'budget_constraint': budgetConstraint,
            'target_d1': targetD1,
            'target_d2': targetD2,
          }),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return Unit6OptimizationResult.fromJson(json);
    } else {
      throw Exception('Failed to run AI optimization: ${response.statusCode} - ${response.body}');
    }
  }
}
