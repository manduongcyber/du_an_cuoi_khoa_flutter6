import 'dart:convert';
import '../utils/env.dart';
import 'package:http/http.dart' as http;

/// Client for the Cybersoft Airbnb API used by the final term project.
class AirbnbApi {
  AirbnbApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  String? _sessionToken;
  int? currentUserId;

  void clearSession() {
    _sessionToken = null;
    currentUserId = null;
  }

  Map<String, String> get _headers {
    return <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'tokenCybersoft': CYBERSOFT_API_KEY,
      if (_sessionToken?.isNotEmpty ?? false)
        'Authorization': 'Bearer $_sessionToken',
    };
  }

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$AIRBNB_API_BASE_URL$path').replace(queryParameters: query);

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
  }) async {
    final uri = _uri(path, query);
    late http.Response response;
    switch (method) {
      case 'POST':
        response = await _client.post(
          uri,
          headers: _headers,
          body: jsonEncode(body),
        );
        break;
      case 'PUT':
        response = await _client.put(
          uri,
          headers: _headers,
          body: jsonEncode(body),
        );
        break;
      default:
        response = await _client.get(uri, headers: _headers);
        break;
    }
    dynamic decoded;
    try {
      decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    } on FormatException {
      decoded = response.body;
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (response.statusCode == 401) clearSession();
      final message = decoded is Map
          ? (decoded['message'] ?? decoded['content'] ?? decoded['error'])
          : decoded;
      throw AirbnbApiException(
        message?.toString() ?? 'Yêu cầu API thất bại (${response.statusCode}).',
      );
    }
    return decoded;
  }

  dynamic _content(dynamic data) =>
      data is Map ? (data['content'] ?? data) : data;

  List<Map<String, dynamic>> _list(dynamic data) {
    data = _content(data);
    if (data is Map) {
      data = data['data'] ?? data['items'] ?? data['result'] ?? data['rooms'];
    }
    if (data is! List) return <Map<String, dynamic>>[];
    return data
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<List<Map<String, dynamic>>> getRooms() async {
    try {
      return _list(await _request('GET', '/phong-thue'));
    } on AirbnbApiException {
      return _list(
        await _request(
          'GET',
          '/phong-thue/phan-trang-tim-kiem',
          query: {'pageIndex': '1', 'pageSize': '30'},
        ),
      );
    }
  }

  Future<List<Map<String, dynamic>>> getRoomsByLocation(int locationId) async =>
      _list(
        await _request(
          'GET',
          '/phong-thue/lay-phong-theo-vi-tri',
          query: {'maViTri': '$locationId'},
        ),
      );

  Future<Map<String, dynamic>> getRoom(int id) async =>
      Map<String, dynamic>.from(
        _content(await _request('GET', '/phong-thue/$id')) as Map,
      );

  Future<List<Map<String, dynamic>>> getLocations() async =>
      _list(await _request('GET', '/vi-tri'));

  Future<List<Map<String, dynamic>>> getReviews(int roomId) async => _list(
    await _request('GET', '/binh-luan/lay-binh-luan-theo-phong/$roomId'),
  );

  Future<Map<String, dynamic>> signIn(String username, String password) async {
    final response = await _request(
      'POST',
      '/auth/signin',
      body: {'email': username, 'password': password},
    );
    final result = _content(response);
    final token = _findAuthValue(response, const {
      'token',
      'accesstoken',
      'access_token',
      'jwt',
      'bearertoken',
      'usertoken',
      'tokenuser',
    });
    if (token == null || token.trim().isEmpty) {
      clearSession();
      throw const AirbnbApiException(
        'Đăng nhập không thành công: API không trả về token người dùng. Hãy đăng nhập lại.',
      );
    }

    _sessionToken = token.trim().replaceFirst(
      RegExp(r'^Bearer\s+', caseSensitive: false),
      '',
    );
    currentUserId = _findAuthUserId(response);
    if (currentUserId == null) {
      clearSession();
      throw const AirbnbApiException(
        'Đăng nhập không thành công: API không trả về mã người dùng.',
      );
    }

    return result is Map<String, dynamic>
        ? result
        : result is Map
        ? Map<String, dynamic>.from(result)
        : <String, dynamic>{};
  }

  String? _findAuthValue(dynamic value, Set<String> keys, [int depth = 0]) {
    if (depth > 6 || value is! Map) return null;
    for (final entry in value.entries) {
      final key = '${entry.key}'.toLowerCase();
      if (keys.contains(key) && entry.value != null) {
        final candidate = '${entry.value}'.trim();
        if (candidate.isNotEmpty && candidate != 'null') return candidate;
      }
    }
    for (final entry in value.entries) {
      final found = _findAuthValue(entry.value, keys, depth + 1);
      if (found != null) return found;
    }
    return null;
  }

  int? _findAuthUserId(dynamic value, [int depth = 0]) {
    if (depth > 6 || value is! Map) return null;
    const preferredUserKeys = {
      'user',
      'userinfo',
      'thongtinnguoidung',
      'nguoidung',
    };
    for (final entry in value.entries) {
      if (preferredUserKeys.contains('${entry.key}'.toLowerCase())) {
        final nested = _findAuthUserId(entry.value, depth + 1);
        if (nested != null) return nested;
      }
    }
    for (final entry in value.entries) {
      if (const {
        'id',
        'userid',
        'mauserid',
        'manguoidung',
      }.contains('${entry.key}'.toLowerCase())) {
        final id = int.tryParse('${entry.value}');
        if (id != null) return id;
      }
    }
    for (final entry in value.entries) {
      final nested = _findAuthUserId(entry.value, depth + 1);
      if (nested != null) return nested;
    }
    return null;
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    await _request(
      'POST',
      '/auth/signup',
      body: {
        'name': name,
        'email': email,
        'password': password,
        'phone': phone,
        'birthday': '2000-01-01',
        'gender': true,
        'role': 'USER',
      },
    );
  }

  Future<void> book({
    required int roomId,
    required DateTime checkIn,
    required DateTime checkOut,
    required int guests,
  }) async {
    if (currentUserId == null) {
      throw const AirbnbApiException('Hãy đăng nhập trước khi đặt phòng.');
    }
    await _request(
      'POST',
      '/dat-phong',
      body: {
        'maPhong': roomId,
        'ngayDen': _date(checkIn),
        'ngayDi': _date(checkOut),
        'soLuongKhach': guests,
        'maNguoiDung': currentUserId,
      },
    );
  }

  Future<void> postReview({
    required int roomId,
    required String text,
    required int rating,
  }) async {
    if (currentUserId == null) {
      throw const AirbnbApiException('Hãy đăng nhập để viết đánh giá.');
    }
    await _request(
      'POST',
      '/binh-luan',
      body: {
        'maPhong': roomId,
        'maNguoiBinhLuan': currentUserId,
        'ngayBinhLuan': _date(DateTime.now()),
        'noiDung': text,
        'saoBinhLuan': rating,
      },
    );
  }

  Future<List<Map<String, dynamic>>> getBookings() async {
    if (currentUserId == null) return <Map<String, dynamic>>[];
    return _list(
      await _request('GET', '/dat-phong/lay-theo-nguoi-dung/$currentUserId'),
    );
  }

  static String _date(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

class AirbnbApiException implements Exception {
  const AirbnbApiException(this.message);
  final String message;

  @override
  String toString() => message;
}
