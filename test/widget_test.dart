import 'package:bsngoc_threads_studio/data/services/seed_data.dart';
import 'package:bsngoc_threads_studio/domain/models/app_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Seed data includes scientific figures across all 4 chart/table types', () {
    final initial = SeedData.createInitialData();
    expect(initial.topics, isNotEmpty);
    expect(initial.posts.length, greaterThanOrEqualTo(7));

    final types = <ScientificVisualType>{};
    for (final post in initial.posts) {
      expect(post.utf8Length, lessThanOrEqualTo(500));
      expect(post.reply1Text, contains('không thay thế'));
      expect(post.cardBullets.length, 3);
      expect(post.scientificFigure, isNotNull);
      types.add(post.scientificFigure!.type);

      final roundTrip = ThreadPost.fromJson(post.toJson());
      expect(roundTrip.scientificFigure?.type, post.scientificFigure?.type);
      expect(roundTrip.scientificFigure?.caption, post.scientificFigure?.caption);
    }

    expect(types, contains(ScientificVisualType.barChart));
    expect(types, contains(ScientificVisualType.horizontalBar));
    expect(types, contains(ScientificVisualType.lineChart));
    expect(types, contains(ScientificVisualType.table));
  });

  test('ChartDataPoint auto-extracts numeric values from Vietnamese text and legacy zero values', () {
    expect(extractNumberFromText('5,4 phút'), 5.4);
    expect(extractNumberFromText('~20'), 20.0);
    expect(extractNumberFromText('69%'), 69.0);

    const legacyMyth = ChartDataPoint(label: 'Lầm tưởng', value: 0, displayValue: '20');
    const legacyFact = ChartDataPoint(label: 'Thực tế', value: 0, displayValue: '5,4');
    expect(legacyMyth.effectiveValue, 20.0);
    expect(legacyFact.effectiveValue, 5.4);
    expect(legacyMyth.effectiveValue, greaterThan(legacyFact.effectiveValue * 3));
  });

  test('StudioSettings defaults to @bsngocyhgt at 22:00 every 3 days', () {
    const settings = StudioSettings();
    expect(settings.handle, '@bsngocyhgt');
    expect(settings.intervalDays, 3);
    expect(settings.formattedTime, '22:00');
  });

  test('Threads intent URL encodes spaces as %20 instead of +', () {
    const sample = 'Hiểu lầm: Nam giới lớn tuổi\nSự thật: Có thể kiểm soát.';
    final encoded = Uri.encodeComponent(sample);
    final uri = Uri.parse('https://www.threads.net/intent/post?text=$encoded');
    expect(uri.toString(), contains('%20'));
    expect(uri.toString(), isNot(contains('+')));
    expect(uri.queryParameters['text'], sample);
  });
}
