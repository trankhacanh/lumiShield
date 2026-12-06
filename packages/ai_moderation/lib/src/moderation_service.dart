// ignore_for_file: unnecessary_non_null_assertion, unnecessary_ignore, avoid_catches_without_on_clauses, avoid_dynamic_calls, prefer_const_constructors, inference_failure_on_function_invocation, document_ignores, always_use_package_imports, lines_longer_than_80_chars, public_member_api_docs, omit_local_variable_types

import 'dart:convert';
import 'package:dio/dio.dart';
import 'moderation_result.dart';

class ModerationService {
  ModerationService({
    required String geminiApiKey,
    required String visionApiKey,
    Dio? dio,
    void Function(String)? logger,
  }) : _geminiKey = geminiApiKey,
       _visionKey = visionApiKey,
       _logger = logger,
       _dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 10),
               receiveTimeout: const Duration(seconds: 15),
             ),
           ) {
    if (_logger != null) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          requestHeader: false,
          responseHeader: false,
          logPrint: (log) => _logger!('🌐 [Moderation] $log'),
        ),
      );
    }
  }

  final String _geminiKey;
  final String _visionKey;
  final Dio _dio;
  final void Function(String)? _logger;

  static const _geminiUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  static const _visionUrl = 'https://vision.googleapis.com/v1/images:annotate';

  /// Kiểm duyệt văn bản
  Future<ModerationResult> checkText(String text) async {
    if (text.trim().isEmpty) {
      _logger?.call('📝 [checkText] Text rỗng → bỏ qua');
      return const ModerationResult.passed();
    }

    _logger?.call('📝 [checkText] Bắt đầu kiểm duyệt: "$text"');

    try {
      final response = await _dio.post(
        '$_geminiUrl?key=$_geminiKey',
        data: {
          'contents': [
            {
              'parts': [
                {
                  'text':
                      '''
Bạn là bộ lọc kiểm duyệt nội dung mạng xã hội tiếng Việt.

Kiểm tra văn bản sau có chứa:
- từ ngữ thô tục
- xúc phạm
- bạo lực
- kích động thù hận
- nội dung phản cảm

Chỉ trả về DUY NHẤT JSON:
{"isFlagged": true/false, "reason": "lý do hoặc chuỗi rỗng"}

Văn bản:
"$text"
''',
                },
              ],
            },
          ],
        },
      );

      if (response.statusCode != 200) {
        _logger?.call('⚠️ [checkText] Status lỗi: ${response.statusCode}');
        return const ModerationResult.passed();
      }

      final candidates = response.data['candidates'] as List?;

      if (candidates == null || candidates.isEmpty) {
        _logger?.call('⚠️ [checkText] Không có candidates trong response');
        return const ModerationResult.passed();
      }

      final reply =
          candidates.first['content']?['parts']?[0]?['text'] as String?;

      if (reply == null || reply.isEmpty) {
        _logger?.call('⚠️ [checkText] Reply rỗng');
        return const ModerationResult.passed();
      }

      _logger?.call('📨 [checkText] Gemini trả về: $reply');

      final cleaned = reply
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();

      try {
        final result = jsonDecode(cleaned) as Map<String, dynamic>;

        if (result['isFlagged'] == true) {
          _logger?.call('🚫 [checkText] Bị chặn → reason: ${result['reason']}');
          return ModerationResult.failed(
            result['reason'] as String? ?? 'Nội dung không phù hợp',
          );
        }

        _logger?.call('✅ [checkText] Passed');
        return const ModerationResult.passed();
      } catch (_) {
        _logger?.call('⚠️ [checkText] Parse JSON thất bại → fail-safe passed');
        return const ModerationResult.passed();
      }
    } catch (e) {
      _logger?.call('❌ [checkText] Lỗi gọi API: $e');
      return const ModerationResult.passed();
    }
  }

  /// Kiểm duyệt hình ảnh
  Future<ModerationResult> checkImage(List<int> imageBytes) async {
    _logger?.call(
      '🖼️ [checkImage] Bắt đầu kiểm duyệt ảnh (${imageBytes.length} bytes)',
    );

    try {
      final response = await _dio.post(
        '$_visionUrl?key=$_visionKey',
        data: {
          'requests': [
            {
              'image': {
                'content': base64Encode(imageBytes),
              },
              'features': [
                {
                  'type': 'SAFE_SEARCH_DETECTION',
                },
              ],
            },
          ],
        },
      );

      if (response.statusCode != 200) {
        _logger?.call('⚠️ [checkImage] Status lỗi: ${response.statusCode}');
        return const ModerationResult.passed();
      }

      final safeSearch =
          response.data['responses']?[0]?['safeSearchAnnotation']
              as Map<String, dynamic>?;

      _logger?.call('📨 [checkImage] SafeSearch: $safeSearch');

      if (safeSearch != null && _isViolating(safeSearch)) {
        _logger?.call('🚫 [checkImage] Ảnh vi phạm → bị chặn');
        return const ModerationResult.failed('Hình ảnh không phù hợp');
      }

      _logger?.call('✅ [checkImage] Passed');
      return const ModerationResult.passed();
    } catch (e) {
      _logger?.call('❌ [checkImage] Lỗi gọi API: $e');
      return const ModerationResult.passed();
    }
  }

  /// Kiểm duyệt toàn bộ bài đăng
  Future<ModerationResult> checkAll({
    required String text,
    List<int>? imageBytes,
  }) async {
    _logger?.call('🔍 [checkAll] Bắt đầu kiểm duyệt toàn bộ');

    final textResult = await checkText(text);

    if (textResult.isFlagged) {
      _logger?.call('🚫 [checkAll] Dừng sớm do text vi phạm');
      return textResult;
    }

    if (imageBytes != null) {
      final imageResult = await checkImage(imageBytes);

      if (imageResult.isFlagged) {
        _logger?.call('🚫 [checkAll] Dừng do ảnh vi phạm');
        return imageResult;
      }
    }

    _logger?.call('✅ [checkAll] Toàn bộ passed');
    return const ModerationResult.passed();
  }

  bool _isViolating(Map<String, dynamic> safeSearch) {
    const bad = {'LIKELY', 'VERY_LIKELY'};

    return bad.contains(safeSearch['adult']) ||
        bad.contains(safeSearch['violence']) ||
        bad.contains(safeSearch['racy']) ||
        bad.contains(safeSearch['medical']);
  }
}
