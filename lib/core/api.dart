import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ApiCfg {
  /// Alamat API untuk Flutter Web (Chrome)
  static const String Chrome = 'http://localhost/homein_api/index.php';
  static const String baseUrl = Chrome;
  static bool get enabled => baseUrl.isNotEmpty;
}

final messengerKey = GlobalKey<ScaffoldMessengerState>();

class ApiError implements Exception {
  final String msg;
  final int? code;
  ApiError(this.msg, [this.code]);
  @override
  String toString() => msg;
}

class Api {
  static String? token;
  static int pending = 0;
  static final Map<String, String> idMap = {}; // id sementara (app) -> id asli (database)
  static Future<void> _tail = Future.value();

  static dynamic _tr(dynamic v) {
    if (v is String) return idMap[v] ?? v;
    if (v is List) return v.map(_tr).toList();
    if (v is Map) return v.map((k, x) => MapEntry(k, _tr(x)));
    return v;
  }

  static void toast(String m) => messengerKey.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m), behavior: SnackBarBehavior.floating));

  static Future<Map<String, dynamic>> call(String a, [Map<String, dynamic> body = const {}]) async {
    final payload = _tr({...body, 'a': a, 't': token});
    http.Response r;
    try {
      r = await http
          .post(Uri.parse(ApiCfg.baseUrl), headers: {'Content-Type': 'application/json'}, body: jsonEncode(payload))
          .timeout(const Duration(seconds: 20));
    } catch (_) {
      throw ApiError('Server tidak terjangkau. Pastikan Apache & MySQL di XAMPP menyala dan alamat server benar.');
    }
    Map<String, dynamic> j;
    try {
      j = jsonDecode(r.body) as Map<String, dynamic>;
    } catch (_) {
      throw ApiError('Respon server tidak valid (kode ${r.statusCode}). Cek file index.php dan log Apache.');
    }
    if (j['error'] != null) throw ApiError('${j['error']}', r.statusCode);
    return j;
  }

  /// Perubahan data dikirim berurutan di belakang layar agar urutannya tetap benar.
  static void push(String a, Map<String, dynamic> body, {String? tempId, VoidCallback? done}) {
    pending++;
    _tail = _tail.then((_) async {
      try {
        final r = await call(a, body);
        if (tempId != null && r['id'] != null) idMap[tempId] = '${r['id']}';
      } on ApiError catch (e) {
        toast('Gagal menyimpan ke database: ${e.msg}');
      } finally {
        pending--;
        done?.call();
      }
    });
  }
}