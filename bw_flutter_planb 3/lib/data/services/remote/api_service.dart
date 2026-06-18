// ─────────────────────────────────────────────────────────────────
// ApiService — HTTP client for the FastAPI backend.
// Per Flutter guide: "Fetch data from the internet"
// Uses dart:http. Called ONLY by repositories.
// Game NEVER blocks on API — always has local fallback.
// ─────────────────────────────────────────────────────────────────
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

class ApiResult<T> {
  final T? data;
  final String? error;
  bool get isSuccess => error == null;
  const ApiResult.success(this.data) : error = null;
  const ApiResult.failure(this.error) : data = null;
}

class ApiService {
  // Set via --dart-define at build time:
  // flutter run --dart-define=API_BASE_URL=https://api.businessworld.app
  static const _baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000',
  );

  final _client = http.Client();
  final _log = Logger();
  String? _authToken;

  void setAuthToken(String token) => _authToken = token;

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_authToken != null) 'Authorization': 'Bearer $_authToken',
  };

  // ── Event simulation ──────────────────────────────────────────
  Future<ApiResult<Map<String, dynamic>>> simulateEvent({
    required String eventId,
    required int choiceIndex,
    required String businessType,
    required int reputation,
    required int dayNumber,
  }) async {
    try {
      final resp = await _client.post(
        Uri.parse('$_baseUrl/v1/events/simulate'),
        headers: _headers,
        body: json.encode({
          'event_id': eventId,
          'choice_index': choiceIndex,
          // businessType must be the API key (e.g. 'coffee'), NOT the enum name ('coffeeShop').
          // Use: biz.type.toApiKey
          'business_type': businessType,
          'reputation': reputation,
          'day_number': dayNumber,
        }),
      ).timeout(const Duration(seconds: 10));

      if (resp.statusCode == 200) {
        return ApiResult.success(json.decode(resp.body) as Map<String, dynamic>);
      }
      return ApiResult.failure('HTTP ${resp.statusCode}');
    } catch (e) {
      _log.w('simulateEvent failed: $e — using local fallback');
      return ApiResult.failure(e.toString());
    }
  }

  // ── Away replay ───────────────────────────────────────────────
  Future<ApiResult<Map<String, dynamic>>> awayReplay({
    required String businessType,
    required int hoursAway,
    required int reputation,
  }) async {
    try {
      final resp = await _client.post(
        Uri.parse('$_baseUrl/v1/game/away-replay'),
        headers: _headers,
        body: json.encode({
          'business_type': businessType,
          'hours_away': hoursAway,
          'reputation': reputation,
        }),
      ).timeout(const Duration(seconds: 15));

      if (resp.statusCode == 200) {
        return ApiResult.success(json.decode(resp.body) as Map<String, dynamic>);
      }
      return ApiResult.failure('HTTP ${resp.statusCode}');
    } catch (e) {
      _log.w('awayReplay failed: $e');
      return ApiResult.failure(e.toString());
    }
  }

  // ── Supplier catalogue ────────────────────────────────────────
  Future<ApiResult<List<dynamic>>> getSuppliers(String businessType) async {
    try {
      final resp = await _client.get(
        Uri.parse('$_baseUrl/v1/suppliers?business_type=$businessType'),
        headers: _headers,
      ).timeout(const Duration(seconds: 10));

      if (resp.statusCode == 200) {
        return ApiResult.success(json.decode(resp.body) as List<dynamic>);
      }
      return ApiResult.failure('HTTP ${resp.statusCode}');
    } catch (e) {
      _log.w('getSuppliers failed: $e');
      return ApiResult.failure(e.toString());
    }
  }

  // ── AI journal insight ─────────────────────────────────────────
  Future<ApiResult<String>> getJournalInsight({
    required String eventId,
    required int choiceIndex,
    required String outcomeSummary,
    required String businessType,
  }) async {
    try {
      final resp = await _client.post(
        Uri.parse('$_baseUrl/v1/ai/journal/insight'),
        headers: _headers,
        body: json.encode({
          'event_id': eventId,
          'choice_index': choiceIndex,
          'outcome_summary': outcomeSummary,
          'business_type': businessType,
        }),
      ).timeout(const Duration(seconds: 20));

      if (resp.statusCode == 200) {
        final body = json.decode(resp.body) as Map<String, dynamic>;
        return ApiResult.success(body['insight'] as String);
      }
      return ApiResult.failure('HTTP ${resp.statusCode}');
    } catch (e) {
      _log.w('getJournalInsight failed: $e');
      return ApiResult.failure(e.toString());
    }
  }
}