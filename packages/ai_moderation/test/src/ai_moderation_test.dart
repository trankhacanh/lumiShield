// ignore_for_file: inference_failure_on_collection_literal, avoid_redundant_argument_values, document_ignores, inference_failure_on_function_invocation, lines_longer_than_80_chars

import 'package:ai_moderation/ai_moderation.dart';
import 'package:dio/dio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late ModerationService service;

  setUp(() {
    mockDio = MockDio();
    service = ModerationService(
      geminiApiKey: 'fake-gemini-key',
      visionApiKey: 'fake-vision-key',
      dio: mockDio,
    );
  });

  // ─── Helper ───────────────────────────────────────────────
  Response<dynamic> geminiResponse(String jsonText) => Response(
    requestOptions: RequestOptions(path: ''),
    statusCode: 200,
    data: {
      'candidates': [
        {
          'content': {
            'parts': [
              {'text': jsonText},
            ],
          },
        },
      ],
    },
  );

  Response<dynamic> visionResponse(Map<String, String> safeSearch) => Response(
    requestOptions: RequestOptions(path: ''),
    statusCode: 200,
    data: {
      'responses': [
        {'safeSearchAnnotation': safeSearch},
      ],
    },
  );

  // ─── ModerationResult ─────────────────────────────────────
  group('ModerationResult', () {
    test('passed() → isFlagged false, reason rỗng', () {
      const r = ModerationResult.passed();
      expect(r.isFlagged, isFalse);
      expect(r.passed, isTrue);
      expect(r.reason, isEmpty);
    });

    test('failed(reason) → isFlagged true, reason đúng', () {
      const r = ModerationResult.failed('Xúc phạm');
      expect(r.isFlagged, isTrue);
      expect(r.passed, isFalse);
      expect(r.reason, 'Xúc phạm');
    });

    test('Equatable: 2 passed() bằng nhau', () {
      expect(const ModerationResult.passed(), const ModerationResult.passed());
    });
  });

  // ─── checkText ────────────────────────────────────────────
  group('checkText', () {
    test(
      'text rỗng / chỉ toàn khoảng trắng → passed (không gọi API)',
      () async {
        final result = await service.checkText('   ');
        expect(result.passed, isTrue);
        verifyNever(() => mockDio.post(any(), data: any(named: 'data')));
      },
    );

    test('Gemini trả isFlagged=false → passed', () async {
      when(() => mockDio.post(any(), data: any(named: 'data'))).thenAnswer(
        (_) async => geminiResponse('{"isFlagged": false, "reason": ""}'),
      );

      final result = await service.checkText('Hôm nay đẹp trời quá!');
      expect(result.passed, isTrue);
    });

    test('Gemini trả isFlagged=true → failed với reason', () async {
      when(() => mockDio.post(any(), data: any(named: 'data'))).thenAnswer(
        (_) async =>
            geminiResponse('{"isFlagged": true, "reason": "Từ ngữ thô tục"}'),
      );

      final result = await service.checkText('đồ ngu mày chết đi');
      expect(result.isFlagged, isTrue);
      expect(result.reason, 'Từ ngữ thô tục');
    });

    test('Gemini trả JSON bọc trong ```json``` → parse được', () async {
      when(() => mockDio.post(any(), data: any(named: 'data'))).thenAnswer(
        (_) async => geminiResponse(
          '```json\n{"isFlagged": true, "reason": "Bạo lực"}\n```',
        ),
      );

      final result = await service.checkText('nội dung bạo lực');
      expect(result.isFlagged, isTrue);
    });

    test('Gemini JSON không hợp lệ → fail-safe passed', () async {
      when(
        () => mockDio.post(any(), data: any(named: 'data')),
      ).thenAnswer((_) async => geminiResponse('không phải json'));

      final result = await service.checkText('bất kỳ');
      expect(result.passed, isTrue);
    });

    test('API lỗi mạng → fail-safe passed', () async {
      when(
        () => mockDio.post(any(), data: any(named: 'data')),
      ).thenThrow(DioException(requestOptions: RequestOptions(path: '')));

      final result = await service.checkText('bất kỳ');
      expect(result.passed, isTrue);
    });

    test('statusCode != 200 → fail-safe passed', () async {
      when(() => mockDio.post(any(), data: any(named: 'data'))).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: ''),
          statusCode: 500,
          data: {},
        ),
      );

      final result = await service.checkText('bất kỳ');
      expect(result.passed, isTrue);
    });
  });

  // ─── checkImage ───────────────────────────────────────────
  group('checkImage', () {
    final safeBytes = [0, 1, 2];

    for (final field in ['adult', 'violence', 'racy', 'medical']) {
      for (final level in ['LIKELY', 'VERY_LIKELY']) {
        test('$field=$level → failed', () async {
          final safeSearch = {
            'adult': 'VERY_UNLIKELY',
            'violence': 'VERY_UNLIKELY',
            'racy': 'VERY_UNLIKELY',
            'medical': 'VERY_UNLIKELY',
            field: level, // override field cần test
          };
          when(
            () => mockDio.post(any(), data: any(named: 'data')),
          ).thenAnswer((_) async => visionResponse(safeSearch));

          final result = await service.checkImage(safeBytes);
          expect(
            result.isFlagged,
            isTrue,
            reason: '$field=$level phải bị flag',
          );
        });
      }
    }

    test('tất cả UNLIKELY → passed', () async {
      when(() => mockDio.post(any(), data: any(named: 'data'))).thenAnswer(
        (_) async => visionResponse({
          'adult': 'VERY_UNLIKELY',
          'violence': 'UNLIKELY',
          'racy': 'UNLIKELY',
          'medical': 'UNLIKELY',
        }),
      );

      final result = await service.checkImage(safeBytes);
      expect(result.passed, isTrue);
    });

    test('POSSIBLE không bị flag', () async {
      when(() => mockDio.post(any(), data: any(named: 'data'))).thenAnswer(
        (_) async => visionResponse({
          'adult': 'POSSIBLE',
          'violence': 'POSSIBLE',
          'racy': 'POSSIBLE',
          'medical': 'POSSIBLE',
        }),
      );

      final result = await service.checkImage(safeBytes);
      expect(result.passed, isTrue);
    });

    test('API lỗi → fail-safe passed', () async {
      when(
        () => mockDio.post(any(), data: any(named: 'data')),
      ).thenThrow(DioException(requestOptions: RequestOptions(path: '')));

      final result = await service.checkImage(safeBytes);
      expect(result.passed, isTrue);
    });
  });

  // ─── checkAll ─────────────────────────────────────────────
  group('checkAll', () {
    test('text bị flag → dừng sớm, không gọi image API', () async {
      when(() => mockDio.post(any(), data: any(named: 'data'))).thenAnswer(
        (_) async =>
            geminiResponse('{"isFlagged": true, "reason": "Xúc phạm"}'),
      );

      final result = await service.checkAll(
        text: 'nội dung xấu',
        imageBytes: [0, 1, 2],
      );

      expect(result.isFlagged, isTrue);
      verify(
        () => mockDio.post(any(), data: any(named: 'data')),
      ).called(1); // chỉ gọi text API
    });

    test('text passed + ảnh bị flag → failed', () async {
      var callCount = 0;
      when(() => mockDio.post(any(), data: any(named: 'data'))).thenAnswer((
        _,
      ) async {
        callCount++;
        if (callCount == 1) {
          return geminiResponse('{"isFlagged": false, "reason": ""}');
        }
        return visionResponse({
          'adult': 'VERY_LIKELY',
          'violence': 'UNLIKELY',
          'racy': 'UNLIKELY',
          'medical': 'UNLIKELY',
        });
      });

      final result = await service.checkAll(
        text: 'text bình thường',
        imageBytes: [0, 1, 2],
      );

      expect(result.isFlagged, isTrue);
    });

    test('text passed + không có ảnh → passed', () async {
      when(() => mockDio.post(any(), data: any(named: 'data'))).thenAnswer(
        (_) async => geminiResponse('{"isFlagged": false, "reason": ""}'),
      );

      final result = await service.checkAll(text: 'text bình thường');
      expect(result.passed, isTrue);
    });

    test('cả text lẫn ảnh đều passed → passed', () async {
      var callCount = 0;
      when(() => mockDio.post(any(), data: any(named: 'data'))).thenAnswer((
        _,
      ) async {
        callCount++;
        if (callCount == 1) {
          return geminiResponse('{"isFlagged": false, "reason": ""}');
        }
        return visionResponse({
          'adult': 'UNLIKELY',
          'violence': 'UNLIKELY',
          'racy': 'UNLIKELY',
          'medical': 'UNLIKELY',
        });
      });

      final result = await service.checkAll(
        text: 'text bình thường',
        imageBytes: [0, 1, 2],
      );

      expect(result.passed, isTrue);
    });
  });
}
