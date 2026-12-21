import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../../features/activity/domain/activity.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  /// Default Base URL:
  /// - emulator Android -> http://10.0.2.2:8080
  /// - web / desktop / real device via --dart-define -> configurable
  static const String _defaultUrl = kIsWeb
      ? ' https://api.kalcera.cloud,'
      : ' https://api.kalcera.cloud,';

  String baseUrl = const String.fromEnvironment('API_BASE_URL',
      defaultValue: _defaultUrl);

  String? authToken;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (authToken != null && authToken!.isNotEmpty)
          'Authorization': 'Bearer $authToken',
      };

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final cleanBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final cleanPath = path.startsWith('/') ? path : '/$path';
    final urlStr = '$cleanBase$cleanPath';

    if (query != null && query.isNotEmpty) {
      final queryParams = <String, String>{};
      query.forEach((key, value) {
        if (value != null) {
          queryParams[key] = value.toString();
        }
      });
      return Uri.parse(urlStr).replace(queryParameters: queryParams);
    }
    return Uri.parse(urlStr);
  }

  dynamic _processResponse(http.Response response) {
    dynamic body;
    if (response.body.isNotEmpty) {
      try {
        body = jsonDecode(response.body);
      } catch (_) {
        body = response.body;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    String errorMsg = 'Terjadi kesalahan (${response.statusCode})';
    if (body is Map && body.containsKey('error')) {
      errorMsg = body['error'].toString();
    } else if (body is Map && body.containsKey('message')) {
      errorMsg = body['message'].toString();
    }

    if (response.statusCode == 401) {
      authToken = null;
    }

    throw ApiException(errorMsg, statusCode: response.statusCode);
  }

  // ==========================================
  // PING
  // ==========================================
  Future<bool> ping() async {
    try {
      final res = await http
          .get(_uri('/ping'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ==========================================
  // AUTH
  // ==========================================
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      _uri('/auth/register'),
      headers: _headers,
      body: jsonEncode({
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
      }),
    );
    final data = _processResponse(res) as Map<String, dynamic>;
    if (data.containsKey('token')) {
      authToken = data['token'].toString();
    }
    return data;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      _uri('/auth/login'),
      headers: _headers,
      body: jsonEncode({
        'email': email.trim().toLowerCase(),
        'password': password,
      }),
    );
    final data = _processResponse(res) as Map<String, dynamic>;
    if (data.containsKey('token')) {
      authToken = data['token'].toString();
    }
    return data;
  }

  // ==========================================
  // PROFILE (/me)
  // ==========================================
  Future<Map<String, dynamic>> getMe() async {
    final res = await http.get(_uri('/me'), headers: _headers);
    final json = _processResponse(res) as Map<String, dynamic>;
    return json['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateMe({
    String? name,
    String? photoUrl,
    double? weightKg,
    double? weeklyTargetKm,
  }) async {
    final payload = <String, dynamic>{};
    if (name != null) payload['name'] = name;
    if (photoUrl != null) payload['photo_url'] = photoUrl;
    if (weightKg != null) payload['weight_kg'] = weightKg;
    if (weeklyTargetKm != null) payload['weekly_target_km'] = weeklyTargetKm;

    final res = await http.put(
      _uri('/me'),
      headers: _headers,
      body: jsonEncode(payload),
    );
    final json = _processResponse(res) as Map<String, dynamic>;
    return json['data'] as Map<String, dynamic>;
  }

  // ==========================================
  // STATS SUMMARY (/stats/summary)
  // ==========================================
  Future<Map<String, dynamic>> getStatsSummary({
    String period = 'week',
    String tz = 'Asia/Jakarta',
  }) async {
    final res = await http.get(
      _uri('/stats/summary', {'period': period, 'tz': tz}),
      headers: _headers,
    );
    final json = _processResponse(res) as Map<String, dynamic>;
    return json['data'] as Map<String, dynamic>;
  }

  // ==========================================
  // ACTIVITIES (/activities)
  // ==========================================
  Future<List<Map<String, dynamic>>> getActivities({
    int page = 1,
    int limit = 20,
  }) async {
    final res = await http.get(
      _uri('/activities', {'page': page, 'limit': limit}),
      headers: _headers,
    );
    final json = _processResponse(res) as Map<String, dynamic>;
    final list = json['data'] as List<dynamic>? ?? [];
    return list.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> getActivityDetail(dynamic id) async {
    final res = await http.get(_uri('/activities/$id'), headers: _headers);
    final json = _processResponse(res) as Map<String, dynamic>;
    return json['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> createActivity({
    required String title,
    required ActivityType type,
    required DateTime startedAt,
    required int durationSec,
    String visibility = 'followers',
    List<LatLng>? route,
    double? distanceKm,
    bool isManual = false,
  }) async {
    final typeStr = switch (type) {
      ActivityType.lari => 'run',
      ActivityType.jalan => 'walk',
      ActivityType.sepeda => 'cycle',
    };

    final payload = <String, dynamic>{
      'title': title,
      'type': typeStr,
      'started_at': startedAt.toUtc().toIso8601String(),
      'duration_s': durationSec,
      'visibility': visibility,
      'is_manual': isManual,
    };

    if (isManual || route == null || route.isEmpty) {
      payload['is_manual'] = true;
      if (distanceKm != null) {
        payload['distance_m'] = (distanceKm * 1000).round();
      }
    } else {
      payload['route'] = route.map((p) {
        return {
          'lat': p.latitude,
          'lng': p.longitude,
          't': startedAt.toUtc().toIso8601String(),
        };
      }).toList();
    }

    final res = await http.post(
      _uri('/activities'),
      headers: _headers,
      body: jsonEncode(payload),
    );
    final json = _processResponse(res) as Map<String, dynamic>;
    return json['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateActivity(
    dynamic id, {
    String? title,
    ActivityType? type,
    String? visibility,
  }) async {
    final payload = <String, dynamic>{};
    if (title != null) payload['title'] = title;
    if (type != null) {
      payload['type'] = switch (type) {
        ActivityType.lari => 'run',
        ActivityType.jalan => 'walk',
        ActivityType.sepeda => 'cycle',
      };
    }
    if (visibility != null) payload['visibility'] = visibility;

    final res = await http.put(
      _uri('/activities/$id'),
      headers: _headers,
      body: jsonEncode(payload),
    );
    final json = _processResponse(res) as Map<String, dynamic>;
    return json['data'] as Map<String, dynamic>;
  }

  Future<void> deleteActivity(dynamic id) async {
    final res = await http.delete(_uri('/activities/$id'), headers: _headers);
    if (res.statusCode != 204 && res.statusCode != 200) {
      _processResponse(res);
    }
  }

  // ==========================================
  // SOCIAL / FEED
  // ==========================================
  Future<List<Map<String, dynamic>>> getFeed({
    int page = 1,
    int limit = 20,
  }) async {
    final res = await http.get(
      _uri('/feed', {'page': page, 'limit': limit}),
      headers: _headers,
    );
    final json = _processResponse(res) as Map<String, dynamic>;
    final list = json['data'] as List<dynamic>? ?? [];
    return list.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> getUserProfile(dynamic userId) async {
    final res = await http.get(_uri('/users/$userId'), headers: _headers);
    final json = _processResponse(res) as Map<String, dynamic>;
    return json['data'] as Map<String, dynamic>;
  }

  Future<bool> followUser(dynamic userId) async {
    final res =
        await http.post(_uri('/users/$userId/follow'), headers: _headers);
    final json = _processResponse(res) as Map<String, dynamic>;
    final data = json['data'] as Map<String, dynamic>;
    return data['is_following'] == true;
  }

  Future<bool> unfollowUser(dynamic userId) async {
    final res =
        await http.delete(_uri('/users/$userId/follow'), headers: _headers);
    final json = _processResponse(res) as Map<String, dynamic>;
    final data = json['data'] as Map<String, dynamic>;
    return data['is_following'] == true;
  }

  Future<Map<String, dynamic>> likeActivity(dynamic activityId) async {
    final res = await http.post(_uri('/activities/$activityId/like'),
        headers: _headers);
    final json = _processResponse(res) as Map<String, dynamic>;
    return json['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> unlikeActivity(dynamic activityId) async {
    final res = await http.delete(_uri('/activities/$activityId/like'),
        headers: _headers);
    final json = _processResponse(res) as Map<String, dynamic>;
    return json['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> addComment(
      dynamic activityId, String content) async {
    final res = await http.post(
      _uri('/activities/$activityId/comments'),
      headers: _headers,
      body: jsonEncode({'content': content}),
    );
    final json = _processResponse(res) as Map<String, dynamic>;
    return json['data'] as Map<String, dynamic>;
  }

  // ==========================================
  // LEADERBOARD
  // ==========================================
  Future<Map<String, dynamic>> getLeaderboard({
    String period = 'week',
    String metric = 'distance',
    String? type,
    String tz = 'Asia/Jakarta',
  }) async {
    final query = <String, dynamic>{
      'period': period,
      'metric': metric,
      'tz': tz,
      if (type != null && type.isNotEmpty) 'type': type,
    };
    final res = await http.get(_uri('/leaderboard', query), headers: _headers);
    final json = _processResponse(res) as Map<String, dynamic>;
    return json['data'] as Map<String, dynamic>;
  }

  // ==========================================
  // NOTIFICATIONS
  // ==========================================
  Future<List<Map<String, dynamic>>> getNotifications({
    int page = 1,
    int limit = 20,
    bool unreadOnly = false,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (unreadOnly) 'unread': 'true',
    };
    final res = await http.get(_uri('/notifications', query), headers: _headers);
    final json = _processResponse(res) as Map<String, dynamic>;
    final list = json['data'] as List<dynamic>? ?? [];
    return list.cast<Map<String, dynamic>>();
  }

  Future<int> getUnreadNotificationCount() async {
    final res = await http.get(_uri('/notifications/unread-count'),
        headers: _headers);
    final json = _processResponse(res) as Map<String, dynamic>;
    final data = json['data'] as Map<String, dynamic>;
    return (data['unread_count'] as num?)?.toInt() ?? 0;
  }

  Future<int> markNotificationsRead([List<int>? ids]) async {
    final payload = ids != null && ids.isNotEmpty ? {'ids': ids} : <String, dynamic>{};
    final res = await http.post(
      _uri('/notifications/read'),
      headers: _headers,
      body: jsonEncode(payload),
    );
    final json = _processResponse(res) as Map<String, dynamic>;
    final data = json['data'] as Map<String, dynamic>;
    return (data['unread_count'] as num?)?.toInt() ?? 0;
  }
}
