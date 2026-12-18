import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

/// iPhone 端 ZIM 日志文件服务。
///
/// 仅绑定本机回环地址，配合 mac 侧 `iproxy 9876:8766` USB 隧道 + 轮询脚本，
/// 把 SDK 的加密日志（zlog 原始字节）增量搬运到 mac，由 zimlog_web.py 解密展示。
/// 不发起任何外联，无需本地网络权限。
class IosZimlogServer {
  static const int port = 8766;
  static HttpServer? _server;

  static Future<void> start(String logDir) async {
    if (!Platform.isIOS || _server != null) return;
    try {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
      _server = server;
      server.listen((request) => _handle(request, logDir));
      debugPrint('[IosZimlogServer] listening on 127.0.0.1:$port, dir=$logDir');
    } catch (e) {
      debugPrint('[IosZimlogServer] bind failed: $e');
    }
  }

  static void _handle(HttpRequest request, String logDir) {
    try {
      final path = request.uri.path;
      if (path == '/files') {
        _handleFiles(request, logDir);
      } else if (path == '/file') {
        _handleFile(request, logDir);
      } else {
        request.response.statusCode = HttpStatus.notFound;
        request.response.close();
      }
    } catch (e) {
      debugPrint('[IosZimlogServer] handle error: $e');
      request.response.statusCode = HttpStatus.internalServerError;
      request.response.close();
    }
  }

  /// GET /files → [{"name": "zimlog1.txt", "size": 123}, ...]
  static void _handleFiles(HttpRequest request, String logDir) async {
    final dir = Directory(logDir);
    final list = <Map<String, dynamic>>[];
    if (dir.existsSync()) {
      for (final entity in dir.listSync()) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.last;
        if (!name.endsWith('.txt') && !name.endsWith('.log')) continue;
        list.add({'name': name, 'size': await entity.length()});
      }
    }
    list.sort((a, b) => (a['name'] as String).compareTo(b['name'] as String));
    request.response.headers.contentType = ContentType.json;
    request.response.write(jsonEncode(list));
    await request.response.close();
  }

  /// GET /file?name=zimlog1.txt&offset=N → 从第 N 字节起的原始（加密）内容
  static void _handleFile(HttpRequest request, String logDir) async {
    final name = request.uri.queryParameters['name'] ?? '';
    var offset = int.tryParse(request.uri.queryParameters['offset'] ?? '0') ?? 0;
    // 只允许同目录下的纯文件名，防路径穿越
    if (name.contains('/') || name.contains('..')) {
      request.response.statusCode = HttpStatus.badRequest;
      await request.response.close();
      return;
    }
    final file = File('$logDir/$name');
    if (!file.existsSync()) {
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
      return;
    }
    final size = await file.length();
    if (offset > size) offset = size;
    final raf = await file.open();
    try {
      await raf.setPosition(offset);
      final data = await raf.read(4 * 1024 * 1024);
      request.response.headers.contentType =
          ContentType('application', 'octet-stream');
      request.response.headers.set('X-Size', size);
      request.response.add(data);
    } finally {
      await raf.close();
    }
    await request.response.close();
  }
}
