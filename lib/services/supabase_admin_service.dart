import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/supabase_config.dart';

/// طبقة مزامنة ومصادقة حقيقية مباشرة بين لوحة التحكم وقاعدة بيانات Supabase
class SupabaseAdminService {
  String get _rest => SupabaseConfig.restUrl;
  String get _auth => SupabaseConfig.authUrl;
  Map<String, String> get _headers => SupabaseConfig.headers;

  /// تسجيل دخول حقيقي عبر Supabase Auth — لا يسمح بالدخول إلا للمستخدم المضاف في Supabase
  Future<String?> signInWithEmail(String email, String password) async {
    final uri = Uri.parse('$_auth/token?grant_type=password');
    try {
      final res = await http
          .post(
            uri,
            headers: SupabaseConfig.authHeaders,
            body: jsonEncode({
              'email': email.trim(),
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 15));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final token = data['access_token']?.toString();
        if (token != null && token.isNotEmpty) {
          SupabaseConfig.sessionAccessToken = token;
          return null; // نجاح بدون خطأ
        }
      }
      return 'بيانات الدخول غير صحيحة أو الحساب غير مضاف في Supabase';
    } catch (e) {
      return 'تعذر الاتصال بخادم المصادقة Supabase';
    }
  }

  void signOut() {
    SupabaseConfig.sessionAccessToken = null;
  }

  Future<List> fetchTable(
    String table, {
    String? query,
  }) async {
    final q = (query == null || query.isEmpty) ? '' : '?$query';
    final uri = Uri.parse('$_rest/$table$q');
    final res = await http
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) return [];
    final decoded = jsonDecode(res.body);
    if (decoded is List) {
      return decoded;
    }
    return [];
  }

  Future insertRow(
    String table,
    Map data,
  ) async {
    final uri = Uri.parse('$_rest/$table');
    final res = await http
        .post(uri, headers: _headers, body: jsonEncode(data))
        .timeout(const Duration(seconds: 12));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final decoded = jsonDecode(res.body);
      if (decoded is List && decoded.isNotEmpty) {
        return decoded.first;
      }
    }
    return null;
  }

  Future<bool> updateById(
    String table,
    String id,
    Map data,
  ) async {
    final uri = Uri.parse('$_rest/$table?id=eq.$id');
    final res = await http
        .patch(uri, headers: _headers, body: jsonEncode(data))
        .timeout(const Duration(seconds: 12));
    return res.statusCode >= 200 && res.statusCode < 300;
  }

  Future<bool> updateSettings(Map data) async {
    final uri = Uri.parse('$_rest/app_settings?id=eq.1');
    final res = await http
        .patch(uri, headers: _headers, body: jsonEncode(data))
        .timeout(const Duration(seconds: 12));
    return res.statusCode >= 200 && res.statusCode < 300;
  }

  Future<bool> deleteById(String table, String id) async {
    final uri = Uri.parse('$_rest/$table?id=eq.$id');
    final res = await http
        .delete(uri, headers: _headers)
        .timeout(const Duration(seconds: 12));
    return res.statusCode >= 200 && res.statusCode < 300;
  }
}
