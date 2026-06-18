import 'package:flutter_test/flutter_test.dart';
import 'package:proyectoapi/data/models/digest_model.dart';

void main() {
  group('DigestModel Tests', () {
    test('Should parse JSON correctly', () {
      final json = {
        'id': 'test-id',
        'title': 'Test Report Title',
        'originalContent': 'This is original technical content.',
        'summary': 'AI parsed summary.',
        'keyPoints': ['Point 1', 'Point 2'],
        'category': 'Technology',
        'createdAt': '2026-06-18T00:00:00.000',
        'isPendingSync': false,
      };

      final model = DigestModel.fromJson(json);

      expect(model.id, 'test-id');
      expect(model.title, 'Test Report Title');
      expect(model.summary, 'AI parsed summary.');
      expect(model.keyPoints.length, 2);
      expect(model.keyPoints[0], 'Point 1');
      expect(model.category, 'Technology');
      expect(model.isPendingSync, false);
    });

    test('Should serialize to JSON correctly', () {
      final model = DigestModel(
        id: 'test-id-2',
        title: 'Another Report',
        originalContent: 'Original technical info.',
        summary: 'Another summary.',
        keyPoints: ['Key 1'],
        category: 'Space',
        createdAt: DateTime.parse('2026-06-18T12:00:00.000'),
        isPendingSync: true,
      );

      final json = model.toJson();

      expect(json['id'], 'test-id-2');
      expect(json['title'], 'Another Report');
      expect(json['isPendingSync'], true);
      expect(json['keyPoints'], ['Key 1']);
    });
  });
}
